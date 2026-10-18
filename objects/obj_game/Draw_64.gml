if (global.toast_time > 0 && global.toast_text != "") {
    var _padding = 8;
    var _right = display_get_gui_width() - 12;
    var _top = 12;
    var _width = string_width(global.toast_text) + _padding * 2;
    var _height = string_height(global.toast_text) + _padding * 2;
    draw_set_alpha(0.88);
    draw_set_color(c_black);
    draw_roundrect(_right - _width, _top, _right, _top + _height, false);
    draw_set_alpha(1);
    draw_set_color(c_yellow);
    draw_text(_right - _width + _padding, _top + _padding, global.toast_text);
    draw_set_color(c_white);
}

if (dialogue_active) {
    var _gui_width = display_get_gui_width();
    var _gui_height = display_get_gui_height();
    var _split_y = floor(_gui_height * 0.33);
    var _margin_x = max(24, floor(_gui_width * 0.05));
    var _content_y = _split_y + 32;
    var _content_width = _gui_width - _margin_x * 2;
    var _line_step = string_height("Mg") + 6;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_black);
    draw_set_alpha(0.60);
    draw_rectangle(0, 0, _gui_width, _split_y, false);
    draw_set_alpha(1);
    draw_rectangle(0, _split_y, _gui_width, _gui_height, false);

    draw_set_color(c_white);
    if (dialogue_stage == "TYPING" || dialogue_stage == "HOLD") {
        var _visible_text = string_copy(dialogue_entry.body, 1, dialogue_reveal_count);
        draw_text_ext(_margin_x, _content_y, _visible_text, _line_step, _content_width);
    } else if (dialogue_stage == "CHOICES") {
        var _option_y = _content_y;
        if (!dialogue_show_body) {
            draw_set_color(c_ltgray);
            draw_text(_margin_x, _option_y, "Ask another question or leave:");
            _option_y += _line_step + 18;
        }
        for (var _i = 0; _i < array_length(dialogue_options); ++_i) {
            var _option = dialogue_options[_i];
            var _prefix = (_i == dialogue_selected_option) ? "> " : "  ";
            var _label = _option.is_action ? "[" + _option.text + "]" : _option.text;
            draw_set_color((_i == dialogue_selected_option) ? c_yellow : (_option.is_action ? c_ltgray : c_white));
            draw_text_ext(_margin_x, _option_y, _prefix + _label, _line_step, _content_width);
            _option_y += string_height_ext(_prefix + _label, _line_step, _content_width) + 16;
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
