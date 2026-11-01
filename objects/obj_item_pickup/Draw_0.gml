var _player = instance_find(obj_player, 0);
var _near = _player != noone && interact_in_range(id, _player);
var _hovered = interact_is_hovered(id);
var _has_sprite = item_icon_sprite != -1 && item_icon_sprite != noone && sprite_exists(item_icon_sprite);

if (_has_sprite) {
    if (_hovered) draw_sprite_highlight(item_icon_sprite, 0, x, y, 1, 1);
    draw_sprite_ext(item_icon_sprite, 0, x, y, 1, 1, 0, c_white, 1);
} else {
    // Temporary medical-item placeholder on the floor.
    draw_set_color(c_black);
    draw_set_alpha(0.35);
    draw_ellipse(x - 18, y + 9, x + 18, y + 17, false);
    draw_set_alpha(1);
    if (_hovered) {
        var _o = HIGHLIGHT_OUTLINE_PX;
        draw_set_color(c_yellow);
        draw_rectangle(x - 14 - _o, y - 10 - _o, x + 14 + _o, y + 10 + _o, false);
    }
    draw_set_color(make_color_rgb(190, 125, 48));
    draw_rectangle(x - 14, y - 10, x + 14, y + 10, false);
    draw_set_color(c_white);
    draw_rectangle(x - 4, y - 8, x + 4, y + 8, false);
    draw_rectangle(x - 8, y - 4, x + 8, y + 4, false);
}

if ((_near || _hovered) && !dialogue_is_active()) {
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(_hovered ? c_yellow : c_white);
    var _text = item_label;
    if (_hovered) _text = _near ? "Click to pick up " + item_label : "Move closer to pick up " + item_label;
    draw_text(x, y - 20, _text);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
draw_set_color(c_white);
