depth = -y;
if (shift_gameplay_locked()) {
    global.hover_target = noone;
    is_moving = false;
    sprite_index = idle_sprites[facing];
    image_index = 0;
    exit;
}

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

// walking through an obj_door_pull, freeze until the room changes
if (variable_global_exists("door_transitioning") && global.door_transitioning) {
    global.hover_target = noone;
    exit;
}

// check mouse
interact_hover_update();

// New moves/clicks are blocked while UI is busy, but a step that's already
// underway always finishes so the player never gets stuck between tiles.
var _can_input = !(dialogue_is_active() || dialogue_input_consumed()
    || (variable_global_exists("intro_playing") && global.intro_playing)
    || (variable_global_exists("inventory_input_consumed") && global.inventory_input_consumed)
    || tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active() || box_breath_is_active());

// ---- Grid movement --------------------------------------------------------
// Most recently pressed direction wins, so turning corners while holding
// another key feels responsive (instead of left/right always winning).
var _held = [
    keyboard_check(vk_down)  || keyboard_check(ord("S")),
    keyboard_check(vk_left)  || keyboard_check(ord("A")),
    keyboard_check(vk_right) || keyboard_check(ord("D")),
    keyboard_check(vk_up)    || keyboard_check(ord("W"))
];
if (keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S"))) last_pressed_dir = FaceDirection.DOWN;
if (keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A"))) last_pressed_dir = FaceDirection.LEFT;
if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) last_pressed_dir = FaceDirection.RIGHT;
if (keyboard_check_pressed(vk_up)    || keyboard_check_pressed(ord("W"))) last_pressed_dir = FaceDirection.UP;

var _want = -1;
if (_can_input) {
    if (last_pressed_dir != -1 && _held[last_pressed_dir]) {
        _want = last_pressed_dir;
    } else {
        for (var _d = 0; _d < 4; _d++) if (_held[_d]) { _want = _d; break; }
    }
}

// How far we can travel this frame. Leftover distance after reaching a tile
// carries straight into the next step, so holding a key gives one smooth
// glide instead of a tiny stop on every tile.
var _budget = move_speed;

if (is_moving) {
    var _remaining = abs(target_x - x) + abs(target_y - y);
    if (_remaining > _budget) {
        x += sign(target_x - x) * _budget;
        y += sign(target_y - y) * _budget;
        _budget = 0;
    } else {
        x = target_x;
        y = target_y;
        _budget -= _remaining;
        is_moving = false;
    }
}

if (!is_moving && _want != -1) {
    facing = _want;   // always turn to face the key, even if the way is blocked
    var _dx = (_want == FaceDirection.RIGHT) - (_want == FaceDirection.LEFT);
    var _dy = (_want == FaceDirection.DOWN)  - (_want == FaceDirection.UP);
    var _next_x = x + _dx * tile_size;
    var _next_y = y + _dy * tile_size;
    if (!character_cell_blocked(id, _next_x, _next_y)) {
        target_x = _next_x;
        target_y = _next_y;
        is_moving = true;
        if (STRESS_IDLE_RESET_ON_MOVE) stress_timer_reset();
        if (_budget > 0) {
            x += _dx * min(_budget, tile_size);
            y += _dy * min(_budget, tile_size);
        }
    }
}

// Walk cycle keeps running across tiles while moving, resets when stopped
if (is_moving) {
    walk_clock += delta_time / 1000000;
    walk_frame = floor(walk_clock * 8 * _stress_mult) mod 4; // legs slow down with stress too
} else {
    walk_clock = 0;
    walk_frame = 0;
}
sprite_index = is_moving ? walk_sprites[facing] : idle_sprites[facing];
image_index = is_moving ? walk_frame : 0;
depth = -y;
puddle_step_update();

// left click on a highlighted object to interact with it
if (_can_input && mouse_check_button_pressed(mb_left)) {
    var _target = global.hover_target;
    if (_target != noone && instance_exists(_target)) {
        if (interact_in_range(_target, id)) {
            _target.interact();
        } else {
            ui_show_toast("Move closer");
        }
    }
}
