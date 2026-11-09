
var _w = sprite_get_width(sprite_index);
var _draw_x = flip_x ? x + _w : x;
draw_sprite_ext(sprite_index, 0, _draw_x, y, flip_x ? -1 : 1, 1, 0, c_white, 1);


if (lights_on && glow) {
    var _lx = x + (flip_x ? _w - 58 : 58);  
    var _ly = y + ((flash_state == 0) ? 47 : 34);
    var _col = (flash_state == 0) ? make_color_rgb(255, 60, 60) : make_color_rgb(70, 120, 255);
    var _phase = (flash_clock mod max(0.02, flash_seconds)) / max(0.02, flash_seconds);
    var _pulse = 1 - _phase * 0.5;            

    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.35 * _pulse);
    draw_circle_colour(_lx, _ly, 34, _col, c_black, false);
    draw_set_alpha(0.5 * _pulse);
    draw_circle_colour(_lx, _ly, 12, _col, c_black, false);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
}
