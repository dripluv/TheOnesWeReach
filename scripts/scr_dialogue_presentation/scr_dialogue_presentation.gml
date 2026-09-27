// Transient presentation state. Story traversal and node actions stay in scr_dialogue.
function DialoguePresentation_Bounds() {
    for (var i = 0; i < instance_number(obj_ui_label); ++i) {
        var _label = instance_find(obj_ui_label, i);
        if (_label.role == "dialogue_text") return UI_InstanceBounds(_label);
    }
    return { width: 805, height: 190 }; // Used only before the shared UI layer exists.
}

function DialoguePresentation_Init(_game, _text) {
    var _bounds = DialoguePresentation_Bounds();
    draw_set_font(_game.dialogue_font);
    var _line_height = max(1, string_height("Mg") + 6);
    var _max_lines = max(1, floor((_bounds.height - 8) / _line_height));
    var _max_width = max(32, _bounds.width - 12);
    var _pages = [];
    var _page = "";
    var _line = "";
    var _lines = 1;
    // Wrap the complete source once. Revealing a prefix cannot shift later characters.
    for (var c = 1; c <= string_length(_text); ++c) {
        var _char = string_char_at(_text, c);
        if (_char == "\n" || (_line != "" && string_width(_line + _char) > _max_width)) {
            if (_lines >= _max_lines) {
                array_push(_pages, _page + _line);
                _page = "";
                _lines = 1;
            } else {
                _page += _line + "\n";
                ++_lines;
            }
            _line = "";
            if (_char == "\n") continue;
        }
        _line += _char;
    }
    array_push(_pages, _page + _line);
    var _positions = [];
    for (var p = 0; p < array_length(_pages); ++p) {
        var _page_positions = [];
        var _line = "";
        var _row = 0;
        for (var j = 1; j <= string_length(_pages[p]); ++j) {
            var _char = string_char_at(_pages[p], j);
            array_push(_page_positions, { x: string_width(_line), y: _row * _line_height });
            if (_char == "\n") { _line = ""; ++_row; } else _line += _char;
        }
        array_push(_positions, _page_positions);
    }
    _game.dialogue.presentation = { stage: "TYPING", pages: _pages, positions: _positions,
        page_index: 0, reveal: 0, carry: 0 };
    draw_set_font(-1);
}

function DialoguePresentation_Update(_game, _seconds) {
    if (!_game.dialogue.active) return;
    var _p = _game.dialogue.presentation;
    if (_p.stage != "TYPING") return;
    var _length = string_length(_p.pages[_p.page_index]);
    _p.carry += max(0, _seconds) * _game.config.dialogue_chars_per_second;
    var _advance = floor(_p.carry);
    _p.carry -= _advance;
    _p.reveal = min(_length, _p.reveal + _advance);
    if (_p.reveal >= _length) _p.stage = "READY";
}

function DialoguePresentation_Advance(_game) {
    if (!_game.dialogue.active) return false;
    var _p = _game.dialogue.presentation;
    if (_p.stage == "CHOICES") {
        if (array_length(_game.dialogue.visible_choices) == 0) { Dialogue_Close(_game); return true; }
        return false;
    }
    if (_p.stage == "TYPING") {
        _p.reveal = string_length(_p.pages[_p.page_index]);
        _p.carry = 0;
        _p.stage = "READY";
        return true;
    }
    if (_p.page_index + 1 < array_length(_p.pages)) {
        ++_p.page_index;
        _p.reveal = 0;
        _p.carry = 0;
        _p.stage = "TYPING";
        return true;
    }
    if (array_length(_game.dialogue.node.choices) > 0) {
        _p.stage = "CHOICES";
        return true;
    }
    return Dialogue_Continue(_game);
}

function DialoguePresentation_Text(_game) {
    if (!_game.dialogue.active) return "";
    var _p = _game.dialogue.presentation;
    if (_p.stage == "CHOICES") return "";
    return string_copy(_p.pages[_p.page_index], 1, floor(_p.reveal));
}
