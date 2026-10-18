tile_size = 32;
move_speed = 4;
interaction_range = 52;
x = floor(x / tile_size) * tile_size + tile_size * 0.5;
y = floor(y / tile_size) * tile_size + tile_size * 0.5;

facing = FaceDirection.DOWN;
walk_frame = 0;
is_moving = false;
idle_sprites = [
    spr_player_down_idle,
    spr_player_left_idle,
    spr_player_right_idle,
    spr_player_up_idle
];
walk_sprites = [
    spr_player_down_walk,
    spr_player_left_walk,
    spr_player_right_walk,
    spr_player_up_walk
];
sprite_index = idle_sprites[FaceDirection.DOWN];
image_speed = 0;
target_x = x;
target_y = y;
walk_clock = 0;

// STRESS: 0..STRESS_MAX. Carries over between rooms via global.player_stress.
// Change it with stress_add()/stress_reduce() (see character_core) so the HUD reacts.
stress = variable_global_exists("player_stress") ? global.player_stress : STRESS_START;
