var _w = display_get_gui_width();
var _h = display_get_gui_height();
var _cx = _w * 0.5;
var _t = menu_time;
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

var _old_filter = gpu_get_texfilter();
gpu_set_texfilter(false); // keep pixel art crisp when scaled up

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);

// ===== Background: night sky fading into a dark street ========================
var _ground_y = round(_h * 0.74);
var _sky_top = make_color_rgb(8, 10, 22);
var _sky_low = make_color_rgb(38, 24, 36);
draw_rectangle_color(0, 0, _w, _ground_y, _sky_top, _sky_top, _sky_low, _sky_low, false);
var _street_top = make_color_rgb(30, 28, 34);
var _street_low = make_color_rgb(10, 10, 14);
draw_rectangle_color(0, _ground_y, _w, _h, _street_top, _street_top, _street_low, _street_low, false);
draw_set_color(make_color_rgb(70, 62, 70));
draw_line_width(0, _ground_y, _w, _ground_y, 2);

// ===== Ambulance light glow (additive, pulses red / blue) ======================
var _amb_scale = menu_ambulance_scale;
var _amb_w = sprite_get_width(menu_ambulance_sprite) * _amb_scale;
var _amb_h = sprite_get_height(menu_ambulance_sprite) * _amb_scale;
var _amb_x = _cx - _amb_w * 0.5;
var _amb_y = _ground_y + 24 - _amb_h;

gpu_set_blendmode(bm_add);
var _red_a = 0.5 + 0.5 * sin(_t * 6);
var _blue_a = 0.5 + 0.5 * sin(_t * 6 + pi);
draw_circle_color(_cx - _amb_w * 0.35, _amb_y + _amb_h * 0.25, 260, merge_color(c_black, make_color_rgb(200, 30, 40), _red_a * 0.55), c_black, false);
draw_circle_color(_cx + _amb_w * 0.35, _amb_y + _amb_h * 0.25, 260, merge_color(c_black, make_color_rgb(40, 70, 220), _blue_a * 0.55), c_black, false);
gpu_set_blendmode(bm_normal);

// ===== Title =================================================================
draw_set_halign(fa_center);
draw_set_valign(fa_top);
var _title_scale = 5;
var _title_y = round(_h * 0.07);
draw_set_color(c_black);
draw_set_alpha(0.6);
draw_text_transformed(_cx + 4, _title_y + 5, menu_title, _title_scale, _title_scale, 0);
draw_set_alpha(1);
draw_set_color(make_color_rgb(245, 238, 225));
draw_text_transformed(_cx, _title_y, menu_title, _title_scale, _title_scale, 0);

var _team_y = _title_y + string_height(menu_title) * _title_scale + 6;
draw_set_color(make_color_rgb(225, 180, 90));
draw_text_transformed(_cx, _team_y, "- " + menu_team + " -", 2, 2, 0);

// ===== Scene: characters, ambulance, player ==================================
// Feet line for the characters (a little in front of the ambulance's wheels)
var _cs = menu_character_scale;
var _char_w = 32 * _cs;
var _feet_y = _ground_y + 18;
var _inner_gap = 24;   // gap between the ambulance and the nearest character
var _step = _char_w + 6;

// Soft shadows under everyone
draw_set_color(c_black);
draw_set_alpha(0.35);
draw_ellipse(_amb_x + 20, _ground_y + 8, _amb_x + _amb_w - 20, _ground_y + 40, false);
draw_set_alpha(1);

// Ambulance (frame flips for the flashing lights)
var _amb_frame = floor(_t * 3) mod max(1, sprite_get_number(menu_ambulance_sprite));
draw_sprite_ext(menu_ambulance_sprite, _amb_frame, _amb_x, _amb_y, _amb_scale, _amb_scale, 0, c_white, 1);

// Left group (array is outer -> inner)
var _left_count = array_length(menu_left_characters);
for (var _i = 0; _i < _left_count; ++_i) {
    var _spr = menu_left_characters[_i];
    var _slot = _left_count - 1 - _i; // 0 = closest to the ambulance
    var _x = _amb_x - _inner_gap - _char_w - _slot * _step;
    var _bob = round(sin(_t * 2 + _i * 1.3) * 2);
    var _y = _feet_y - sprite_get_height(_spr) * _cs + _bob - _slot * 6;
    draw_set_color(c_black); draw_set_alpha(0.3);
    draw_ellipse(_x + 16, _feet_y - _slot * 6 - 8, _x + _char_w - 16, _feet_y - _slot * 6 + 6, false);
    draw_set_alpha(1);
    draw_sprite_ext(_spr, 0, _x, _y, _cs, _cs, 0, c_white, 1);
}

