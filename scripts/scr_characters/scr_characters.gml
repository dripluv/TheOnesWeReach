/// Character content is loaded once; runtime progress belongs to GameState.
function Character_Error(_definitions, _file, _message) {
    var _text = "CHARACTER ERROR: " + _file + " | " + _message;
    array_push(_definitions.content_errors, _text);
    show_debug_message(_text);
}

function Character_ReadJSON(_definitions, _path) {
    if (!file_exists(working_directory + _path)) {
        Character_Error(_definitions, _path, "Missing Included File.");
        return undefined;
    }
    var _handle = file_text_open_read(working_directory + _path);
    var _text = "";
    while (!file_text_eof(_handle)) _text += file_text_readln(_handle) + "\n";
    file_text_close(_handle);
    return Character_ParseJSON(_definitions, _text, _path);
}

function Character_ParseJSON(_definitions, _text, _path) {
    try { return json_parse(_text); }
    catch (_error) { Character_Error(_definitions, _path, "Invalid JSON: " + _error.message); }
    return undefined;
}

function Character_IDValid(_id) {
    if (!is_string(_id) || _id == "") return false;
    for (var i = 1; i <= string_length(_id); ++i) {
        if (string_pos(string_char_at(_id, i), "abcdefghijklmnopqrstuvwxyz0123456789_") == 0) return false;
    }
    return true;
}

function Character_Sprite(_name, _fallback, _file) {
    if (is_string(_name)) {
        var _asset = asset_get_index(_name);
        if (_asset != -1 && asset_get_type(_asset) == asset_sprite) return _asset;
    }
    show_debug_message("CHARACTER WARNING: " + _file + " | Missing sprite '" + string(_name) + "'; using placeholder.");
    return _fallback;
}

function Character_Register(_definitions, _data, _path) {
    if (!is_struct(_data)) { Character_Error(_definitions, _path, "Expected character object."); return false; }
    var _required = ["id", "display_name", "portrait", "world", "dialogues"];
    for (var r = 0; r < array_length(_required); ++r) {
        if (!struct_exists(_data, _required[r])) {
            Character_Error(_definitions, _path, "Missing field: " + _required[r]); return false;
        }
    }
    if (!Character_IDValid(_data.id) || !is_string(_data.display_name) || !is_string(_data.portrait)
        || !is_struct(_data.world) || !is_array(_data.dialogues)) {
        Character_Error(_definitions, _path, "Invalid id, display_name, portrait, world or dialogues type."); return false;
    }
    if (struct_exists(_definitions.npcs, _data.id)) {
        Character_Error(_definitions, _path, "Duplicate character ID: " + _data.id); return false;
    }
    var _directions = ["down", "up", "left", "right"];
    var _sprites = { idle: {}, walk: {} };
    var _modes = ["idle", "walk"];
    for (var m = 0; m < 2; ++m) {
        var _mode = _modes[m];
        if (!struct_exists(_data.world, _mode) || !is_struct(struct_get(_data.world, _mode))) {
            Character_Error(_definitions, _path, "world." + _mode + " must contain four sprite references."); return false;
        }
        for (var d = 0; d < 4; ++d) {
            var _dir = _directions[d];
            var _mapping = struct_get(_data.world, _mode);
            var _name = struct_exists(_mapping, _dir) ? struct_get(_mapping, _dir) : "";
            struct_set(struct_get(_sprites, _mode), _dir, Character_Sprite(_name, spr_npc_down_idle_placeholder, _path));
        }
    }
    var _seen = {};
    for (var t = 0; t < array_length(_data.dialogues); ++t) {
        var _entry = _data.dialogues[t];
        if (!is_struct(_entry) || !struct_exists(_entry, "id") || !struct_exists(_entry, "start_node")
            || !struct_exists(_entry, "once") || !struct_exists(_entry, "conditions")) {
            Character_Error(_definitions, _path, "Dialogue entry " + string(t) + " requires id, start_node, once, conditions."); return false;
        }
        if (!Character_IDValid(_entry.id) || !Character_IDValid(_entry.start_node) || !is_bool(_entry.once)
            || !is_array(_entry.conditions) || struct_exists(_seen, _entry.id)) {
            Character_Error(_definitions, _path, "Invalid or duplicate dialogue entry: " + string(_entry.id)); return false;
        }
        struct_set(_seen, _entry.id, true);
        for (var c = 0; c < array_length(_entry.conditions); ++c) {
            if (!is_string(_entry.conditions[c])) {
                Character_Error(_definitions, _path, _entry.id + ": conditions must be strings."); return false;
            }
        }
    }
    var _definition = {
        id: _data.id, display_name: _data.display_name, source: _path,
        dialogue_path: filename_path(_path) + "dialogue.dialogue",
        dialogues: _data.dialogues, sprites: _sprites,
        portrait_sprite: Character_Sprite(_data.portrait, spr_ui_portrait_placeholder, _path),
        interaction_range: 128
    };
    struct_set(_definitions.npcs, _data.id, _definition);
    struct_set(_definitions.speakers, _data.id, _definition);
    return true;
}

