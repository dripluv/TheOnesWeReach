/// todo list  that updates with the story
///
///   todo_add("save_maya", "Find and help Maya");   // adds a task (ignored if it already exists)
///   todo_complete("save_maya");                    // ticks it off (stays on the list, crossed out)
///   todo_remove("save_maya");                      // removes it from the list entirely
///   todo_set_text("save_maya", "New wording");     // reword an existing task
///   todo_has("save_maya")  /  todo_is_done("save_maya")   // check state for branching
///
///	list lives in global.todo_items, so it survives room changes

#macro TODO_TAB_Y          50     // tabs top edge
#macro TODO_TAB_W          92
#macro TODO_TAB_H          28
#macro TODO_PANEL_W        290
#macro TODO_PANEL_GAP      10     // gap between tab and clipboard
#macro TODO_ITEM_GAP       10     // space between tasks
#macro TODO_OPEN_SECONDS   0.22   // slide-in time
#macro TODO_TOGGLE_KEY     vk_tab

#macro TODO_COL_BOARD      make_color_rgb(122, 80, 44)    
#macro TODO_COL_BOARD_DARK make_color_rgb(78, 50, 26)
#macro TODO_COL_PAPER      make_color_rgb(246, 239, 216)
#macro TODO_COL_INK        make_color_rgb(44, 36, 30)
#macro TODO_COL_DONE_INK   make_color_rgb(140, 128, 112)
#macro TODO_COL_CLIP       make_color_rgb(170, 172, 178)
#macro TODO_COL_GLOW       make_color_rgb(255, 214, 110)
#macro TODO_COL_URGENT     make_color_rgb(150, 82, 10)
#macro TODO_COL_CRITICAL   make_color_rgb(165, 20, 20)
#macro TODO_TAG_SCALE      0.7
#macro TODO_TAG_CRITICAL   "(CRITICAL)"

enum TodoPriority {
    ROUTINE,
    URGENT,
    CRITICAL
}

function todo_init() {
    if (!variable_global_exists("todo_items")) global.todo_items = [];
    if (!variable_global_exists("todo_open")) global.todo_open = false;
    if (!variable_global_exists("todo_anim")) global.todo_anim = 0;        // 0 closed -> 1 open
    if (!variable_global_exists("todo_unseen")) global.todo_unseen = false; // glow until opened
}

function todo_find(_id) {
    todo_init();
    for (var _i = 0; _i < array_length(global.todo_items); ++_i) {
        if (global.todo_items[_i].id == _id) return _i;
    }
    return -1;
}

function todo_has(_id) { return todo_find(_id) != -1; }

function todo_is_done(_id) {
    var _i = todo_find(_id);
    return _i != -1 && global.todo_items[_i].done;
}

function todo_add(_id, _text, _notify = true, _priority = TodoPriority.ROUTINE) {
    todo_init();
    if (todo_has(_id)) return false;
    var _item = { id: _id, text: string(_text), done: false, priority: _priority };
    var _at = array_length(global.todo_items);
    for (var _i = 0; _i < array_length(global.todo_items); ++_i) {
        if (todo_item_priority(global.todo_items[_i]) < _priority) {
            _at = _i;
            break;
        }
    }
    array_insert(global.todo_items, _at, _item);
    if (_notify) {
        global.todo_unseen = true;
        ui_show_toast("New task: " + string(_text), 2.5);
        var _typing = audio_play_sfx(snd_typing, 0.8);
        audio_sound_gain(_typing, 0, 1200);
    }
    show_debug_message("TODO + " + _id);
    return true;
}

function todo_complete(_id, _notify = true) {
    var _i = todo_find(_id);
    if (_i == -1 || global.todo_items[_i].done) return false;
    global.todo_items[_i].done = true;
    if (_notify) {
        global.todo_unseen = true;
        ui_show_toast("Done: " + global.todo_items[_i].text, 2.5);
    }
    show_debug_message("TODO done " + _id);
    return true;
}

