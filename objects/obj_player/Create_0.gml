tile_size = 32;
base_move_speed = 4;         // base walking speed
move_speed = base_move_speed; // recalculated from stress
interaction_range = 52;

// Doors: if we came through an obj_door_pull, start where that door says
global.door_transitioning = false;
var _door_spawn = (variable_global_exists("door_spawn") && is_struct(global.door_spawn)) ? global.door_spawn : undefined;
global.door_spawn = undefined;
if (!is_undefined(_door_spawn) && _door_spawn.x >= 0 && _door_spawn.y >= 0) {
    x = _door_spawn.x;
    y = _door_spawn.y;
}

x = floor(x / tile_size) * tile_size + tile_size * 0.5;
y = floor(y / tile_size) * tile_size + tile_size * 0.5;

facing = FaceDirection.DOWN;
if (!is_undefined(_door_spawn) && _door_spawn.facing != -1) facing = _door_spawn.facing;
walk_frame = 0;
is_moving = false;
idle_sprites = [
    PlayerWorldDownIdle,
    PlayerWorldLeftIdle,
    PlayerWorldRightIdle,
    PlayerWorldUpIdle
];
walk_sprites = [
    PlayerWorldDownAnimation,
    PlayerWorldLeftAnimation,
    PlayerWorldRightAnimation,
    PlayerWorldUpAnimation
];
sprite_index = idle_sprites[facing];
image_speed = 0;
target_x = x;
target_y = y;
walk_clock = 0;
last_pressed_dir = -1;   // most recent movement key, so it wins over keys already held
player_visual_scale = 1.5;

// STRESS: 0..STRESS_MAX. Carries over between rooms via global.player_stress.
// Change it with stress_add()/stress_reduce() (see character_core) so the bar react
stress = variable_global_exists("player_stress") ? global.player_stress : STRESS_START;

// Gage add a sprite called spr_player_breakdown,
// it plays automatically while the breakdown cutscene is active
breakdown_sprite = asset_get_index("spr_player_breakdown");
