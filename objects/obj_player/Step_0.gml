depth = -y;
// mirror stress to global so it survives room changes
stress = clamp(stress, 0, STRESS_MAX);
global.player_stress = stress;
// stress affects movement speed
var _stress_mult = stress_move_multiplier();
move_speed = base_move_speed * _stress_mult;

// stress overload, we can add a more in depth cutscene here later
if (breakdown_is_active()) {
    global.hover_target = noone;
    if (breakdown_sprite != -1 && sprite_exists(breakdown_sprite)) {
        if (sprite_index != breakdown_sprite) image_index = 0;
        sprite_index = breakdown_sprite;
        image_index += sprite_get_speed(breakdown_sprite) / game_get_speed(gamespeed_fps);
    } else {
        sprite_index = idle_sprites[facing];
        image_index = 0;
    }
    exit;
}

sprite_index = is_moving ? walk_sprites[facing] : idle_sprites[facing];
image_index = is_moving ? walk_frame : 0;

// check mouse
interact_hover_update();

if (dialogue_is_active() || dialogue_input_consumed()) {
    exit;
}

if (variable_global_exists("inventory_input_consumed") && global.inventory_input_consumed) {
    exit;
}

if (tourniquet_minigame_is_active() || cpr_minigame_is_active()) {
    exit;
}

if (is_moving) {
    var _remaining = point_distance(x, y, target_x, target_y);
    if (_remaining <= move_speed) {
        x = target_x;
        y = target_y;
        is_moving = false;
        walk_clock = 0;
        walk_frame = 0;
    } else {
        x += sign(target_x - x) * move_speed;
        y += sign(target_y - y) * move_speed;
        walk_clock += delta_time / 1000000;
        walk_frame = floor(walk_clock * 8 * _stress_mult) mod 4; // legs slow down too
    }
} else {
    var _dx = (keyboard_check(vk_right) || keyboard_check(ord("D"))) - (keyboard_check(vk_left) || keyboard_check(ord("A")));
    var _dy = (keyboard_check(vk_down) || keyboard_check(ord("S"))) - (keyboard_check(vk_up) || keyboard_check(ord("W")));
    if (_dx != 0) _dy = 0;

    if (_dx != 0 || _dy != 0) {
        if (_dx < 0) facing = FaceDirection.LEFT;
        if (_dx > 0) facing = FaceDirection.RIGHT;
        if (_dy < 0) facing = FaceDirection.UP;
        if (_dy > 0) facing = FaceDirection.DOWN;

        var _next_x = x + _dx * tile_size;
        var _next_y = y + _dy * tile_size;
        if (!character_cell_blocked(id, _next_x, _next_y)) {
            target_x = _next_x;
            target_y = _next_y;
            is_moving = true;
            if (STRESS_IDLE_RESET_ON_MOVE) stress_timer_reset();
        }
    }
}

// left click on a highlighted object to interact with it
if (mouse_check_button_pressed(mb_left)) {
    var _target = global.hover_target;
    if (_target != noone && instance_exists(_target)) {
        if (interact_in_range(_target, id)) {
            _target.interact();
        } else {
            ui_show_toast("Move closer");
        }
    }
}
