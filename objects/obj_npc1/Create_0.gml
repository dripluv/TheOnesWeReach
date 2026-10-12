event_inherited();
var _npc_config = new CharacterConfig("NPC 1", function(_speaker) {
    ui_show_toast("Interaction successful: " + _speaker.display_name);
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
