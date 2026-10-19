// Temporary inventory contract.
// Items are intentionally data-driven so NPC rewards and real item sprites can
// replace the floor pickup without changing the HUD or minigame callers.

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
        global.inventory = array_delete(global.inventory, _index, 1);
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
    var _padding = 12;
    var _slot_count = max(1, global.inventory_capacity);
    var _panel_width = _padding * 2 + _slot_count * _slot_size + (_slot_count - 1) * _slot_gap;
    var _panel_height = 92;
    var _panel_x = _gui_width - _panel_width - 16;
    var _panel_y = _gui_height - _panel_height - 16;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.86);
    draw_set_color(c_black);
    draw_roundrect(_panel_x, _panel_y, _panel_x + _panel_width, _panel_y + _panel_height, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(200, 170, 90));
    draw_roundrect(_panel_x, _panel_y, _panel_x + _panel_width, _panel_y + _panel_height, true);
    draw_set_color(c_white);
    draw_text(_panel_x + _padding, _panel_y + 8, "INVENTORY");

    for (var _i = 0; _i < _slot_count; ++_i) {
        var _slot_x = _panel_x + _padding + _i * (_slot_size + _slot_gap);
        var _slot_y = _panel_y + 30;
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
                draw_sprite_ext(_icon, 0, _slot_x + _slot_size * 0.5, _slot_y + _slot_size * 0.5,
                    _scale, _scale, 0, c_white, 1);
            } else {
                // Temporary medical-item placeholder: amber box plus a white cross.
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
        } else {
            draw_set_color(make_color_rgb(90, 90, 100));
            draw_text(_slot_x + 20, _slot_y + 16, "-");
        }
    }

    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
