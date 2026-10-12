event_inherited();
var _player_config = new CharacterConfig("Player", undefined);
_player_config.move_speed = 4;
apply_character_config(_player_config);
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
target_x = x;
target_y = y;
walk_clock = 0;
