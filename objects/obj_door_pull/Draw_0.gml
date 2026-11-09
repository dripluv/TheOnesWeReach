
var _r = get_trigger_rect();
var _p = instance_find(obj_player, 0);
var _near = _p != noone && point_in_rectangle(_p.x, _p.y, _r[0] - 32, _r[1] - 32, _r[2] + 32, _r[3] + 32);
var _hovered = world_mouse_hovering(_r[0], _r[1], _r[2], _r[3]);

if (_hovered) {
   
    draw_sprite_highlight(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle);
    draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, c_white, 1);
    var _label = get_door_label();
    if (_label != "") draw_world_label((bbox_left + bbox_right + 1) * 0.5, bbox_top - 6, _label);
} else {
    var _spr = (_near && sprite_exists(outline_sprite)) ? outline_sprite : sprite_index;
    draw_sprite_ext(_spr, image_index, x, y, image_xscale, image_yscale, image_angle, c_white, 1);
}
