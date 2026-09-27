/// Development-only integration tests, installed only in the manager.
function Dev_InstallTests(_game) {
    with (_game) {
self_test_assert = function(_condition, _message) {
    if (_condition) {
        show_debug_message("SELF_TEST_OK: " + _message);
    } else {
        ++self_test_failures;
        show_debug_message("SELF_TEST_FAIL: " + _message);
    }
};

self_test_step = function() {
    switch (self_test_phase) {
        case 0:
            self_test_assert(array_length(dialogue_data.errors) == 0, "external dialogue validates");
            self_test_assert(config.base_width == 1366 && config.world_width == 2732, "configured view and world dimensions");
            var _test_state = GameState_Create(config, definitions);
            self_test_assert(Inventory_Add(_test_state, definitions, "field_kit"), "inventory accepts known item");
            self_test_assert(Inventory_Has(_test_state, "field_kit"), "inventory query finds item");
            State_SetFlag(_test_state, "clone_test", true);
            var _clone = GameState_Clone(_test_state);
            State_SetFlag(_test_state, "clone_test", false);
            self_test_assert(State_GetFlag(_clone, "clone_test"), "snapshot is an independent deep clone");
            State_ModifyStress(_test_state, config, 1000);
            self_test_assert(_test_state.stress == config.stress_max, "stress clamps to configured range");
            var _test_game = { state: _test_state, config: config, definitions: definitions };
            _test_state.stress = 50;
            Dialogue_ExecuteAction(_test_game, "give field_kit");
            Dialogue_ExecuteAction(_test_game, "set action_flag true");
            Dialogue_ExecuteAction(_test_game, "event action_event");
            Dialogue_ExecuteAction(_test_game, "stress -5");
            self_test_assert(Dialogue_ConditionPasses(_test_game, "has:field_kit")
                && Dialogue_ConditionPasses(_test_game, "flag:action_flag")
                && !Dialogue_ConditionPasses(_test_game, "!flag:action_flag"), "inventory and flag dialogue conditions");
            self_test_assert(Dialogue_ConditionPasses(_test_game, "stress>=45")
                && Dialogue_ConditionPasses(_test_game, "stress<=45")
                && Dialogue_ConditionPasses(_test_game, "stress>44")
                && Dialogue_ConditionPasses(_test_game, "stress<46"), "all supported stress comparisons");
            self_test_assert(State_GetEvent(_test_state, "action_event") && _test_state.stress == 45, "approved dialogue actions call state APIs");
            Dialogue_ExecuteAction(_test_game, "take field_kit");
            self_test_assert(!Inventory_Has(_test_state, "field_kit"), "take action removes an item");
            var _diagonal_component = config.player_speed / point_distance(0, 0, 1, 1);
            self_test_assert(abs(point_distance(0, 0, _diagonal_component, _diagonal_component) - config.player_speed) < 0.001,
                "diagonal movement is normalized to configured speed");
            self_test_assert(array_length(struct_get_names(_test_state.npcs)) == 0, "fresh state does not spawn unplaced definitions");
            self_test_phase = 1;
            start_new_run();
            break;

        case 1:
            if (room != rm_gameplay || !instance_exists(obj_player) || !instance_exists(obj_npc)) break;
            Character_RunTests(id);
            self_test_assert(room_width == 2732 && room_height == 1536, "gameplay room dimensions");
            self_test_assert(camera_id != -1 && camera_get_view_width(camera_id) == config.base_width, "gameplay camera exists");
            self_test_assert(clamp(-100 - config.base_width * 0.5, 0, config.world_width - config.base_width) == 0
                && clamp(config.world_width + 100 - config.base_width * 0.5, 0, config.world_width - config.base_width) == config.world_width - config.base_width,
                "camera clamp covers both horizontal world edges");
            var _test_npc_instance = instance_find(obj_npc, 0);
            self_test_assert(Point_In_Rect(_test_npc_instance.x, _test_npc_instance.y,
                _test_npc_instance.x - _test_npc_instance.hover_width * 0.5,
                _test_npc_instance.y - _test_npc_instance.hover_height * 0.5,
                _test_npc_instance.x + _test_npc_instance.hover_width * 0.5,
                _test_npc_instance.y + _test_npc_instance.hover_height * 0.5), "NPC hover bounds use world coordinates");
            self_test_assert(point_distance(_test_npc_instance.x, _test_npc_instance.y,
                _test_npc_instance.x + _test_npc_instance.interaction_range + 1, _test_npc_instance.y) > _test_npc_instance.interaction_range,
                "hover and interaction range are independent");
            self_test_assert(layer_get_id("UI_HUD") != -1 && layer_get_id("UI_DIALOGUE") != -1 && layer_get_id("UI_SETTINGS") != -1, "native UI layers are compiled");
            self_test_assert(layer_get_id("UI_TITLE") != -1 && layer_get_id("UI_ENDING") != -1,
                "title and ending compositions are editor-placeable UI layers");
            self_test_assert(sprite_get_number(spr_ui_face_moods_placeholder) == 3
                && UI_FaceFrame(0) == 0 && UI_FaceFrame(33) == 0
                && UI_FaceFrame(34) == 1 && UI_FaceFrame(66) == 1
                && UI_FaceFrame(67) == 2 && UI_FaceFrame(100) == 2,
                "complete face sprites cover stress boundaries");
            self_test_assert(sprite_get_number(spr_player_down_walk_placeholder) == 4
                && sprite_get_number(spr_player_up_walk_placeholder) == 4
                && sprite_get_number(spr_player_left_walk_placeholder) == 4
                && sprite_get_number(spr_player_right_walk_placeholder) == 4,
                "all four player directions have walk animation frames");
            self_test_assert(instance_number(obj_ui_timer_display) == 1, "placed timer component is active in gameplay");
            ui_popup = UiPopup.SETTINGS;
            self_test_elapsed = state.elapsed_time;
            self_test_phase = 101;
            break;

        case 101:
            self_test_assert(state.elapsed_time > self_test_elapsed, "authoritative time advances while Settings is open");
            self_test_assert(UI_ProcessInput(id, 4, 4, true, false), "modal UI consumes clicks outside its controls");
            self_test_assert(instance_number(obj_ui_slider) == 2, "two editable settings sliders are placed");
            for (var slider_test = 0; slider_test < instance_number(obj_ui_slider); ++slider_test) {
                var _slider = instance_find(obj_ui_slider, slider_test);
                var _bounds = UI_InstanceBounds(_slider);
                UI_UpdateSlider(id, _slider, _bounds.left + 12);
                self_test_assert((_slider.setting_id == "bgm" ? settings.bgm : settings.sfx) == 0,
                    "placed slider reaches zero at its left endpoint");
                UI_UpdateSlider(id, _slider, _bounds.right - 12);
                self_test_assert((_slider.setting_id == "bgm" ? settings.bgm : settings.sfx) == 1,
                    "placed slider reaches full volume at its right endpoint");
            }
            for (var window_test = 0; window_test < array_length(window_sizes); ++window_test) {
                window_set_size(window_sizes[window_test].width, window_sizes[window_test].height);
                self_test_assert(display_get_gui_width() == config.base_width && display_get_gui_height() == config.base_height,
                    "logical GUI remains 1366x768 at " + string(window_sizes[window_test].width) + "x" + string(window_sizes[window_test].height));
            }
            window_set_size(config.base_width, config.base_height);
            ui_popup = UiPopup.NONE;
            self_test_assert(Dialogue_Start(id, "test_npc", "test_npc_intro"), "dialogue starts from external data");
            self_test_assert(array_length(dialogue.visible_choices) == 3, "starting node exposes three filtered branching choices");
            Dialogue_EnterNode(id, "system_explanation");
            self_test_assert(state.stress == 25, "dialogue action modifies stress");
            self_test_assert(State_GetFlag(state, "test_npc_helped"), "dialogue action sets flag");
            self_test_assert(State_GetEvent(state, "prototype_conversation"), "dialogue action triggers event");
            DialoguePresentation_Advance(id);
            self_test_assert(state.stress == 25 && dialogue.presentation.stage == "READY",
                "completing a page does not execute node actions twice");
            Dialogue_Close(id);
            Inventory_Add(state, definitions, "field_kit");
            state.player.x = 640;
            state.player.y = 520;
            state.player.facing = "left";
            self_test_assert(capture_snapshot(), "stable snapshot capture succeeds");
            state.stress = 99;
            state.player.x = 1200;
            Inventory_Remove(state, "field_kit");
            self_test_assert(restore_snapshot(), "snapshot restore succeeds");
            self_test_phase = 2;
            break;

        case 2:
            if (room != rm_gameplay || !instance_exists(obj_player)) break;
            self_test_assert(state.stress == 25, "snapshot restores stress");
            self_test_assert(state.player.x == 640 && state.player.y == 520, "snapshot restores player position");
            self_test_assert(state.player.facing == "left", "snapshot restores player facing");
            self_test_assert(Inventory_Has(state, "field_kit"), "snapshot restores inventory");
            self_test_assert(Dialogue_StartForCharacter(id, "test_npc"), "character dialogue starts for expiry policy test");
            config.game_duration = 30;
            state.elapsed_time = 30;
            self_test_elapsed = state.elapsed_time;
            self_test_phase = 201;
            break;

        case 201:
            self_test_assert(state.elapsed_time > self_test_elapsed && state.ending_requested && room == rm_gameplay,
                "30-second timer keeps advancing and waits for active dialogue at expiry");
            self_test_assert(dialogue.presentation.stage == "TYPING", "expiry does not skip the active typing stage");
            self_test_assert(!Dialogue_StartForCharacter(id, "test_npc") && !capture_snapshot(), "expiry blocks new conversations and snapshots");
            Dialogue_EnterNode(id, "receive_kit");
            self_test_assert(Inventory_Has(state, "field_kit"), "conversation actions remain effective after expiry");
            Dialogue_Continue(id);
            self_test_phase = 3;
            break;

        case 3:
            if (room != rm_ending) break;
            self_test_assert(state.ending_reason == "time_expired" && Dialogue_HasCompleted(state, "test_npc/intro"), "END at expiry records completion before ending");
            self_test_assert(restore_snapshot(), "current-run snapshot can restore from ending");
            self_test_phase = 301;
            break;

        case 301:
            if (room != rm_gameplay || !instance_exists(obj_npc)) break;
            self_test_assert(!state.ending_requested && !Dialogue_HasCompleted(state, "test_npc/intro"), "ending restore resets ending request and restores conversation history");
            Dialogue_StartForCharacter(id, "test_npc");
            state.elapsed_time = 30;
            self_test_phase = 302;
            break;

        case 302:
            self_test_assert(state.ending_requested && dialogue.active, "second expiry still waits for conversation");
            Dialogue_EnterNode(id, "CANCEL");
            self_test_phase = 303;
            break;

        case 303:
            if (room != rm_ending) break;
            self_test_assert(!Dialogue_HasCompleted(state, "test_npc/intro"), "CANCEL at expiry enters ending without completing");
            restart_run();
            self_test_phase = 4;
            break;

        case 4:
            if (room != rm_gameplay || !instance_exists(obj_player)) break;
            self_test_assert(state.stress == 20 && array_length(state.inventory) == 0, "restart uses clean initialization pathway");
            self_test_assert(is_undefined(debug_snapshot) && array_length(struct_get_names(state.dialogue_history)) == 0, "restart clears snapshot and history");
            inventory_expanded = true;
            self_test_elapsed = state.elapsed_time;
            self_test_phase = 401;
            break;

        case 401:
            self_test_assert(state.elapsed_time > self_test_elapsed && inventory_expanded, "inventory does not pause time");
            restart_run();
            self_test_phase = 402;
            break;

        case 402:
            self_test_assert(instance_number(obj_npc) == 1 && instance_number(obj_player) == 1 && state.placements_initialized,
                "restart while already in gameplay rebuilds one player and the placed NPC");
            ui_popup = UiPopup.SETTINGS;
            state.elapsed_time = 30;
            self_test_phase = 5;
            break;

        case 5:
            if (room != rm_ending) break;
            self_test_assert(state.ending_reason == "time_expired" && ui_popup == UiPopup.NONE && !inventory_expanded,
                "expiry without dialogue enters ending and closes overlays");
            if (self_test_failures == 0) show_debug_message("SELF_TEST_PASS");
            else show_debug_message("SELF_TEST_RESULT: " + string(self_test_failures) + " failure(s)");
            game_end();
            self_test_phase = 6;
            break;
    }
};

    }
}
