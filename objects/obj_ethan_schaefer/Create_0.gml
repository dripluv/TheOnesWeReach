event_inherited();
display_name = "Ethan Schaefer";
config.display_name = display_name;
sprite_index = EthanWorld;
// Gage, future dialogue sprites go here just name appropriately and uncomment line below
// portrait_sprite = spr_portrait_ethan;

// Doesn't need CPR - refuses and berates the player (line: ethan_cpr_reject in dialogue_database)
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "ethan_cpr_reject";