function Character_LoadAll(_definitions, _manifest = "characters/manifest.json") {
    var _paths = Character_ReadJSON(_definitions, _manifest);
    if (!is_array(_paths)) { Character_Error(_definitions, _manifest, "Expected an array of character.json paths."); return; }
    for (var i = 0; i < array_length(_paths); ++i) {
        var _path = _paths[i];
        if (!is_string(_path) || !string_starts_with(_path, "characters/") || string_pos("..", _path) > 0) {
            Character_Error(_definitions, _manifest, "Invalid character configuration path."); continue;
        }
        var _data = Character_ReadJSON(_definitions, _path);
        if (!is_undefined(_data)) Character_Register(_definitions, _data, _path);
    }
}

/// Read editor placements once per fresh run. Restores never re-seed runtime state.
function Character_SeedPlacements(_game) {
    if (_game.state.placements_initialized) return true;
    var _records = {};
    var _valid = true;
    for (var i = 0; i < instance_number(obj_npc_placement); ++i) {
        var _placement = instance_find(obj_npc_placement, i);
        var _id = _placement.character_id;
        if (!is_string(_id) || !struct_exists(_game.definitions.npcs, _id) || struct_exists(_records, _id)) {
            _game.debug_message = "PLACEMENT ERROR: unknown or duplicate character ID '" + string(_id) + "'.";
            show_debug_message(_game.debug_message); _valid = false; continue;
        }
        if (_placement.facing != "up" && _placement.facing != "down" && _placement.facing != "left" && _placement.facing != "right") {
            _game.debug_message = "PLACEMENT ERROR: " + _id + " has invalid facing.";
            show_debug_message(_game.debug_message); _valid = false; continue;
        }
        struct_set(_records, _id, {
            x: _placement.x, y: _placement.y, facing: _placement.facing,
            enabled: _placement.initial_enabled, has_talked: false
        });
    }
    // Reject the entire placement set on ambiguity instead of arbitrarily picking a duplicate.
    _game.state.npcs = _valid ? _records : {};
    _game.state.placements_initialized = true;
    return _valid;
}

function Character_ActorUpdate(_actor, _definition, _runtime) {
    var _moving = _actor.x != _runtime.x || _actor.y != _runtime.y;
    _actor.x = _runtime.x;
    _actor.y = _runtime.y;
    _actor.interaction_enabled = _runtime.enabled;
    var _map = _moving ? _definition.sprites.walk : _definition.sprites.idle;
    var _sprite = struct_get(_map, _runtime.facing);
    if (_actor.sprite_index != _sprite) { _actor.sprite_index = _sprite; _actor.image_index = 0; }
    _actor.image_speed = 0;
    if (_moving) _actor.image_index = (_actor.image_index + delta_time / 1000000 * 8) mod sprite_get_number(_sprite);
    else _actor.image_index = 0;
}
