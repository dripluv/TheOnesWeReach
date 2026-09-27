/// Development-only integration tests; invoked by --self-test, never normal play.
function Character_TestRevealChoices(_game) {
    while (_game.dialogue.active && _game.dialogue.presentation.stage != "CHOICES") {
        DialoguePresentation_Advance(_game);
    }
}

function Character_RunTests(_game) {
    var _saved = GameState_Clone(_game.state);
    var _saved_snapshot = _game.debug_snapshot;
    var _definition = _game.definitions.npcs.test_npc;
    var _assert = _game.self_test_assert;
    _assert(array_length(struct_get_names(_game.state.npcs)) == 1 && instance_number(obj_npc) == 1, "only the placed test character spawns");
    var _marker = instance_find(obj_npc_placement, 0);
    var _npc = instance_find(obj_npc, 0);
    _assert(_npc.x == _marker.x && _npc.y == _marker.y && !_marker.visible, "actor position comes from invisible editor marker");
    _assert(_npc.sprite_index == _definition.sprites.idle.down, "actor uses configured directional sprite");
    _assert(_definition.portrait_sprite == spr_ui_portrait_placeholder, "portrait has an independent sprite binding");

    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "intro", "first eligible conversation is introduction");
    _assert(Dialogue_StartForCharacter(_game, "test_npc"), "character conversation opens");
    _assert(_game.dialogue.presentation.stage == "TYPING" && _game.dialogue.presentation.reveal == 0,
        "dialogue starts in typing stage before choices are shown");
    DialoguePresentation_Update(_game, 0.1);
    _assert(_game.dialogue.presentation.reveal >= 3, "delta time reveals characters at configured speed");
    DialoguePresentation_Advance(_game);
    _assert(_game.dialogue.presentation.stage == "READY" && DialoguePresentation_Text(_game) == _game.dialogue.node.text,
        "first advance completes only the current page");
    DialoguePresentation_Advance(_game);
    _assert(_game.dialogue.presentation.stage == "CHOICES", "next advance switches text to choices");
    DialoguePresentation_Init(_game, string_repeat("A long prototype sentence with wrapping. ", 40));
    _assert(array_length(_game.dialogue.presentation.pages) > 1
        && array_length(_game.dialogue.presentation.positions) == array_length(_game.dialogue.presentation.pages),
        "long dialogue is laid out and paginated before reveal");
    DialoguePresentation_Advance(_game);
    DialoguePresentation_Advance(_game);
    _assert(_game.dialogue.presentation.page_index == 1 && _game.dialogue.presentation.stage == "TYPING",
        "ready page advances to a fresh typing page");
    DialoguePresentation_Init(_game, _game.dialogue.node.text);
    Character_TestRevealChoices(_game);
    _assert(!_game.capture_snapshot(), "snapshot capture rejects active dialogue");
    UI_SyncLayers(_game);
    var _cancel_button = noone;
    for (var b = 0; b < instance_number(obj_ui_button); ++b) {
        var _button = instance_find(obj_ui_button, b);
        if (_button.action_id == "dialogue_choice" && _button.item_index == 2) _cancel_button = _button;
    }
    _assert(instance_exists(_cancel_button), "placed UI has a button for the cancel choice");
    if (instance_exists(_cancel_button)) {
        _assert(UI_ProcessInput(_game, _cancel_button.x, _cancel_button.y, true, false), "UI consumes the entire click that closes dialogue");
    } else Dialogue_Choose(_game, 2);
    _assert(!_game.dialogue.active && !Dialogue_HasCompleted(_game.state, "test_npc/intro"), "CANCEL closes without completing");
    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "intro", "cancelled introduction can be retried");
    Dialogue_StartForCharacter(_game, "test_npc");
    Character_TestRevealChoices(_game);
    Dialogue_Choose(_game, 0);
    _assert(State_GetEvent(_game.state, "prototype_conversation"), "node actions record durable world event");
    Dialogue_Continue(_game);
    Character_TestRevealChoices(_game);
    Dialogue_Choose(_game, 0);
    _assert(Inventory_Has(_game.state, "field_kit"), "accept branch grants item");
    _assert(!Dialogue_HasCompleted(_game.state, "test_npc/intro"), "opening terminal node is not completion until continued");
    Dialogue_Continue(_game);
    _assert(Dialogue_HasCompleted(_game.state, "test_npc/intro"), "END completes active character entry");
    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "event_reaction", "eligible event reaction precedes ordinary followup");
    _assert(Dialogue_ConditionPasses(_game, "done:intro", "test_npc") && Dialogue_ConditionPasses(_game, "done:test_npc/intro"), "local and qualified completion references agree");
    _assert(!Dialogue_ConditionPasses(_game, "!done:intro", "test_npc") && Dialogue_ConditionPasses(_game, "!event:unseen"), "negated completion and event conditions");
    Dialogue_StartForCharacter(_game, "test_npc"); Dialogue_Continue(_game);
    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "followup", "completed event entry is skipped");
    Dialogue_StartForCharacter(_game, "test_npc"); Character_TestRevealChoices(_game); Dialogue_Choose(_game, 1);
    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "idle", "one-time conversations eventually reach fallback");
    Dialogue_StartForCharacter(_game, "test_npc"); Dialogue_Continue(_game);
    _assert(Dialogue_SelectForCharacter(_game, "test_npc").id == "idle", "fallback remains repeatable after completion");

    var _entries = _definition.dialogues;
    _definition.dialogues = [{ id: "blocked", start_node: "idle", once: false, conditions: ["flag:never"] }];
    _assert(!Dialogue_StartForCharacter(_game, "test_npc") && !_game.dialogue.active, "no eligible entry leaves overlays closed");
    _definition.dialogues = _entries;
    var _node = _game.dialogue_data.libraries.test_npc.nodes.idle;
    var _choices = _node.choices;
    _node.choices = [{ text: "Hidden", destination: "END", condition: "flag:never" }];
    Dialogue_StartForCharacter(_game, "test_npc");
    struct_remove(_game.state.dialogue_history, "test_npc/idle");
    DialoguePresentation_Advance(_game);
    DialoguePresentation_Advance(_game);
    var _close_button = noone;
    for (var close_index = 0; close_index < instance_number(obj_ui_button); ++close_index) {
        var _candidate = instance_find(obj_ui_button, close_index);
        if (_candidate.action_id == "dialogue_continue") _close_button = _candidate;
    }
    _assert(instance_exists(_close_button) && UI_ButtonShown(_game, _close_button)
        && UI_ButtonLabel(_game, _close_button) == "Close", "all-hidden choices expose a Close button");
    if (instance_exists(_close_button)) _assert(UI_ProcessInput(_game, _close_button.x, _close_button.y, true, false),
        "all-hidden Close click is consumed before world input");
    _assert(!_game.dialogue.active && !Dialogue_HasCompleted(_game.state, "test_npc/idle"), "all-hidden choices close without completing");
    _node.choices = _choices;

    // Sprite updates use authoritative records, including all directions and walk frames.
    var _record = _game.state.npcs.test_npc;
    var _dirs = ["down", "up", "left", "right"];
    for (var d = 0; d < 4; ++d) {
        _record.facing = _dirs[d]; _record.x += 4;
        Character_ActorUpdate(_npc, _definition, _record);
        _assert(_npc.sprite_index == struct_get(_definition.sprites.walk, _dirs[d]) && sprite_get_number(_npc.sprite_index) == 4, "directional walk animation: " + _dirs[d]);
        Character_ActorUpdate(_npc, _definition, _record);
        _assert(_npc.sprite_index == struct_get(_definition.sprites.idle, _dirs[d]), "directional idle: " + _dirs[d]);
    }
    _record.enabled = false;
    Character_ActorUpdate(_npc, _definition, _record);
    _assert(!_npc.interaction_enabled, "runtime enabled state updates interaction");
    _game.state.player.x = 1800;
    _game.state.flags.snapshot_marker = true;
    _game.state.elapsed_time = 17;
    _assert(_game.capture_snapshot(), "character history captured at stable boundary");
    _record.x += 300; _record.facing = "down"; _record.enabled = true;
    _game.state.dialogue_history = {}; _game.state.flags = {}; _game.state.inventory = [];
    _game.state.elapsed_time = 29;
    _game.restore_snapshot();
    _assert(Dialogue_HasCompleted(_game.state, "test_npc/intro") && _game.state.flags.snapshot_marker, "restore includes independent history and flags");
    _assert(_game.state.elapsed_time == 17 && Inventory_Has(_game.state, "field_kit"), "restore includes elapsed time and inventory");
    _npc = instance_find(obj_npc, 0);
    _assert(instance_number(obj_npc) == 1 && _npc.x == _game.debug_snapshot.npcs.test_npc.x && !_npc.interaction_enabled && _game.state.npcs.test_npc.facing == "right", "restore rebuilds exactly one actor with captured position facing enabled state");
    _assert(camera_get_view_x(_game.camera_id) > 0 && _game.ui_popup == UiPopup.NONE, "restore immediately recomputes camera and closes overlays");
    _game.state.npcs.test_npc.x += 1;
    _assert(_game.state.npcs.test_npc.x != _game.debug_snapshot.npcs.test_npc.x, "nested NPC snapshot is not shared");

    // Move the marker, seed a fresh run and verify no definition coordinate overrides it.
    var _old_x = _marker.x; _marker.x += 96;
    _game.state = GameState_Create(_game.config, _game.definitions);
    _game.spawn_world();
    _assert(instance_find(obj_npc, 0).x == _marker.x, "fresh placement reads changed Room Editor coordinate");
    _assert(array_length(struct_get_names(_game.state.dialogue_history)) == 0, "fresh run clears dialogue history");
    _marker.x = _old_x;
    var _duplicate = instance_create_layer(1200, 700, "Instances", obj_npc_placement, {character_id:"test_npc"});
    _game.state = GameState_Create(_game.config, _game.definitions);
    _assert(!Character_SeedPlacements(_game) && array_length(struct_get_names(_game.state.npcs)) == 0, "duplicate placements reject ambiguous population");
    _duplicate.character_id = "missing_character";
    _game.state = GameState_Create(_game.config, _game.definitions);
    _assert(!Character_SeedPlacements(_game), "unknown placement ID is rejected");
    // A second character needs only data and a placement, not new actor code.
    var _second = variable_clone(_definition, 100); _second.id = "second_test";
    struct_set(_game.definitions.npcs, "second_test", _second);
    var _two_libraries = Dialogue_LoadAll(_game.definitions);
    _assert(struct_exists(_two_libraries.libraries, "test_npc") && struct_exists(_two_libraries.libraries, "second_test")
        && _two_libraries.libraries.test_npc.valid && _two_libraries.libraries.second_test.valid,
        "shared dialogue basename does not overwrite character-keyed libraries");
    var _original_libraries = _game.dialogue_data;
    _game.dialogue_data = _two_libraries;
    Dialogue_StartForCharacter(_game, "second_test");
    Dialogue_EnterNode(_game, "END");
    _assert(Dialogue_HasCompleted(_game.state, "second_test/intro") && !Dialogue_HasCompleted(_game.state, "test_npc/intro"),
        "identical entry IDs keep separate per-character completion histories");
    _game.dialogue_data = _original_libraries;
    _duplicate.character_id = "second_test";
    _game.state = GameState_Create(_game.config, _game.definitions);
    _game.spawn_world();
    _assert(instance_number(obj_npc) == 2, "second configured character reuses actor implementation");
    instance_destroy(_duplicate); struct_remove(_game.definitions.npcs, "second_test");

    _assert(!Dialogue_ConditionSyntaxValid("done:missing", _game.definitions, "test_npc"), "unknown dialogue history reference rejected");
    _assert(!Dialogue_ConditionSyntaxValid("flag:bad id", _game.definitions), "malformed flag condition rejected");
    _assert(!Dialogue_ActionSyntaxValid("stress 5oops", _game.definitions), "malformed numeric action rejected");
    _assert(!Dialogue_ActionSyntaxValid("execute arbitrary_code", _game.definitions), "unknown executable command rejected");
    var _broken_defs = variable_clone(_game.definitions, 100);
    _broken_defs.npcs.test_npc.dialogues[0].start_node = "missing_start_node";
    var _broken_library = Dialogue_LoadAll(_broken_defs);
    _assert(!_broken_library.libraries.test_npc.valid, "unknown configured start node rejects library");
    _broken_defs.npcs.test_npc.dialogues[0].start_node = "test_npc_intro";
    _broken_defs.npcs.test_npc.dialogues[0].conditions = ["done:other/missing"];
    _broken_library = Dialogue_LoadAll(_broken_defs);
    _assert(!_broken_library.libraries.test_npc.valid, "unknown cross-character completion ID rejects library");
    var _bad_choice = Dialogue_ParseText(":: intro\ntest_npc:\nText\n* Missing arrow", "bad_choice.dialogue", _game.definitions, "test_npc");
    _assert(!_bad_choice.valid, "choice without destination arrow rejected");
    _bad_choice = Dialogue_ParseText(":: intro\ntest_npc:\nText\n* One -> END\n* Two -> END\n* Three -> END\n* Four -> END",
        "too_many_choices.dialogue", _game.definitions, "test_npc");
    _assert(!_bad_choice.valid, "more than three raw choices are rejected at load time");
    var _bad = Dialogue_ParseFile("characters/missing.dialogue", _game.definitions);
    _assert(!_bad.valid, "missing dialogue file rejected safely");
    _bad = Dialogue_ParseText(":: duplicate\nmissing_speaker:\nText\n* [flag:bad id] Choice -> missing\n@unknown action\n:: duplicate\ntest_npc:\nDuplicate\n", "malformed.dialogue", _game.definitions, "test_npc");
    _assert(!_bad.valid && array_length(_bad.errors) >= 4, "malformed dialogue reports duplicate node speaker destination condition and command errors");
    var _defs = {items: _game.definitions.items, npcs: {}, speakers: {}, content_errors: []};
    _assert(is_undefined(Character_ParseJSON(_defs, "{ broken JSON", "invalid.json")) && array_length(_defs.content_errors) == 1, "malformed character JSON rejected safely");
    var _source = Character_ReadJSON(_defs, "characters/test_npc/character.json");
    _assert(Character_Register(_defs, _source, "test"), "character template registers");
    _assert(!Character_Register(_defs, _source, "duplicate"), "duplicate character configuration rejected");
    _source.id = "other"; array_push(_source.dialogues, variable_clone(_source.dialogues[0]));
    _assert(!Character_Register(_defs, _source, "duplicate entry"), "duplicate conversation ID rejected");
    _assert(!Character_Register(_defs, {id: "missing_fields"}, "missing fields"), "missing character configuration fields rejected");
    _assert(Character_Sprite("missing_sprite", spr_npc_down_idle_placeholder, "test") == spr_npc_down_idle_placeholder, "missing art has explicit placeholder fallback");

    _game.state = _saved; _game.debug_snapshot = _saved_snapshot;
    _game.reset_transient(); _game.spawn_world();
    _game.config.debug_mode = false;
    _assert(!_game.capture_snapshot() && !_game.restore_snapshot(), "developer snapshot APIs are disabled outside debug mode");
    _game.config.debug_mode = true;
    _game.debug_message = "Character workflow tests complete.";
}
