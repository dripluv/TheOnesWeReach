event_inherited();
if (!variable_instance_exists(id, "npc_id") || !struct_exists(global.game.state.npcs, npc_id)) {
    show_debug_message("NPC ERROR: use obj_npc_placement in the Room Editor.");
    instance_destroy(); exit;
}
var _definition = struct_get(global.game.definitions.npcs, npc_id);
interactable_id = npc_id;
display_name = _definition.display_name;
interaction_range = _definition.interaction_range;
Character_ActorUpdate(id, _definition, struct_get(global.game.state.npcs, npc_id));
interact = function() {
    if (!interaction_enabled || global.game.state.ending_requested) return false;
    return Dialogue_StartForCharacter(global.game, npc_id);
};
