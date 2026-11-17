var _character_scale = variable_instance_exists(id, "npc_visual_scale") ? npc_visual_scale : 1;
var _hovered = can_interact && interact_is_hovered(id);

if (sprite_index != -1 && sprite_index != noone) {
    var _draw_width = sprite_get_width(sprite_index) * _character_scale;
    var _draw_height = sprite_get_height(sprite_index) * _character_scale;
    var _draw_x = x - _draw_width * 0.5;
   
    var _draw_y = y + 6 - _draw_height;

    // Mouse-over highlight: yellow outline drawn underneath the sprite.
    if (_hovered) {
        draw_sprite_highlight(sprite_index, image_index, _draw_x, _draw_y,
            _character_scale, _character_scale);
    }
    draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y,
        _character_scale, _character_scale, 0, c_white, 1);
}

draw_set_alpha(1);
draw_set_color(c_white);
