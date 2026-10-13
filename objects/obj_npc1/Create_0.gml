event_inherited();
var _npc_config = new CharacterConfig("NPC 1", function(_speaker) {
    _speaker.dialogue("npc1_root", 0.04, 0.5);
});
_npc_config.can_interact = true;
apply_character_config(_npc_config);
idle_sprites = [
    spr_npc1_down_idle,
    spr_npc1_left_idle,
    spr_npc1_right_idle,
    spr_npc1_up_idle
];
walk_sprites = [
    spr_npc1_down_walk,
    spr_npc1_left_walk,
    spr_npc1_right_walk,
    spr_npc1_up_walk
];
sprite_index = idle_sprites[FaceDirection.DOWN];
facing = FaceDirection.DOWN;

dialogue_result = function(_key, _choice_index) {
    switch (_key) {
        case "npc1_root":
            switch (_choice_index) {
                case 0: dialogue("npc1_branch_two", 0.025, 0.5); break;
                case 1: dialogue("npc1_branch_one", 0.07, 0.5); break;
                case 2: dialogue("npc1_ending_4", 0.04, 2.0); break;
            }
            break;

        case "npc1_branch_two":
            if (_choice_index == 0) dialogue("npc1_ending_1", 0.04, 0.75);
            if (_choice_index == 1) dialogue("npc1_ending_2", 0.04, 0.75);
            break;

        case "npc1_branch_one":
            if (_choice_index == 0) dialogue("npc1_ending_3", 0.04, 0.75);
            break;
    }
};
