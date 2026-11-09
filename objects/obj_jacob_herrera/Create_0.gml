event_inherited();
display_name = "Jacob Herrera";
config.display_name = display_name;
sprite_index = JacobWorld;
// Gage, future dialogue sprites go here just name appropriately and uncomment line below
// portrait_sprite = JacobFace;

// Doesn't need CPR - refuses and berates the player (line: jacob_cpr_reject in dialogue_database)
cpr_reaction = CprReaction.REJECT;
cpr_reject_dialogue = "jacob_cpr_reject";
