// inventory contract
function inventory_init() {
    if (!variable_global_exists("inventory")) global.inventory = [];
    if (!variable_global_exists("inventory_capacity")) global.inventory_capacity = 4;
}

function inventory_find(_item_id) {
    inventory_init();
    for (var _i = 0; _i < array_length(global.inventory); ++_i) {
        if (global.inventory[_i].id == _item_id) return _i;
    }
    return -1;
}

function inventory_count(_item_id) {
    var _index = inventory_find(_item_id);
    return _index >= 0 ? global.inventory[_index].count : 0;
}

function inventory_has(_item_id, _quantity = 1) {
    return inventory_count(_item_id) >= _quantity;
}

function inventory_add(_item_id, _label = "", _icon_sprite = -1, _quantity = 1) {
    inventory_init();
    if (_quantity <= 0 || !is_string(_item_id) || _item_id == "") return false;

    var _index = inventory_find(_item_id);
    if (_index >= 0) {
        var _existing = global.inventory[_index];
        _existing.count += _quantity;
        if (_existing.label == "" && _label != "") _existing.label = _label;
        if (_existing.icon_sprite == -1 && _icon_sprite != -1) _existing.icon_sprite = _icon_sprite;
        global.inventory[_index] = _existing;
        return true;
    }

    if (array_length(global.inventory) >= global.inventory_capacity) {
        ui_show_toast("Inventory full");
        return false;
    }

    array_push(global.inventory, {
        id: _item_id,
        label: _label == "" ? _item_id : _label,
        icon_sprite: _icon_sprite,
        count: _quantity
    });
    return true;
}

function inventory_remove(_item_id, _quantity = 1) {
    if (!inventory_has(_item_id, _quantity)) return false;
    var _index = inventory_find(_item_id);
    var _item = global.inventory[_index];
    _item.count -= _quantity;
    if (_item.count <= 0) {
        array_delete(global.inventory, _index, 1); // edits in place (it returns nothing)
    } else {
        global.inventory[_index] = _item;
    }
    return true;
}

function inventory_draw_gui() {
    inventory_init();

    var _gui_width = display_get_gui_width();
    var _gui_height = display_get_gui_height();
    var _slot_size = 54;
    var _slot_gap = 8;
    var _slot_count = max(1, global.inventory_capacity);
    var _slots_width = _slot_count * _slot_size + (_slot_count - 1) * _slot_gap;
    var _slots_x = _gui_width - _slots_width - 16;
    var _slots_y = _gui_height - _slot_size - 16;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    for (var _i = 0; _i < _slot_count; ++_i) {
        var _slot_x = _slots_x + _i * (_slot_size + _slot_gap);
        var _slot_y = _slots_y;
        draw_set_color(make_color_rgb(38, 38, 46));
        draw_rectangle(_slot_x, _slot_y, _slot_x + _slot_size, _slot_y + _slot_size, false);
        draw_set_color(make_color_rgb(120, 120, 130));
        draw_rectangle(_slot_x, _slot_y, _slot_x + _slot_size, _slot_y + _slot_size, true);

        if (_i < array_length(global.inventory)) {
            var _item = global.inventory[_i];
            var _icon = _item.icon_sprite;
            if (_icon != -1 && _icon != noone && sprite_exists(_icon)) {
                var _scale = min((_slot_size - 12) / max(1, sprite_get_width(_icon)),
                    (_slot_size - 12) / max(1, sprite_get_height(_icon)));
                var _icon_x = _slot_x + _slot_size * 0.5
                    - (sprite_get_width(_icon) * 0.5 - sprite_get_xoffset(_icon)) * _scale;
                var _icon_y = _slot_y + _slot_size * 0.5
                    - (sprite_get_height(_icon) * 0.5 - sprite_get_yoffset(_icon)) * _scale;
                draw_sprite_ext(_icon, 0, _icon_x, _icon_y,
                    _scale, _scale, 0, c_white, 1);
            } else {
                // temporary medical-item placeholder: amber box plus a white cross
                draw_set_color(make_color_rgb(190, 125, 48));
                draw_rectangle(_slot_x + 12, _slot_y + 12, _slot_x + _slot_size - 12, _slot_y + _slot_size - 12, false);
                draw_set_color(c_white);
                draw_rectangle(_slot_x + 23, _slot_y + 17, _slot_x + 31, _slot_y + 37, false);
                draw_rectangle(_slot_x + 17, _slot_y + 23, _slot_x + 37, _slot_y + 31, false);
            }
            if (_item.count > 1) {
                draw_set_color(c_white);
                draw_text(_slot_x + _slot_size - 16, _slot_y + _slot_size - 20, string(_item.count));
            }
        }
    }

    // hover tooltip
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    for (var _i = 0; _i < min(_slot_count, array_length(global.inventory)); ++_i) {
        var _slot_x = _slots_x + _i * (_slot_size + _slot_gap);
        if (_mx >= _slot_x && _mx <= _slot_x + _slot_size && _my >= _slots_y && _my <= _slots_y + _slot_size) {
            inventory_draw_tooltip(global.inventory[_i].label, _slot_x + _slot_size * 0.5, _slots_y - 6);
            break;
        }
    }

    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// small name box centred above 
function inventory_draw_tooltip(_text, _x, _bottom) {
    var _pad = 6;
    var _w = string_width(_text) + _pad * 2;
    var _h = string_height(_text) + _pad * 2;
    var _left = clamp(_x - _w * 0.5, 4, display_get_gui_width() - _w - 4);
    var _top = _bottom - _h;

    draw_set_alpha(0.9);
    draw_set_color(make_color_rgb(24, 24, 30));
    draw_rectangle(_left, _top, _left + _w, _top + _h, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(120, 120, 130));
    draw_rectangle(_left, _top, _left + _w, _top + _h, true);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text(_left + _pad, _top + _pad, _text);
}