function todo_remove(_id) {
    var _i = todo_find(_id);
    if (_i == -1) return false;
    array_delete(global.todo_items, _i, 1); 
    show_debug_message("TODO - " + _id);
    return true;
}

function todo_set_text(_id, _text) {
    var _i = todo_find(_id);
    if (_i == -1) return false;
    global.todo_items[_i].text = string(_text);
    return true;
}

function todo_item_priority(_item) {
    return variable_struct_exists(_item, "priority") ? _item.priority : TodoPriority.ROUTINE;
}

function todo_set_priority(_id, _priority) {
    var _i = todo_find(_id);
    if (_i == -1) return false;
    global.todo_items[_i].priority = _priority;
    return true;
}

function todo_has_open_critical() {
    todo_init();
    for (var _i = 0; _i < array_length(global.todo_items); ++_i) {
        var _item = global.todo_items[_i];
        if (!_item.done && todo_item_priority(_item) == TodoPriority.CRITICAL) return true;
    }
    return false;
}

function todo_item_tag_inline(_item) {
    var _tag_w = string_width(" " + TODO_TAG_CRITICAL) * TODO_TAG_SCALE;
    return string_width(_item.text) + 1 + _tag_w <= todo_text_width();
}

function todo_item_height(_item) {
    var _h = string_height_ext(_item.text, -1, todo_text_width());
    if (!_item.done && todo_item_priority(_item) == TodoPriority.CRITICAL && !todo_item_tag_inline(_item)) {
        _h += string_height("M") * TODO_TAG_SCALE;
    }
    return _h;
}

function todo_clear() {
    todo_init();
    global.todo_items = [];
}

function todo_open_count() {
    todo_init();
    var _n = 0;
    for (var _i = 0; _i < array_length(global.todo_items); ++_i) {
        if (!global.todo_items[_i].done) {
            _n += 1;
        }
    }
    return _n;
}

function todo_set_open(_open) {
    todo_init();
    global.todo_open = _open;
    if (_open) global.todo_unseen = false;
}

function todo_toggle() { todo_set_open(!global.todo_open); }

// hidden during the minigame and the breakdown
function todo_ui_visible() {
    return !shift_gameplay_locked() && !treatment_minigame_is_active() && !box_breath_is_active() && !breakdown_is_active();
}

// layout 

function todo_tab_rect() {
    var _gw = display_get_gui_width();
    return [_gw - TODO_TAB_W, TODO_TAB_Y, _gw, TODO_TAB_Y + TODO_TAB_H];
}

function todo_text_width() { return TODO_PANEL_W - 64; }

function todo_panel_height() {
    todo_init();
    var _h = 64; // clip + title
    var _count = array_length(global.todo_items);
    if (_count == 0) {
        _h += string_height("M") + TODO_ITEM_GAP;
    } else {
        for (var _i = 0; _i < _count; ++_i) {
            _h += todo_item_height(global.todo_items[_i]) + TODO_ITEM_GAP;
        }
    }
    return _h + 18;
}

// clipboard location
function todo_panel_rect() {
    var _gw = display_get_gui_width();
    var _x2 = _gw - 12;
    var _y1 = TODO_TAB_Y + TODO_TAB_H + TODO_PANEL_GAP;
    return [_x2 - TODO_PANEL_W, _y1, _x2, _y1 + todo_panel_height()];
}

function todo_point_in(_r, _x, _y) {
    return _x >= _r[0] && _x <= _r[2] && _y >= _r[1] && _y <= _r[3];
}

// prevents hit NPCs underneath.
function todo_mouse_over_ui() {
    todo_init();
    if (!todo_ui_visible()) return false;
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    if (todo_point_in(todo_tab_rect(), _mx, _my)) return true;
    return global.todo_anim > 0.5 && todo_point_in(todo_panel_rect(), _mx, _my);
}

