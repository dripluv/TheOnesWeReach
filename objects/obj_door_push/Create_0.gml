/// Sliding door (pushdoor sprite for now)

slide_direction = 1;
open_seconds = 0.4; 
close_delay = 5;     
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
