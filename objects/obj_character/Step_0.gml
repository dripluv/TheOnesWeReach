depth = -y;

var _active_sprite = is_moving ? walk_sprites[facing] : idle_sprites[facing];
if (_active_sprite != noone) {
    sprite_index = _active_sprite;
    image_speed = 0;
    image_index = is_moving ? walk_frame : 0;
}
