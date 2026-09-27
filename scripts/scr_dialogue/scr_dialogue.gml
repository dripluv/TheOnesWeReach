function Dialogue_Error(_result, _file, _node, _line, _message) {
    var _where = _file + " | node " + (_node == "" ? "<none>" : _node);
    if (_line > 0) _where += " | line " + string(_line);
    var _text = _where + " | " + _message;
    array_push(_result.errors, _text);
    show_debug_message("DIALOGUE ERROR: " + _text);
}

function Dialogue_ParseFile(_path, _definitions, _character_id = "") {
    var _result = { valid: true, file: _path, character_id: _character_id, nodes: {}, errors: [] };
    var _full_path = working_directory + _path;
    if (!file_exists(_full_path)) {
        Dialogue_Error(_result, _path, "", 0, "File not found.");
        _result.valid = false;
        return _result;
    }

    var _handle = file_text_open_read(_full_path);
    var _source = "";
    while (!file_text_eof(_handle)) _source += file_text_readln(_handle) + "\n";
    file_text_close(_handle);
    return Dialogue_ParseText(_source, _path, _definitions, _character_id);
}

function Dialogue_ParseText(_source, _path, _definitions, _character_id = "") {
    var _result = { valid: true, file: _path, character_id: _character_id, nodes: {}, errors: [] };
    var _lines = string_split(_source, "\n");
    var _line_number = 0;
    var _current_id = "";
    var _current = undefined;

    while (_line_number < array_length(_lines)) {
        var _raw = string_replace_all(_lines[_line_number], "\r", "");
        ++_line_number;
        var _line = string_trim(_raw);
        if (_line == "" || string_starts_with(_line, "#")) continue;

        if (string_starts_with(_line, "::")) {
            _current_id = string_trim(string_delete(_line, 1, 2));
            if (_current_id == "" || _current_id == "END" || _current_id == "CANCEL") {
                Dialogue_Error(_result, _path, "", _line_number, "Node ID is empty or reserved (END/CANCEL).");
                continue;
            }
            if (struct_exists(_result.nodes, _current_id)) {
                Dialogue_Error(_result, _path, _current_id, _line_number, "Duplicate node ID.");
                _current = undefined;
                continue;
            }
            _current = {
                id: _current_id,
                speaker: "",
                text: "",
                choices: [],
                actions: [],
                next: "END",
                line: _line_number
            };
            struct_set(_result.nodes, _current_id, _current);
            continue;
        }

        if (is_undefined(_current)) {
            Dialogue_Error(_result, _path, _current_id, _line_number, "Content appears before a valid node declaration.");
            continue;
        }

        if (string_starts_with(_line, "@")) {
            array_push(_current.actions, { raw: string_delete(_line, 1, 1), line: _line_number });
            continue;
        }

        if (string_starts_with(_line, "*")) {
            var _choice_text = string_trim(string_delete(_line, 1, 1));
            var _arrow = string_pos("->", _choice_text);
            if (_arrow <= 0) {
                Dialogue_Error(_result, _path, _current_id, _line_number, "Choice is missing '-> destination'.");
                continue;
            }
            var _left = string_trim(string_copy(_choice_text, 1, _arrow - 1));
            var _destination = string_trim(string_delete(_choice_text, 1, _arrow + 1));
            var _condition = "";
            if (string_starts_with(_left, "[")) {
                var _close = string_pos("]", _left);
                if (_close <= 2) {
                    Dialogue_Error(_result, _path, _current_id, _line_number, "Malformed choice condition.");
                    continue;
                }
                _condition = string_copy(_left, 2, _close - 2);
                _left = string_trim(string_delete(_left, 1, _close));
            }
            if (_left == "" || _destination == "") {
                Dialogue_Error(_result, _path, _current_id, _line_number, "Choice text or destination is empty.");
                continue;
            }
            array_push(_current.choices, {
                text: _left,
                destination: _destination,
                condition: _condition,
                line: _line_number
            });
            continue;
        }

        if (string_starts_with(_line, "->")) {
            _current.next = string_trim(string_delete(_line, 1, 2));
            if (_current.next == "") Dialogue_Error(_result, _path, _current_id, _line_number, "Direct destination is empty.");
            continue;
        }

        if (string_ends_with(_line, ":") && _current.speaker == "") {
            _current.speaker = string_trim(string_copy(_line, 1, string_length(_line) - 1));
            continue;
        }

        if (_current.text != "") _current.text += "\n";
        _current.text += _raw;
    }
    Dialogue_Validate(_result, _definitions);
    _result.valid = array_length(_result.errors) == 0;
    return _result;
}

