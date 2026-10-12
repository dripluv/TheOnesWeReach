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
