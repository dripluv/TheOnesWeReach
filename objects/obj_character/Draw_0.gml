if (sprite_index != -1 && sprite_index != noone) {
    var _character_scale = variable_instance_exists(id, "npc_visual_scale") ? npc_visual_scale : 1;
    var _draw_width = sprite_get_width(sprite_index) * _character_scale;
    var _draw_height = sprite_get_height(sprite_index) * _character_scale;
    var _draw_x = x - _draw_width * 0.5;
    // Keep the character's feet on the same ground line as the player.
    var _draw_y = y + 6 - _draw_height;

    if (can_interact && instance_exists(obj_player)) {
        var _distance = point_distance(x, y, obj_player.x, obj_player.y);
        if (_distance >= highlight_near && _distance <= highlight_far) {
            shader_set(shd_silhouette);
            draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
                _character_scale * highlight_scale, _character_scale * highlight_scale, 0, c_yellow, 0.78);
            shader_reset();
        }
    }
    draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
        _character_scale, _character_scale, 0, c_white, 1);
}

if (can_interact && instance_exists(obj_player) && !dialogue_is_active()) {
    if (point_distance(x, y, obj_player.x, obj_player.y) <= interaction_range) {
        var _label = display_name + " - Press E to talk";
        var _label_x = x - string_width(_label) * 0.5;
        var _label_y = y - sprite_get_height(sprite_index) * npc_visual_scale - 20;
        draw_set_alpha(0.85);
        draw_set_color(c_black);
        draw_roundrect(_label_x - 4, _label_y - 4, _label_x + string_width(_label) + 4, _label_y + string_height(_label) + 4, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        draw_text(_label_x, _label_y, _label);
    }
}

draw_set_alpha(1);
draw_set_color(c_white);