// called every step by obj_game
function todo_update(_seconds) {
    todo_init();
    var _target = global.todo_open ? 1 : 0;
    var _step = _seconds / max(0.01, TODO_OPEN_SECONDS);
    global.todo_anim = (global.todo_anim < _target)
        ? min(_target, global.todo_anim + _step)
        : max(_target, global.todo_anim - _step);

    if (!todo_ui_visible()) return;

    if (keyboard_check_pressed(TODO_TOGGLE_KEY)) todo_toggle();

    if (mouse_check_button_pressed(mb_left)) {
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);
        if (todo_point_in(todo_tab_rect(), _mx, _my)) {
            audio_play_sfx(snd_ui_click);
            todo_toggle();
        }
    }
}

// called from obj_game's Draw GUI
function todo_draw_gui() {
    todo_init();
    if (!todo_ui_visible()) return;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // ---- Tab ----
    var _tab = todo_tab_rect();
    var _hover = todo_point_in(_tab, _mx, _my);
    var _glow = global.todo_unseen ? (0.5 + 0.5 * sin(current_time / 160)) : 0;
    var _poke = (_hover ? 6 : 0) + _glow * 18; // tab slides out a little on hover / when new
    var _tx1 = _tab[0] - _poke;

    if (_glow > 0) {
        var _pad = 4 + _glow * 10;
        draw_set_alpha(0.6 * _glow);
        draw_set_color(TODO_COL_GLOW);
        draw_roundrect_ext(_tx1 - _pad, _tab[1] - _pad, _tab[2] + 8, _tab[3] + _pad, 10 + _pad, 10 + _pad, false);
        draw_set_alpha(1);
    }
    draw_set_color(TODO_COL_BOARD);
    draw_roundrect_ext(_tx1, _tab[1], _tab[2] + 8, _tab[3], 8, 8, false);
    draw_set_color(TODO_COL_BOARD_DARK);
    draw_roundrect_ext(_tx1, _tab[1], _tab[2] + 8, _tab[3], 8, 8, true);

    var _open = todo_open_count();
    var _label = "To Do";
    draw_set_color(TODO_COL_PAPER);
    draw_text(_tx1 + 10, _tab[1] + (TODO_TAB_H - string_height(_label)) * 0.5, _label);
    if (_open > 0) {
        var _badge = string(_open);
        var _bx = _tx1 + 10 + string_width(_label) + 14;
        var _by = _tab[1] + TODO_TAB_H * 0.5;
        draw_set_color((global.todo_unseen || todo_has_open_critical()) ? make_color_rgb(200, 60, 50) : TODO_COL_BOARD_DARK);
        draw_circle(_bx, _by, 9, false);
        draw_set_color(c_white);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text(_bx, _by, _badge);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }

    // clipboard drawing with shapes for now
    if (global.todo_anim <= 0) {
        draw_set_color(c_white);
        return;
    }
    var _t = global.todo_anim;
    var _ease = 1 - power(1 - _t, 3);
    var _r = todo_panel_rect();
    var _slide = (1 - _ease) * (TODO_PANEL_W + 30);
    var _x1 = _r[0] + _slide;
    var _x2 = _r[2] + _slide;
    var _y1 = _r[1];
    var _y2 = _r[3];
    draw_set_alpha(_ease);

    // shadow, board, paper
    draw_set_color(c_black);
    draw_set_alpha(0.3 * _ease);
    draw_roundrect_ext(_x1 + 5, _y1 + 6, _x2 + 5, _y2 + 6, 14, 14, false);
    draw_set_alpha(_ease);
    draw_set_color(TODO_COL_BOARD);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 14, 14, false);
    draw_set_color(TODO_COL_BOARD_DARK);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 14, 14, true);
    var _px1 = _x1 + 12;
    var _py1 = _y1 + 22;
    var _px2 = _x2 - 12;
    var _py2 = _y2 - 12;
    draw_set_color(TODO_COL_PAPER);
    draw_rectangle(_px1, _py1, _px2, _py2, false);

    // metal clip at the top
    var _cx = (_x1 + _x2) * 0.5;
    draw_set_color(TODO_COL_BOARD_DARK);
    draw_roundrect_ext(_cx - 40, _y1 + 4, _cx + 40, _y1 + 30, 6, 6, false);
    draw_set_color(TODO_COL_CLIP);
    draw_roundrect_ext(_cx - 36, _y1 + 6, _cx + 36, _y1 + 28, 6, 6, false);
    draw_set_color(make_color_rgb(120, 122, 128));
    draw_roundrect_ext(_cx - 14, _y1 - 2, _cx + 14, _y1 + 12, 6, 6, true);

    // title
    draw_set_color(TODO_COL_INK);
    var _ty = _y1 + 36;
    draw_text(_px1 + 12, _ty, "To Do");
    draw_set_color(TODO_COL_DONE_INK);
    draw_line(_px1 + 10, _ty + string_height("M") + 4, _px2 - 10, _ty + string_height("M") + 4);

    // tasks
    var _iy = _y1 + 64;
    var _count = array_length(global.todo_items);
    var _text_x = _px1 + 34;
    var _text_w = todo_text_width();
    if (_count == 0) {
        draw_set_color(TODO_COL_DONE_INK);
        draw_text(_px1 + 12, _iy, "Nothing right now.");
    }
    for (var _i = 0; _i < _count; ++_i) {
        var _item = global.todo_items[_i];
        var _h = todo_item_height(_item);
        var _line_h = string_height("M");
        var _prio = _item.done ? TodoPriority.ROUTINE : todo_item_priority(_item);

        // checkbox
        var _bx1 = _px1 + 12;
        var _by1 = _iy + (_line_h - 14) * 0.5;
        draw_set_color(TODO_COL_INK);
        draw_rectangle(_bx1, _by1, _bx1 + 14, _by1 + 14, true);
        if (_item.done) {
            draw_set_color(make_color_rgb(60, 130, 70));
            draw_line_width(_bx1 + 2, _by1 + 7, _bx1 + 6, _by1 + 12, 2);
            draw_line_width(_bx1 + 6, _by1 + 12, _bx1 + 14, _by1 - 1, 2);
        }

        // text crossed out when done
        var _ink = _item.done ? TODO_COL_DONE_INK : TODO_COL_INK;
        if (_prio == TodoPriority.URGENT) _ink = TODO_COL_URGENT;
        if (_prio == TodoPriority.CRITICAL) _ink = TODO_COL_CRITICAL;
        draw_set_color(_ink);
        draw_text_ext(_text_x, _iy, _item.text, -1, _text_w);
        if (_prio == TodoPriority.CRITICAL) {
            draw_text_ext(_text_x + 1, _iy, _item.text, -1, _text_w);
            var _tag_x = _text_x;
            var _tag_y = _iy + string_height_ext(_item.text, -1, _text_w);
            if (todo_item_tag_inline(_item)) {
                _tag_x = _text_x + string_width(_item.text) + 1 + string_width(" ") * TODO_TAG_SCALE;
                _tag_y = _iy + _line_h * (1 - TODO_TAG_SCALE) * 0.8;
            }
            draw_set_alpha(_ease * (0.75 + 0.25 * sin(current_time / 200)));
            draw_text_transformed(_tag_x, _tag_y, TODO_TAG_CRITICAL, TODO_TAG_SCALE, TODO_TAG_SCALE, 0);
            draw_text_transformed(_tag_x + 1, _tag_y, TODO_TAG_CRITICAL, TODO_TAG_SCALE, TODO_TAG_SCALE, 0);
            draw_set_alpha(_ease);
        }
        if (_item.done) {
            var _strike_w = min(_text_w, string_width(_item.text));
            draw_line(_text_x, _iy + _line_h * 0.55, _text_x + _strike_w, _iy + _line_h * 0.55);
        }
        _iy += _h + TODO_ITEM_GAP;
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}
