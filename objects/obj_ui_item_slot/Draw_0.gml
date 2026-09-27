if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
var _index = _game.inventory_page * 3 + slot_index;
var _has_item = _index < array_length(_game.state.inventory);
var _selected = _has_item && _game.state.selected_item == _game.state.inventory[_index];
image_blend = _selected ? make_colour_rgb(226, 218, 192) : c_white;
draw_self();
image_blend = c_white;
if (_has_item) {
    var _item_id = _game.state.inventory[_index];
    var _name = struct_exists(_game.definitions.items, _item_id) ? struct_get(_game.definitions.items, _item_id).display_name : _item_id;
    if (struct_exists(_game.definitions.items, _item_id)) {
        var _icon = struct_get(_game.definitions.items, _item_id).icon_sprite;
        draw_sprite_ext(_icon, 0, x - 32, y, 0.65, 0.65, 0, c_white, 1);
    }
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(make_colour_rgb(236, 230, 211));
    draw_text_ext(x + 14, y, _name, 14, max(40, sprite_width * abs(image_xscale) - 48));
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

