var _dt = delta_time / 1000000;
menu_time += _dt;

// Fade in on start, fade out when leaving, then change room.
if (menu_leaving) {
    menu_fade = min(1, menu_fade + _dt * 2.5);
    if (menu_fade >= 1) room_goto(MENU_PLAY_ROOM);
    exit;
}
menu_fade = max(0, menu_fade - _dt * 1.5);

if (keyboard_check_pressed(vk_anykey)) {
    var _secret_next = ord(string_char_at(menu_secret_code, menu_secret_progress + 1));
    if (keyboard_check_pressed(_secret_next)) menu_secret_progress++;
    else menu_secret_progress = keyboard_check_pressed(ord(string_char_at(menu_secret_code, 1))) ? 1 : 0;
    if (menu_secret_progress >= string_length(menu_secret_code)) {
        menu_secret_progress = 0;
        tutorial_open = false;
        menu_activate("skip");
        exit;
    }
}

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _mouse_moved = (_mx != menu_last_mouse_x || _my != menu_last_mouse_y);
menu_last_mouse_x = _mx;
menu_last_mouse_y = _my;
var _click = mouse_check_button_pressed(mb_left);
var _confirm = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("E"));

// --- Tutorial popup takes all input while open ---------------------------------
if (tutorial_open) {
    if (keyboard_check_pressed(vk_escape)) { tutorial_close(); exit; }
    if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || _confirm) { tutorial_next(); exit; }
    if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"))) { tutorial_back(); exit; }

    if (_click) {
        var _r = tutorial_button_rects;
        if (variable_struct_exists(_r, "close") && menu_point_in(_mx, _my, _r.close)) tutorial_close();
        else if (variable_struct_exists(_r, "next") && menu_point_in(_mx, _my, _r.next)) tutorial_next();
        else if (variable_struct_exists(_r, "back") && menu_point_in(_mx, _my, _r.back)) tutorial_back();
    }
    exit;
}

// --- Main buttons ------------------------------------------------------------------
var _count = array_length(menu_buttons);

// Keyboard: W/S or arrows (also A/D, left/right since buttons are in a row)
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")) || keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"))) {
    menu_selected = (menu_selected - 1 + _count) mod _count;
}
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) {
    menu_selected = (menu_selected + 1) mod _count;
}

// Mouse hover selects, click activates
var _hover = -1;
for (var _i = 0; _i < array_length(menu_button_rects); ++_i) {
    if (menu_point_in(_mx, _my, menu_button_rects[_i])) { _hover = _i; break; }
}
if (_hover != -1 && _mouse_moved) menu_selected = _hover;

if (_click && _hover != -1) {
    menu_selected = _hover;
    menu_activate(menu_buttons[_hover].action);
} else if (_confirm) {
    menu_activate(menu_buttons[menu_selected].action);
}
