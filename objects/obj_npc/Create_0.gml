event_inherited();
character_init_dialogue_events();
can_use_tourniquet = true;



//   CprReaction.NEEDS		 starts the CPR minigame
//   CprReaction.REJECT		 refuses + berates the player, adds stress (default)
//   CprReaction.NONE		 no CPR option in their dialogue
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "cpr_reject_generic";   // dialogue key used when they refuse
