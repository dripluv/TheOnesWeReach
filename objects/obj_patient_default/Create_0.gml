event_inherited();
display_name = "Unknown";
config.display_name = display_name;

// Doesn't need CPR - refuses and berates the player (line: jacob_cpr_reject in dialogue_database)
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "patient_cpr_reject";
can_use_tourniquet = false;
