// The sprites' origin is top-left, but x/y is the CENTER of the player's tile.
// Draw the sprite centered on x with its feet on the same ground line as NPCs
// (see obj_character Draw), so what you see matches where collision thinks you are.
if (sprite_index != -1 && sprite_index != noone) {
    var _s = player_visual_scale;
    var _w = sprite_get_width(sprite_index) * _s;
    var _h = sprite_get_height(sprite_index) * _s;
    var _draw_x = round(x - _w * 0.5 + sprite_get_xoffset(sprite_index) * _s);
    var _draw_y = round(y + 6 - _h + sprite_get_yoffset(sprite_index) * _s);
    draw_sprite_ext(sprite_index, image_index, _draw_x, _draw_y, _s, _s, 0, c_white, 1);
}