// Right group (array is inner -> outer)
var _right_count = array_length(menu_right_characters);
for (var _i = _right_count - 1; _i >= 0; --_i) {
    var _spr = menu_right_characters[_i];
    var _x = _amb_x + _amb_w + _inner_gap + _i * _step;
    var _bob = round(sin(_t * 2 + 2 + _i * 1.3) * 2);
    var _y = _feet_y - sprite_get_height(_spr) * _cs + _bob - _i * 6;
    draw_set_color(c_black); draw_set_alpha(0.3);
    draw_ellipse(_x + 16, _feet_y - _i * 6 - 8, _x + _char_w - 16, _feet_y - _i * 6 + 6, false);
    draw_set_alpha(1);
    draw_sprite_ext(_spr, 0, _x, _y, _cs, _cs, 0, c_white, 1);
}

// Player, front and centre (in front of the ambulance)
var _ps = menu_player_scale;
var _pw = sprite_get_width(menu_player_sprite) * _ps;
var _ph = sprite_get_height(menu_player_sprite) * _ps;
var _px = _cx - _pw * 0.5;
var _player_feet = _ground_y + 60;
var _py = _player_feet - _ph + round(sin(_t * 2.2) * 2);
draw_set_color(c_black); draw_set_alpha(0.45);
draw_ellipse(_px + 24, _player_feet - 10, _px + _pw - 24, _player_feet + 8, false);
draw_set_alpha(1);
draw_sprite_ext(menu_player_sprite, 0, _px, _py, _ps, _ps, 0, c_white, 1);

// ===== Buttons ===============================================================
var _btn_w = 220;
var _btn_h = 54;
var _btn_gap = 30;
var _btn_count = array_length(menu_buttons);
var _row_w = _btn_count * _btn_w + (_btn_count - 1) * _btn_gap;
var _btn_x0 = _cx - _row_w * 0.5;
var _btn_y = _h - _btn_h - 34;
menu_button_rects = [];

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var _i = 0; _i < _btn_count; ++_i) {
    var _bx = _btn_x0 + _i * (_btn_w + _btn_gap);
    var _sel = (_i == menu_selected) && !tutorial_open;
    array_push(menu_button_rects, [_bx, _btn_y, _bx + _btn_w, _btn_y + _btn_h]);

    draw_set_alpha(0.88);
    draw_set_color(_sel ? make_color_rgb(60, 50, 32) : make_color_rgb(26, 26, 34));
    draw_rectangle(_bx, _btn_y, _bx + _btn_w, _btn_y + _btn_h, false);
    draw_set_alpha(1);
    draw_set_color(_sel ? c_yellow : make_color_rgb(120, 120, 130));
    draw_rectangle(_bx, _btn_y, _bx + _btn_w, _btn_y + _btn_h, true);
    if (_sel) draw_rectangle(_bx - 1, _btn_y - 1, _bx + _btn_w + 1, _btn_y + _btn_h + 1, true);

    draw_set_color(_sel ? c_yellow : c_white);
    draw_text_transformed(_bx + _btn_w * 0.5, _btn_y + _btn_h * 0.5, menu_buttons[_i].label, 2, 2, 0);
}

