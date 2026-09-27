if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
var _text = label;
var _colour = make_colour_rgb(236, 230, 211);
switch (role) {
    case "settings_title": _text = "SETTINGS  -  game time continues"; break;
    case "settings_bgm": _text = "BGM  " + string_format(_game.settings.bgm * 100, 0, 0) + "%"; break;
    case "settings_sfx": _text = "SFX  " + string_format(_game.settings.sfx * 100, 0, 0) + "%"; break;
    case "dialogue_speaker": _text = UI_SpeakerName(_game); _colour = make_colour_rgb(226, 218, 192); break;
    case "dialogue_text": _text = DialoguePresentation_Text(_game); break;
    case "dialogue_expiry": _text = _game.state.ending_requested ? "Time has expired. Finish this conversation to continue." : ""; _colour = make_colour_rgb(240, 141, 116); break;
    case "inventory_title": _text = "ITEMS  " + string(_game.inventory_page + 1) + "/" + string(max(1, ceil(array_length(_game.state.inventory) / 3))); break;
    case "title_heading": _text = "THE ONES WE REACH"; break;
    case "title_subtitle": _text = "Prototype foundation"; break;
    case "ending_heading": _text = "RUN COMPLETE"; break;
    case "ending_summary": _text = "Time: " + string_format(_game.state.elapsed_time, 0, 1) + " seconds"
        + "\nStress: " + string(_game.state.stress)
        + "\nItems: " + string(array_length(_game.state.inventory)); break;
    case "debug":
        var _hover = _game.hovered_interactable == noone ? "none" : _game.hovered_interactable.interactable_id;
        var _node = _game.dialogue.active ? _game.dialogue.node_id : "none";
        _text = "DEBUG [F3 hide | F5 capture | F9 restore]#Player: " + string_format(_game.state.player.x, 0, 1) + ", " + string_format(_game.state.player.y, 0, 1)
            + "#Elapsed: " + string_format(_game.state.elapsed_time, 0, 2) + " | Stress: " + string(_game.state.stress)
            + "#Hover: " + _hover + " | Dialogue: " + _node
            + "#Selected: " + (_game.state.selected_item == "" ? "none" : _game.state.selected_item)
            + "#" + _game.debug_message;
        break;
}
var _bounds = UI_InstanceBounds(id);
draw_set_colour(_colour);
draw_set_font(role == "dialogue_text" || role == "dialogue_speaker" ? _game.dialogue_font
    : (role == "title_heading" || role == "ending_heading" ? _game.title_font : -1));
draw_set_halign(role == "dialogue_text" || role == "dialogue_expiry" || role == "debug" ? fa_left : fa_center);
draw_set_valign(role == "dialogue_text" || role == "dialogue_expiry" || role == "debug" ? fa_top : fa_middle);
if (role == "dialogue_text") draw_text(_bounds.left + 4, _bounds.top + 2, _text);
else if (role == "dialogue_expiry" || role == "debug") draw_text_ext(_bounds.left + 4, _bounds.top + 2, _text, 22, _bounds.width - 8);
else draw_text(x, y, _text);
draw_set_font(-1);
draw_set_colour(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
