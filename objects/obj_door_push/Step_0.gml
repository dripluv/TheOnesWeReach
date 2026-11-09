depth = -y;
var _dt = delta_time / 1000000;
var _slide = _dt / max(0.01, open_seconds);

if (is_open) {
    if (open_progress < 1) {
        open_progress = min(1, open_progress + _slide);
    } else if (close_delay >= 0) {
        open_timer += _dt;
       
        if (open_timer >= close_delay && !door_is_occupied()) {
            is_open = false;
            can_interact = true;   
            open_timer = 0;
        }
    }
} else if (open_progress > 0) {
    open_progress = max(0, open_progress - _slide);   
}
