var _active_sprite = is_moving ? walk_sprites[facing] : idle_sprites[facing];
var _active_frame = is_moving ? walk_frame : 0;

if (_active_sprite != noone) {
    if (can_interact && instance_exists(obj_player)) {
        var _distance = point_distance(x, y, obj_player.x, obj_player.y);
        if (_distance >= highlight_near && _distance <= highlight_far) {
            shader_set(shd_silhouette);
            draw_sprite_ext(_active_sprite, _active_frame, x, y,
                highlight_scale, highlight_scale, 0, c_yellow, 0.78);
            shader_reset();
        }
    }
    draw_sprite_ext(_active_sprite, _active_frame, x, y-5, 1, 1, 0, c_white, 1);
}

if (can_interact && instance_exists(obj_player)) {
    if (point_distance(x, y, obj_player.x, obj_player.y) <= interaction_range) {
        var _label = "Press E to interact";
        var _label_x = x + 12;
        var _label_y = y - 76;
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
