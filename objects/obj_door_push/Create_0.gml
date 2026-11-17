/// Sliding door (pushdoor sprite for now)

slide_direction = 1;
open_seconds = 0.4; 
close_delay = 0.5;
sense_range = 40;
inside_side = -1;
fog_side_ready = false;     
open_timer = 0;       

depth = -y;
is_open = false;      
open_progress = 0;   
can_interact = true;


interaction_range = 52 + point_distance(x, y, (bbox_left + bbox_right + 1) * 0.5, (bbox_top + bbox_bottom + 1) * 0.5);

get_hover_bounds = function() {
    return [bbox_left, bbox_top, bbox_right + 1, bbox_bottom + 1];
};

interact = function() {
    if (is_open) return;
    is_open = true;
    can_interact = false;
    open_timer = 0;
    stress_timer_reset();
    if (!audio_is_playing(snd_sliding_door)) audio_play_sfx(snd_sliding_door);
};


door_is_occupied = function() {
    var _l = bbox_left, _t = bbox_top, _r = bbox_right, _b = bbox_bottom;
    var _hit = false;
    with (obj_player) {
        if (point_in_rectangle(x, y, _l, _t, _r, _b) || point_in_rectangle(target_x, target_y, _l, _t, _r, _b)) _hit = true;
    }
    if (!_hit) with (obj_character) {
        if (point_in_rectangle(x, y, _l, _t, _r, _b)) _hit = true;
    }
    return _hit;
};

player_is_near = function() {
    var _l = bbox_left - sense_range, _t = bbox_top - sense_range;
    var _r = bbox_right + sense_range, _b = bbox_bottom + sense_range;
    var _near = false;
    with (obj_player) {
        if (point_in_rectangle(x, y, _l, _t, _r, _b) || point_in_rectangle(target_x, target_y, _l, _t, _r, _b)) _near = true;
    }
    return _near;
};

detect_inside_side = function() {
    var _cx = (bbox_left + bbox_right + 1) * 0.5;
    var _cy = (bbox_top + bbox_bottom + 1) * 0.5;
    var _up    = fog_outside_tile_at(_cx, bbox_top - 16);
    var _down  = fog_outside_tile_at(_cx, bbox_bottom + 17);
    var _left  = fog_outside_tile_at(bbox_left - 16, _cy);
    var _right = fog_outside_tile_at(bbox_right + 17, _cy);
    if (_up && !_down)    return FaceDirection.UP;
    if (_down && !_up)    return FaceDirection.DOWN;
    if (_left && !_right) return FaceDirection.LEFT;
    if (_right && !_left) return FaceDirection.RIGHT;
    return -1;
};

update_fog_side = function() {
    if (inside_side == -1) return;
    var _p = instance_find(obj_player, 0);
    if (_p == noone) return;
    if (inside_side == FaceDirection.UP || inside_side == FaceDirection.DOWN) {
        if (_p.x < bbox_left || _p.x > bbox_right + 1) return;
        if (_p.y < bbox_top - sense_range || _p.y > bbox_bottom + 1 + sense_range) return;
    } else {
        if (_p.y < bbox_top || _p.y > bbox_bottom + 1) return;
        if (_p.x < bbox_left - sense_range || _p.x > bbox_right + 1 + sense_range) return;
    }
    var _side = 0;
    switch (inside_side) {
        case FaceDirection.UP:    _side = (_p.y < bbox_top) ? 1 : ((_p.y > bbox_bottom + 1) ? -1 : 0); break;
        case FaceDirection.DOWN:  _side = (_p.y > bbox_bottom + 1) ? 1 : ((_p.y < bbox_top) ? -1 : 0); break;
        case FaceDirection.LEFT:  _side = (_p.x < bbox_left) ? 1 : ((_p.x > bbox_right + 1) ? -1 : 0); break;
        case FaceDirection.RIGHT: _side = (_p.x > bbox_right + 1) ? 1 : ((_p.x < bbox_left) ? -1 : 0); break;
    }
    if (_side != 0) fog_set_inside(_side > 0);
};
