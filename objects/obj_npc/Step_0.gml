if (!struct_exists(global.game.state.npcs, npc_id)) { instance_destroy(); exit; }
Character_ActorUpdate(id, struct_get(global.game.definitions.npcs, npc_id), struct_get(global.game.state.npcs, npc_id));
