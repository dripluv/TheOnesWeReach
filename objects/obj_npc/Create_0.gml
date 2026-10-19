event_inherited();
image_speed = 0;
npc_visual_scale = 1.5;

dialogue_method = function(_speaker) {
    with (_speaker) {
        event_user(1);
    }
};
can_interact = true;
config.dialogue_method = dialogue_method;
config.can_interact = can_interact;
can_use_tourniquet = true;

dialogue_result_key = "";
dialogue_choice_index = -1;
dialogue_result = function(_key, _choice_index) {
    dialogue_result_key = _key;
    dialogue_choice_index = _choice_index;
    event_user(0);
};
