depth = -y;
// Keep stress in range and mirrored to the global so it survives room changes.
stress = clamp(stress, 0, STRESS_MAX);
global.player_stress = stress;
sprite_index = is_moving ? walk_sprites[facing] : idle_sprites[facing];
image_index = is_moving ? walk_frame : 0;

if (dialogue_is_active() || dialogue_input_consumed()) {
    exit;
}

if (variable_global_exists("inventory_input_consumed") && global.inventory_input_consumed) {
    exit;
}

if (tourniquet_minigame_is_active()) {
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
        walk_frame = floor(walk_clock * 8) mod 4;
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

    if (keyboard_check_pressed(ord("E"))) {
        var _target = character_find_interactable(x, y, interaction_range, id);
        if (_target != noone) _target.interact();
    }
}