// ===== Tutorial popup ========================================================
if (tutorial_open) {
    draw_set_color(c_black);
    draw_set_alpha(0.72);
    draw_rectangle(0, 0, _w, _h, false);
    draw_set_alpha(1);

    var _pw2 = min(820, _w - 60);
    var _ph2 = min(500, _h - 60);
    var _x1 = _cx - _pw2 * 0.5;
    var _y1 = _h * 0.5 - _ph2 * 0.5;
    var _x2 = _x1 + _pw2;
    var _y2 = _y1 + _ph2;

    draw_set_color(make_color_rgb(22, 22, 30));
    draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_color(c_yellow);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_rectangle(_x1 + 1, _y1 + 1, _x2 - 1, _y2 - 1, true);

    var _page = tutorial_pages[tutorial_page];
    var _pad = 28;

    // Header
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_yellow);
    draw_text_transformed(_x1 + _pad, _y1 + _pad - 6, _page.title, 2.5, 2.5, 0);
    draw_set_color(make_color_rgb(150, 150, 160));
    draw_set_halign(fa_right);
    draw_text_transformed(_x2 - _pad - 44, _y1 + _pad, string(tutorial_page + 1) + " / " + string(array_length(tutorial_pages)), 1.5, 1.5, 0);
    draw_set_halign(fa_left);

    // Body text (wrapped). Shrinks the text scale if a page is too long to fit.
    var _sep = string_height("M") + 3;
    var _ty = _y1 + _pad + 52;
    var _body_bottom = _y2 - _pad - 60;   // leave room for the buttons
    var _body_scale = 1.5;
    var _wrap = 0;
    while (true) {
        _wrap = (_pw2 - _pad * 2 - 24) / _body_scale;
        var _total = 0;
        for (var _l = 0; _l < array_length(_page.lines); ++_l) {
            _total += string_height_ext(_page.lines[_l], _sep, _wrap) * _body_scale + 12;
        }
        if (_ty + _total <= _body_bottom || _body_scale <= 1) break;
        _body_scale = max(1, _body_scale - 0.125);
    }
    for (var _l = 0; _l < array_length(_page.lines); ++_l) {
        var _line = _page.lines[_l];
        draw_set_color(c_yellow);
        draw_text_transformed(_x1 + _pad, _ty, "-", _body_scale, _body_scale, 0);
        draw_set_color(make_color_rgb(225, 225, 230));
        draw_text_ext_transformed(_x1 + _pad + 20, _ty, _line, _sep, _wrap, _body_scale, _body_scale, 0);
        _ty += string_height_ext(_line, _sep, _wrap) * _body_scale + 12;
    }

    // Buttons: Close (X), Back, Next / Done
    tutorial_button_rects = {};
    var _close = [_x2 - _pad - 30, _y1 + _pad - 8, _x2 - _pad + 6, _y1 + _pad + 28];
    tutorial_button_rects.close = _close;
    var _close_hover = menu_point_in(_mx, _my, _close);
    draw_set_color(_close_hover ? c_yellow : make_color_rgb(150, 150, 160));
    draw_rectangle(_close[0], _close[1], _close[2], _close[3], true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_transformed((_close[0] + _close[2]) * 0.5, (_close[1] + _close[3]) * 0.5, "X", 2, 2, 0);

    var _sb_w = 150;
    var _sb_h = 44;
    var _sb_y = _y2 - _pad - _sb_h + 8;
    var _is_last = tutorial_page >= array_length(tutorial_pages) - 1;
    var _next = [_x2 - _pad - _sb_w, _sb_y, _x2 - _pad, _sb_y + _sb_h];
    tutorial_button_rects.next = _next;
    var _labels = [[_next, _is_last ? "Done" : "Next >"]];
    if (tutorial_page > 0) {
        var _back = [_x1 + _pad, _sb_y, _x1 + _pad + _sb_w, _sb_y + _sb_h];
        tutorial_button_rects.back = _back;
        array_push(_labels, [_back, "< Back"]);
    }
    for (var _b = 0; _b < array_length(_labels); ++_b) {
        var _r = _labels[_b][0];
        var _hov = menu_point_in(_mx, _my, _r);
        draw_set_color(_hov ? make_color_rgb(60, 50, 32) : make_color_rgb(34, 34, 44));
        draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
        draw_set_color(_hov ? c_yellow : make_color_rgb(120, 120, 130));
        draw_rectangle(_r[0], _r[1], _r[2], _r[3], true);
        draw_set_color(_hov ? c_yellow : c_white);
        draw_text_transformed((_r[0] + _r[2]) * 0.5, (_r[1] + _r[3]) * 0.5, _labels[_b][1], 1.75, 1.75, 0);
    }

    // Hint
    draw_set_color(make_color_rgb(120, 120, 130));
    draw_text((_x1 + _x2) * 0.5, _sb_y + _sb_h * 0.5, "Arrow keys / Enter  -  Esc to close");
}

// ===== Fade ==================================================================
if (menu_fade > 0) {
    draw_set_color(c_black);
    draw_set_alpha(menu_fade);
    draw_rectangle(0, 0, _w, _h, false);
}

// Reset draw state
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
gpu_set_texfilter(_old_filter);
