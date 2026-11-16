var _character_scale = variable_instance_exists(id, "npc_visual_scale") ? npc_visual_scale : 1;
var _hovered = can_interact && interact_is_hovered(id);

if (can_interact && instance_exists(obj_player) && !dialogue_is_active() && !fog_point_hidden(x, y)) {
    var _in_range = interact_in_range(id, obj_player);
    if (_hovered || _in_range) {
        var _label = display_name;
        if (_hovered) _label += (_in_range ? " - Click to " : " - Move closer to ") + interaction_verb;
        var _sprite_h = (sprite_index != -1 && sprite_index != noone) ? sprite_get_height(sprite_index) : 32;
        var _label_x = x - string_width(_label) * 0.5;
        var _label_y = y - _sprite_h * _character_scale - 20;
        draw_set_alpha(0.85);
        draw_set_color(c_black);
        draw_roundrect(_label_x - 4, _label_y - 4, _label_x + string_width(_label) + 4, _label_y + string_height(_label) + 4, false);
        draw_set_alpha(1);
        draw_set_color(_hovered ? c_yellow : c_white);
        draw_text(_label_x, _label_y, _label);
    }
}

draw_set_alpha(1);
draw_set_color(c_white);