function Dialogue_Validate(_result, _definitions) {
    var _node_ids = struct_get_names(_result.nodes);
    if (array_length(_node_ids) == 0) Dialogue_Error(_result, _result.file, "", 0, "File has no nodes.");
    for (var n = 0; n < array_length(_node_ids); ++n) {
        var _node = struct_get(_result.nodes, _node_ids[n]);
        if (_node.speaker == "" || !struct_exists(_definitions.speakers, _node.speaker)) {
            Dialogue_Error(_result, _result.file, _node.id, _node.line, "Unknown or missing speaker ID '" + _node.speaker + "'.");
        }
        if (_node.text == "") Dialogue_Error(_result, _result.file, _node.id, _node.line, "Node has no dialogue text.");
        if (array_length(_node.choices) > DIALOGUE_CHOICE_LIMIT) Dialogue_Error(_result, _result.file, _node.id, _node.line,
            "More than " + string(DIALOGUE_CHOICE_LIMIT) + " choices; this UI layout has no additional choice components.");
        if (_node.next != "END" && _node.next != "CANCEL" && !struct_exists(_result.nodes, _node.next)) {
            Dialogue_Error(_result, _result.file, _node.id, _node.line, "Unknown destination '" + _node.next + "'.");
        }
        for (var c = 0; c < array_length(_node.choices); ++c) {
            var _choice = _node.choices[c];
            if (_choice.destination != "END" && _choice.destination != "CANCEL" && !struct_exists(_result.nodes, _choice.destination)) {
                Dialogue_Error(_result, _result.file, _node.id, _choice.line, "Unknown choice destination '" + _choice.destination + "'.");
            }
            if (_choice.condition != "" && !Dialogue_ConditionSyntaxValid(_choice.condition, _definitions, _result.character_id)) {
                Dialogue_Error(_result, _result.file, _node.id, _choice.line, "Unknown or malformed condition '" + _choice.condition + "'.");
            }
        }
        for (var a = 0; a < array_length(_node.actions); ++a) {
            if (!Dialogue_ActionSyntaxValid(_node.actions[a].raw, _definitions)) {
                Dialogue_Error(_result, _result.file, _node.id, _node.actions[a].line, "Unknown or malformed action '@" + _node.actions[a].raw + "'.");
            }
        }
    }
}

function Dialogue_ActionSyntaxValid(_raw, _definitions) {
    var _parts = string_split(string_trim(_raw), " ", true);
    if (array_length(_parts) < 2) return false;
    switch (_parts[0]) {
        case "stress": return array_length(_parts) == 2 && Dialogue_NumberValid(_parts[1]);
        case "set": return array_length(_parts) == 3 && Character_IDValid(_parts[1]) && (_parts[2] == "true" || _parts[2] == "false");
        case "give":
        case "take": return array_length(_parts) == 2 && struct_exists(_definitions.items, _parts[1]);
        case "event": return array_length(_parts) == 2 && Character_IDValid(_parts[1]);
    }
    return false;
}

function Dialogue_DoneKey(_reference, _character_id) {
    return string_pos("/", _reference) > 0 ? _reference : _character_id + "/" + _reference;
}

function Dialogue_HasCompleted(_state, _key) {
    return struct_exists(_state.dialogue_history, _key) && struct_get(_state.dialogue_history, _key);
}

function Dialogue_ConditionSyntaxValid(_condition, _definitions, _character_id = "") {
    if (!is_string(_condition)) return false;
    var _parts = string_split(_condition, ":");
    if (array_length(_parts) == 2) {
        var _kind = _parts[0];
        var _value = _parts[1];
        if (_kind == "done" || _kind == "!done") {
            var _key = string_split(Dialogue_DoneKey(_value, _character_id), "/");
            if (array_length(_key) != 2 || !struct_exists(_definitions.npcs, _key[0])) return false;
            var _entries = struct_get(_definitions.npcs, _key[0]).dialogues;
            for (var i = 0; i < array_length(_entries); ++i) if (_entries[i].id == _key[1]) return true;
            return false;
        }
        if (!Character_IDValid(_value)) return false;
        if (_kind == "has") return struct_exists(_definitions.items, _value);
        return _kind == "flag" || _kind == "!flag" || _kind == "event" || _kind == "!event";
    }
    var _ops = ["stress>=", "stress<=", "stress>", "stress<"];
    for (var o = 0; o < array_length(_ops); ++o) {
        if (string_starts_with(_condition, _ops[o])) return Dialogue_NumberValid(string_delete(_condition, 1, string_length(_ops[o])));
    }
    return false;
}

