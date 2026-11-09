event_inherited();
display_name = "Tina Blackwell";
config.display_name = display_name;
sprite_index = TinaWorld;
// Gage, future dialogue sprites go here just name appropriately and uncomment line below
portrait_sprite = TinaFace;
current_dialogue = "tina_root";

// Doesn't need CPR - refuses and berates the player (line: tina_cpr_reject in dialogue_database)
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "tina_cpr_reject";
