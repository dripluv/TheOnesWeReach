var _player = instance_find(obj_player, 0);
var _near = _player != noone && point_distance(x, y, _player.x, _player.y) <= pickup_radius;

if (item_icon_sprite != -1 && item_icon_sprite != noone && sprite_exists(item_icon_sprite)) {
    draw_sprite_ext(item_icon_sprite, 0, x, y, 1, 1, 0, c_white, 1);
} else {
    // Temporary medical-item placeholder on the floor.
    draw_set_color(c_black);
    draw_set_alpha(0.35);
    draw_ellipse(x - 18, y + 9, x + 18, y + 17, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(190, 125, 48));
    draw_rectangle(x - 14, y - 10, x + 14, y + 10, false);
    draw_set_color(c_white);
    draw_rectangle(x - 4, y - 8, x + 4, y + 8, false);
    draw_rectangle(x - 8, y - 4, x + 8, y + 4, false);
}

if (_near) {
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(c_white);
    draw_text(x, y - 20, "E  Pick up " + item_label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
