if (open_progress >= 1) exit;   // fully slid into the wall

var _hovered = interact_is_hovered(id);
var _spr = sprite_index;


if (_hovered && !is_open && open_progress <= 0) draw_sprite_highlight(_spr, 0, x, y, image_xscale, image_yscale);
var _w = sprite_get_width(_spr);
var _h = sprite_get_height(_spr);


var _t = 1 - sqr(1 - open_progress);  
var _vis = _w * (1 - _t);
if (_vis >= 1) {
    if (slide_direction >= 0) {
        draw_sprite_part_ext(_spr, 0, 0, 0, _vis, _h, x + _w * _t * image_xscale, y, image_xscale, image_yscale, c_white, 1);
    } else {
        draw_sprite_part_ext(_spr, 0, _w * _t, 0, _vis, _h, x, y, image_xscale, image_yscale, c_white, 1);
    }
}


if (_hovered && !is_open && !dialogue_is_active()) {
    var _p = instance_find(obj_player, 0);
    var _near = _p != noone && interact_in_range(id, _p);
    draw_world_label((bbox_left + bbox_right + 1) * 0.5, bbox_top - 6, _near ? "Door - Click to open" : "Door - Move closer to open");
}
