tile_size = 32;
base_move_speed = 4;         // base walking speed
move_speed = base_move_speed; // recalculated from stress
interaction_range = 52;
x = floor(x / tile_size) * tile_size + tile_size * 0.5;
y = floor(y / tile_size) * tile_size + tile_size * 0.5;

facing = FaceDirection.DOWN;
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
sprite_index = idle_sprites[FaceDirection.DOWN];
image_speed = 0;
target_x = x;
target_y = y;
walk_clock = 0;

// STRESS: 0..STRESS_MAX. Carries over between rooms via global.player_stress.
// Change it with stress_add()/stress_reduce() (see character_core) so the bar react
stress = variable_global_exists("player_stress") ? global.player_stress : STRESS_START;

// Gage add a sprite called spr_player_breakdown,
// it plays automatically while the breakdown cutscene is active
breakdown_sprite = asset_get_index("spr_player_breakdown");
