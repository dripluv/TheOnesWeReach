/// --ui-capture is an offline visual verification route, never a gameplay controller.
function Dev_CaptureStep(_game) {
    if (!_game.ui_capture_mode) return false;
    if (room == rm_title) {
        ++_game.ui_capture_frame;
        if (_game.ui_capture_frame >= 5) { _game.ui_capture_frame = 0; _game.start_new_run(); }
        return true;
    }
    if (room == rm_ending) {
        if (_game.ui_capture_frame == 41) {
            show_debug_message("UI_CAPTURE_PASS: title, gameplay, settings, dialogue, inventory, and ending rendered.");
            game_end();
        }
        return false;
    }
    if (room != rm_gameplay) return false;
    ++_game.ui_capture_frame;
    if (_game.ui_capture_frame == 10) _game.ui_popup = UiPopup.SETTINGS;
    if (_game.ui_capture_frame == 20) {
        _game.ui_popup = UiPopup.NONE;
        Dialogue_Start(_game, "test_npc", "test_npc_intro");
    }
    if (_game.ui_capture_frame == 27) {
        DialoguePresentation_Advance(_game);
        DialoguePresentation_Advance(_game);
    }
    if (_game.ui_capture_frame == 30) {
        Dialogue_Close(_game);
        Inventory_Add(_game.state, _game.definitions, "field_kit");
        _game.inventory_expanded = true;
    }
    if (_game.ui_capture_frame >= 40) _game.request_ending("capture_preview");
    UI_SyncLayers(_game);
    return false;
}

function Dev_CaptureDraw(_game) {
    if (!_game.ui_capture_mode || _game.ui_capture_dir == "") return;
    if (room == rm_title && _game.ui_capture_frame == 1) screen_save(_game.ui_capture_dir + "/title-new.png");
    if (_game.ui_capture_frame == 5) screen_save(_game.ui_capture_dir + "/hud-new.png");
    if (_game.ui_capture_frame == 15) screen_save(_game.ui_capture_dir + "/settings-new.png");
    if (_game.ui_capture_frame == 25) screen_save(_game.ui_capture_dir + "/dialogue-new.png");
    if (_game.ui_capture_frame == 28) screen_save(_game.ui_capture_dir + "/choices-new.png");
    if (_game.ui_capture_frame == 35) screen_save(_game.ui_capture_dir + "/inventory-new.png");
    if (room == rm_ending && _game.ui_capture_frame == 40) {
        screen_save(_game.ui_capture_dir + "/ending-new.png");
        _game.ui_capture_frame = 41;
    }
}
