event_inherited();
display_name = "Eli Pearson";
config.display_name = display_name;
sprite_index = EliWorldSprite;
// Gage, future dialogue sprites go here just name appropriately and uncomment line below
// portrait_sprite = spr_portrait_lily;

// Doesn't need CPR - refuses and berates the player (line: lily_cpr_reject in dialogue_database)
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "eli_cpr_reject";

