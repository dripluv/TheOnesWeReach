depth = -y;
var _dt = delta_time / 1000000;
var _slide = _dt / max(0.01, open_seconds);

if (!fog_side_ready) {
    if (inside_side == -1) inside_side = detect_inside_side();
    fog_side_ready = true;
}
if (player_is_near()) {
    interact();
    open_timer = 0;
}

if (is_open) {
    if (open_progress < 1) {
        open_progress = min(1, open_progress + _slide);
    } else if (close_delay >= 0) {
        open_timer += _dt;
       
        if (open_timer >= close_delay && !door_is_occupied()) {
            is_open = false;
            can_interact = true;   
            open_timer = 0;
            if (!audio_is_playing(snd_sliding_door)) audio_play_sfx(snd_sliding_door);
        }
    }
} else if (open_progress > 0) {
    open_progress = max(0, open_progress - _slide);   
}

update_fog_side();