function Dialogue_NumberValid(_value) {
    if (string_starts_with(_value, "+") || string_starts_with(_value, "-")) _value = string_delete(_value, 1, 1);
    var _digits = 0;
    var _dots = 0;
    for (var i = 1; i <= string_length(_value); ++i) {
        var _char = string_char_at(_value, i);
        if (_char == ".") { _dots += 1; }
        else if (string_pos(_char, "0123456789") > 0) { _digits += 1; }
        else return false;
    }
    return _digits > 0 && _dots <= 1;
}

function Dialogue_LoadAll(_definitions) {
    var _libraries = {};
    var _errors = variable_clone(_definitions.content_errors);
    var _ids = struct_get_names(_definitions.npcs);
    for (var i = 0; i < array_length(_ids); ++i) {
        var _character = struct_get(_definitions.npcs, _ids[i]);
        var _parsed = Dialogue_ParseFile(_character.dialogue_path, _definitions, _character.id);
        for (var t = 0; t < array_length(_character.dialogues); ++t) {
            var _entry = _character.dialogues[t];
            if (!struct_exists(_parsed.nodes, _entry.start_node)) Dialogue_Error(_parsed, _character.source, _entry.id, 0, "Unknown start_node: " + _entry.start_node);
            for (var c = 0; c < array_length(_entry.conditions); ++c) {
                if (!Dialogue_ConditionSyntaxValid(_entry.conditions[c], _definitions, _character.id))
                    Dialogue_Error(_parsed, _character.source, _entry.id, 0, "Invalid condition: " + _entry.conditions[c]);
            }
        }
        _parsed.valid = array_length(_parsed.errors) == 0;
        struct_set(_libraries, _character.id, _parsed);
        for (var e = 0; e < array_length(_parsed.errors); ++e) array_push(_errors, _parsed.errors[e]);
    }
    return { libraries: _libraries, errors: _errors };
}

function Dialogue_ConditionPasses(_game, _condition, _character_id = "") {
    if (_condition == "") return true;
    var _negated = string_starts_with(_condition, "!");
    var _plain = _negated ? string_delete(_condition, 1, 1) : _condition;
    if (string_starts_with(_plain, "event:")) {
        var _value = State_GetEvent(_game.state, string_delete(_plain, 1, 6));
        return _negated ? !_value : _value;
    }
    if (string_starts_with(_plain, "done:")) {
        var _value = Dialogue_HasCompleted(_game.state, Dialogue_DoneKey(string_delete(_plain, 1, 5), _character_id));
        return _negated ? !_value : _value;
    }
    if (string_starts_with(_condition, "has:")) return Inventory_Has(_game.state, string_delete(_condition, 1, 4));
    if (string_starts_with(_condition, "flag:")) return State_GetFlag(_game.state, string_delete(_condition, 1, 5));
    if (string_starts_with(_condition, "!flag:")) return !State_GetFlag(_game.state, string_delete(_condition, 1, 6));
    if (string_starts_with(_condition, "stress>=")) return _game.state.stress >= real(string_delete(_condition, 1, 8));
    if (string_starts_with(_condition, "stress<=")) return _game.state.stress <= real(string_delete(_condition, 1, 8));
    if (string_starts_with(_condition, "stress>")) return _game.state.stress > real(string_delete(_condition, 1, 7));
    if (string_starts_with(_condition, "stress<")) return _game.state.stress < real(string_delete(_condition, 1, 7));
    return false;
}

function Dialogue_ExecuteAction(_game, _raw) {
    var _parts = string_split(string_trim(_raw), " ", true);
    switch (_parts[0]) {
        case "stress": State_ModifyStress(_game.state, _game.config, real(_parts[1])); break;
        case "set": State_SetFlag(_game.state, _parts[1], _parts[2] == "true"); break;
        case "give": Inventory_Add(_game.state, _game.definitions, _parts[1]); break;
        case "take": Inventory_Remove(_game.state, _parts[1]); break;
        case "event": State_TriggerEvent(_game.state, _parts[1]); break;
    }
}

