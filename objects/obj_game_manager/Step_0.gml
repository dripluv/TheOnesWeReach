ui_consumed_click = false;
var _clicked = mouse_check_button_pressed(mb_left);
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

if (room != last_room) {
    last_room = room;
    if (room == rm_gameplay) {
        phase = GamePhase.GAMEPLAY;
        spawn_world();
    } else if (room == rm_title) {
        phase = GamePhase.TITLE;
    } else if (room == rm_ending) {
        phase = GamePhase.ENDING;
    }
}

UI_SyncLayers(id);

// The same time path runs in normal gameplay and development tests.
if (room == rm_gameplay) {
    state.elapsed_time += delta_time / 1000000;
    if (!state.ending_requested && state.elapsed_time >= config.game_duration) request_ending("time_expired");
    if (dialogue.active) DialoguePresentation_Update(id, delta_time / 1000000);
}

if (config.debug_mode) {
    if (keyboard_check_pressed(vk_f3)) debug_show = !debug_show;
    if (keyboard_check_pressed(vk_f5)) capture_snapshot();
    if (keyboard_check_pressed(vk_f9)) restore_snapshot();
}

if (self_test_mode) {
    self_test_step();
    exit;
}

if (Dev_CaptureStep(id)) exit;

if (room == rm_title) {
    UI_ProcessInput(id, _mx, _my, _clicked, mouse_check_button(mb_left));
    exit;
}

if (room == rm_ending) {
    UI_ProcessInput(id, _mx, _my, _clicked, mouse_check_button(mb_left));
    exit;
}

if (room != rm_gameplay) exit;

var _dialogue_key_consumed = ui_popup == UiPopup.DIALOGUE
    && (keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter));
if (_dialogue_key_consumed) {
    DialoguePresentation_Advance(id);
}

if (!_dialogue_key_consumed && keyboard_check_pressed(vk_tab) && ui_popup != UiPopup.DIALOGUE && ui_popup != UiPopup.SETTINGS && !state.ending_requested) {
    inventory_expanded = !inventory_expanded;
}
if (!_dialogue_key_consumed && keyboard_check_pressed(vk_escape) && ui_popup != UiPopup.DIALOGUE && !state.ending_requested) {
    ui_popup = ui_popup == UiPopup.SETTINGS ? UiPopup.NONE : UiPopup.SETTINGS;
    inventory_expanded = false;
    ui_drag_slider = "";
}

// Placed UI components own their runtime bounds. Input is resolved before world interaction.
ui_consumed_click = UI_ProcessInput(id, _mx, _my, _clicked && !_dialogue_key_consumed, mouse_check_button(mb_left));
if (_dialogue_key_consumed && _clicked) ui_consumed_click = true;
UI_SyncLayers(id);

// Hover and activation use camera-correct world coordinates.
with (obj_interactable_parent) {
    hovered = false;
    in_range = false;
}
hovered_interactable = noone;
if (ui_popup == UiPopup.NONE && !state.ending_requested) {
    var _cam_x = camera_get_view_x(camera_id);
    var _cam_y = camera_get_view_y(camera_id);
    var _world_x = _cam_x + _mx;
    var _world_y = _cam_y + _my;
    var _best_distance = 1000000000;
    var _best_id_hash = 2147483647;
    var _count = instance_number(obj_interactable_parent);
    for (var j = 0; j < _count; ++j) {
        var _target = instance_find(obj_interactable_parent, j);
        if (!_target.interaction_enabled) continue;
        if (Point_In_Rect(_world_x, _world_y,
                _target.x - _target.hover_width * 0.5,
                _target.y - _target.hover_height * 0.5,
                _target.x + _target.hover_width * 0.5,
                _target.y + _target.hover_height * 0.5)) {
            var _cursor_distance = point_distance(_world_x, _world_y, _target.x, _target.y);
            var _id_hash = variable_get_hash(_target.interactable_id);
            if (_cursor_distance < _best_distance || (_cursor_distance == _best_distance && _id_hash < _best_id_hash)) {
                _best_distance = _cursor_distance;
                _best_id_hash = _id_hash;
                hovered_interactable = _target;
            }
        }
    }
    if (hovered_interactable != noone && instance_exists(hovered_interactable)) {
        var _player = instance_find(obj_player, 0);
        hovered_interactable.hovered = true;
        hovered_interactable.in_range = instance_exists(_player)
            && point_distance(_player.x, _player.y, hovered_interactable.x, hovered_interactable.y) <= hovered_interactable.interaction_range;
        if (_clicked && !ui_consumed_click && hovered_interactable.in_range) hovered_interactable.interact();
    }
}

var _player_instance = instance_find(obj_player, 0);
if (instance_exists(_player_instance)) {
    var _camera_x = clamp(_player_instance.x - config.base_width * 0.5, 0, config.world_width - config.base_width);
    var _camera_y = clamp(_player_instance.y - config.base_height * 0.5, 0, config.world_height - config.base_height);
    camera_set_view_pos(camera_id, _camera_x, _camera_y);
}
