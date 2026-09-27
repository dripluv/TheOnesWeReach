if (instance_number(obj_game_manager) > 1) {
    instance_destroy();
    exit;
}

global.game = id;
config = Config_Create();
definitions = Definitions_Create();
player_sprites = {
    idle: { down: spr_player_down_idle_placeholder, up: spr_player_up_idle_placeholder,
        left: spr_player_left_idle_placeholder, right: spr_player_right_idle_placeholder },
    walk: { down: spr_player_down_walk_placeholder, up: spr_player_up_walk_placeholder,
        left: spr_player_left_walk_placeholder, right: spr_player_right_walk_placeholder }
};
state = GameState_Create(config, definitions);
dialogue_data = Dialogue_LoadAll(definitions);
phase = GamePhase.TITLE;
ui_popup = UiPopup.NONE;
inventory_expanded = false;
inventory_page = 0;
ui_drag_slider = "";
ui_consumed_click = false;
hovered_interactable = noone;
dialogue = {
    active: false,
    character_id: "",
    entry_id: "",
    dialogue_id: "",
    node_id: "",
    node: undefined,
    visible_choices: [],
    presentation: undefined
};
settings = { bgm: 1, sfx: 1, window_index: 0 };
window_sizes = [
    { width: 1366, height: 768 },
    { width: 1600, height: 900 },
    { width: 1920, height: 1080 }
];
debug_snapshot = undefined;
debug_show = false;
debug_message = array_length(dialogue_data.errors) == 0
    ? "Dialogue validation passed."
    : "Dialogue validation found " + string(array_length(dialogue_data.errors)) + " error(s).";
last_room = room;
camera_id = -1;
self_test_mode = false;
self_test_phase = 0;
self_test_failures = 0;
ui_capture_mode = false;
ui_capture_frame = 0;
ui_capture_dir = "";
for (var argument_index = 1; argument_index < parameter_count(); ++argument_index) {
    if (parameter_string(argument_index) == "--self-test") self_test_mode = config.debug_mode;
    if (parameter_string(argument_index) == "--ui-capture") ui_capture_mode = config.debug_mode;
}
if (ui_capture_mode) ui_capture_dir = environment_get_variable("UI_CAPTURE_DIR");

display_set_gui_size(config.base_width, config.base_height);
dialogue_font = font_add("Arial", 24, false, false, 32, 126);
title_font = font_add("Arial", 36, true, false, 32, 126);

reset_transient = function() {
    ui_popup = UiPopup.NONE;
    inventory_expanded = false;
    inventory_page = 0;
    ui_drag_slider = "";
    ui_consumed_click = false;
    hovered_interactable = noone;
    dialogue.active = false;
    dialogue.character_id = "";
    dialogue.entry_id = "";
    dialogue.dialogue_id = "";
    dialogue.node_id = "";
    dialogue.node = undefined;
    dialogue.visible_choices = [];
    dialogue.presentation = undefined;
};

configure_camera = function() {
    view_enabled = true;
    view_visible[0] = true;
    if (camera_id == -1) {
        camera_id = camera_create_view(0, 0, config.base_width, config.base_height, 0, noone, -1, -1, -1, -1);
    }
    view_camera[0] = camera_id;
    camera_set_view_size(camera_id, config.base_width, config.base_height);
    camera_set_view_pos(camera_id,
        clamp(state.player.x - config.base_width * 0.5, 0, config.world_width - config.base_width),
        clamp(state.player.y - config.base_height * 0.5, 0, config.world_height - config.base_height));
};

spawn_world = function() {
    with (obj_player) instance_destroy();
    with (obj_npc) instance_destroy();
    Character_SeedPlacements(id);
    configure_camera();
    instance_create_layer(state.player.x, state.player.y, "Instances", obj_player);
    var _npc_ids = struct_get_names(state.npcs);
    for (var i = 0; i < array_length(_npc_ids); ++i) {
        var _npc_id = _npc_ids[i];
        var _runtime = struct_get(state.npcs, _npc_id);
        instance_create_layer(_runtime.x, _runtime.y, "Instances", obj_npc, { npc_id: _npc_id });
    }
};

start_new_run = function() {
    state = GameState_Create(config, definitions);
    debug_snapshot = undefined;
    debug_message = "New run initialized; prior snapshot cleared.";
    reset_transient();
    phase = GamePhase.GAMEPLAY;
    last_room = -1; // Also rebuild placements when restarting from gameplay itself.
    room_goto(rm_gameplay);
};

restart_run = function() {
    start_new_run();
};

request_ending = function(_reason) {
    if (state.ending_requested) return;
    state.ending_requested = true;
    state.ending_reason = _reason;
    inventory_expanded = false;
    if (!dialogue.active) enter_ending();
};

enter_ending = function() {
    reset_transient();
    phase = GamePhase.ENDING;
    room_goto(rm_ending);
};

return_to_title = function() {
    reset_transient();
    phase = GamePhase.TITLE;
    room_goto(rm_title);
};

capture_snapshot = function() {
    if (!config.debug_mode) return false;
    if (room != rm_gameplay || ui_popup != UiPopup.NONE || state.ending_requested) {
        debug_message = "Capture rejected: use F5 during stable gameplay with no popup.";
        return false;
    }
    debug_snapshot = GameState_Clone(state);
    debug_message = "Snapshot captured at " + string_format(state.elapsed_time, 0, 2) + " seconds.";
    return true;
};

restore_snapshot = function() {
    if (!config.debug_mode) return false;
    if (is_undefined(debug_snapshot)) {
        debug_message = "Restore rejected: no snapshot has been captured.";
        return false;
    }
    state = GameState_Clone(debug_snapshot);
    reset_transient();
    debug_message = "Snapshot restored; transient overlays were closed.";
    phase = GamePhase.GAMEPLAY;
    if (room == rm_gameplay) spawn_world(); else room_goto(rm_gameplay);
    return true;
};

Dev_InstallTests(id);
