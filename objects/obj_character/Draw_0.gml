var _character_scale = variable_instance_exists(id, "npc_visual_scale") ? npc_visual_scale : 1;
var _hovered = can_interact && interact_is_hovered(id);

if (sprite_index != -1 && sprite_index != noone) {
    var _draw_width = sprite_get_width(sprite_index) * _character_scale;
    var _draw_height = sprite_get_height(sprite_index) * _character_scale;
    var _draw_x = x - _draw_width * 0.5;
    // Keep the character's feet on the same ground line as the player.
    var _draw_y = y + 6 - _draw_height;

    // Mouse-over highlight: yellow outline drawn underneath the sprite.
    if (_hovered) {
        draw_sprite_highlight(sprite_index, image_index, _draw_x, _draw_y,
            _character_scale, _character_scale);
    }
    draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
        _character_scale, _character_scale, 0, c_white, 1);
}

if (can_interact && instance_exists(obj_player) && !dialogue_is_active()) {
    var _in_range = interact_in_range(id, obj_player);
    if (_hovered || _in_range) {
        var _label = display_name;
        if (_hovered) _label += _in_range ? " - Click to talk" : " - Move closer to talk";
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
