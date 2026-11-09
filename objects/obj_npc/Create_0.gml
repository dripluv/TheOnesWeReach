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



//   CprReaction.NEEDS		 starts the CPR minigame
//   CprReaction.REJECT		 refuses + berates the player, adds stress (default)
//   CprReaction.NONE		 no CPR option in their dialogue
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "cpr_reject_generic";   // dialogue key used when they refuse

dialogue_result_key = "";
dialogue_choice_index = -1;
dialogue_result = function(_key, _choice_index) {
    dialogue_result_key = _key;
    dialogue_choice_index = _choice_index;
    event_user(0);
};