function Dialogue_Start(_game, _dialogue_id, _node_id) {
    if (_game.dialogue.active || _game.state.ending_requested) return false;
    if (!struct_exists(_game.dialogue_data.libraries, _dialogue_id)) {
        show_debug_message("DIALOGUE ERROR: unknown dialogue ID '" + _dialogue_id + "'.");
        return false;
    }
    var _library = struct_get(_game.dialogue_data.libraries, _dialogue_id);
    if (!_library.valid || !struct_exists(_library.nodes, _node_id)) {
        show_debug_message("DIALOGUE ERROR: invalid dialogue or unknown start node '" + _node_id + "'.");
        return false;
    }
    _game.dialogue.character_id = "";
    _game.dialogue.entry_id = "";
    _game.dialogue.active = true;
    _game.dialogue.dialogue_id = _dialogue_id;
    _game.ui_popup = UiPopup.DIALOGUE;
    return Dialogue_EnterNode(_game, _node_id);
}

function Dialogue_EnterNode(_game, _node_id) {
    var _library = struct_get(_game.dialogue_data.libraries, _game.dialogue.dialogue_id);
    if (_node_id == "END" || _node_id == "CANCEL") {
        Dialogue_Close(_game, _node_id == "END");
        return true;
    }
    if (!struct_exists(_library.nodes, _node_id)) return false;
    var _node = struct_get(_library.nodes, _node_id);
    _game.dialogue.node_id = _node_id;
    _game.dialogue.node = _node;
    _game.dialogue.visible_choices = [];
    for (var a = 0; a < array_length(_node.actions); ++a) Dialogue_ExecuteAction(_game, _node.actions[a].raw);
    for (var c = 0; c < array_length(_node.choices); ++c) {
        if (Dialogue_ConditionPasses(_game, _node.choices[c].condition, _game.dialogue.dialogue_id)) array_push(_game.dialogue.visible_choices, _node.choices[c]);
    }
    DialoguePresentation_Init(_game, _node.text);
    return true;
}

function Dialogue_Choose(_game, _index) {
    if (!_game.dialogue.active || _game.dialogue.presentation.stage != "CHOICES"
        || _index < 0 || _index >= array_length(_game.dialogue.visible_choices)) return false;
    return Dialogue_EnterNode(_game, _game.dialogue.visible_choices[_index].destination);
}

function Dialogue_Continue(_game) {
    if (!_game.dialogue.active) return false;
    if (array_length(_game.dialogue.node.choices) > 0) {
        // No available choices is an escape hatch, never implicit completion.
        if (array_length(_game.dialogue.visible_choices) == 0) Dialogue_Close(_game);
        return false;
    }
    return Dialogue_EnterNode(_game, _game.dialogue.node.next);
}

function Dialogue_Close(_game, _completed = false) {
    if (_game.dialogue.active && _completed && _game.dialogue.character_id != "" && _game.dialogue.entry_id != "") {
        struct_set(_game.state.dialogue_history, _game.dialogue.character_id + "/" + _game.dialogue.entry_id, true);
    }
    _game.dialogue.character_id = "";
    _game.dialogue.entry_id = "";
    _game.dialogue.active = false;
    _game.dialogue.node_id = "";
    _game.dialogue.node = undefined;
    _game.dialogue.visible_choices = [];
    _game.ui_popup = UiPopup.NONE;
    if (_game.state.ending_requested) _game.enter_ending();
}

function Dialogue_SelectForCharacter(_game, _character_id) {
    if (!struct_exists(_game.definitions.npcs, _character_id) || !struct_exists(_game.dialogue_data.libraries, _character_id)) return undefined;
    if (!_game.dialogue_data.libraries[$ _character_id].valid) return undefined;
    var _entries = _game.definitions.npcs[$ _character_id].dialogues;
    for (var i = 0; i < array_length(_entries); ++i) {
        var _entry = _entries[i];
        if (_entry.once && Dialogue_HasCompleted(_game.state, _character_id + "/" + _entry.id)) continue;
        var _available = true;
        for (var c = 0; c < array_length(_entry.conditions); ++c) {
            if (!Dialogue_ConditionPasses(_game, _entry.conditions[c], _character_id)) { _available = false; break; }
        }
        if (_available) return _entry;
    }
    return undefined;
}

function Dialogue_StartForCharacter(_game, _character_id) {
    var _entry = Dialogue_SelectForCharacter(_game, _character_id);
    if (is_undefined(_entry)) { _game.debug_message = _character_id + ": no available dialogue."; return false; }
    if (!Dialogue_Start(_game, _character_id, _entry.start_node)) return false;
    _game.dialogue.character_id = _character_id;
    _game.dialogue.entry_id = _entry.id;
    if (struct_exists(_game.state.npcs, _character_id)) _game.state.npcs[$ _character_id].has_talked = true;
    _game.debug_message = _character_id + " / " + _entry.id;
    return true;
}
