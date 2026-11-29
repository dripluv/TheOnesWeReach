depth = -y;

var _p = instance_find(obj_player, 0);
if (_p == noone) exit;


if (is_transitioning) {
    fade = min(1, fade + (delta_time / 1000000) / max(0.01, fade_seconds));
    if (fade >= 1) {
        global.door_spawn = {
            x: spawn_x,
            y: spawn_y,
            facing: (spawn_facing == -1) ? _p.facing : spawn_facing
        };
        patient_mark_room_exit(room);
        room_goto(target_room);
    }
    exit;
}

var _r = get_trigger_rect();
var _inside = point_in_rectangle(_p.x, _p.y, _r[0], _r[1], _r[2], _r[3]);
if (!_inside) {
    armed = true;
    warned = false;
    exit;
}


if (!armed || shift_gameplay_locked()) exit;
if (dialogue_is_active() || breakdown_is_active()) exit;

if (target_room == noone || !room_exists(target_room)) {
    if (!warned) {
        ui_show_toast(dead_end_text);
        warned = true;
    }
    exit;
}

is_transitioning = true;
if (object_index == obj_door_pull) audio_play_sfx(snd_door);
global.door_transitioning = true;   
stress_timer_reset();
