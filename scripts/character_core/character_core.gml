/// Shared character configuration, interaction, and dialogue helpers.

enum FaceDirection {
    DOWN  = 0,
    LEFT  = 1,
    RIGHT = 2,
    UP    = 3
}

function CharacterConfig(_name, _dialogue_method) constructor {
    display_name = argument_count > 0 ? _name : "Character";
    dialogue_method = argument_count > 1 ? _dialogue_method : undefined;
    tile_size = 32;
    interaction_range = 52;
    highlight_near = 96;
    highlight_far = 240;
    highlight_scale = 1.20;
    can_interact = false;
}

function character_cell_blocked(_moving_character, _target_x, _target_y) {
    var _wall_map = layer_tilemap_get_id("WorldWalls");
    // Keep the collision footprint inside the destination tile. The player
    // sprite is taller than the walkable body area, but only the feet/body
    // footprint should decide whether a narrow passage is open.
    var _left = _target_x - 8;
    var _right = _target_x + 8;
    var _top = _target_y - 8;
    var _bottom = _target_y + 6;

    if (_wall_map != -1) {
        // Check the whole foot/body rectangle. The old direction-dependent
        // single-point check sampled the previous row when moving down,
        // which made the player stick to wall edges until backing away.
        if (tilemap_get_at_pixel(_wall_map, _left, _top) != 0
        || tilemap_get_at_pixel(_wall_map, _right, _top) != 0
        || tilemap_get_at_pixel(_wall_map, _left, _bottom) != 0
        || tilemap_get_at_pixel(_wall_map, _right, _bottom) != 0) {
            return true;
        }
    }

    if (collision_rectangle(_left, _top, _right, _bottom, obj_npc, false, true) != noone) return true;
    if (collision_rectangle(_left, _top, _right, _bottom, obj_debris, false, true) != noone) return true;
    if (collision_rectangle(_left, _top, _right, _bottom, obj_trashcan, false, true) != noone) return true;
    if (collision_rectangle(_left, _top, _right, _bottom, obj_grosstrashcan, false, true) != noone) return true;
    return false;
}

function character_find_interactable(_x, _y, _radius, _ignore) {
    var _list = ds_list_create();
    var _count = collision_circle_list(_x, _y, _radius, obj_npc, false, true, _list, false);
    var _best = noone;
    var _best_distance = _radius + 1;

    for (var _i = 0; _i < _count; _i++) {
        var _candidate = _list[| _i];
        if (_candidate != _ignore && _candidate.can_interact) {
            var _distance = point_distance(_x, _y, _candidate.x, _candidate.y);
            if (_distance < _best_distance) {
                _best_distance = _distance;
                _best = _candidate;
            }
        }
    }

    ds_list_destroy(_list);
    return _best;
}

function ui_show_toast(_text, _seconds = 2.0) {
    global.toast_text = string(_text);
    global.toast_time = _seconds;
}

function dialogue_is_active() {
    return variable_global_exists("dialogue_manager")
        && instance_exists(global.dialogue_manager)
        && global.dialogue_manager.dialogue_active;
}

function dialogue_input_consumed() {
    return variable_global_exists("dialogue_manager")
        && instance_exists(global.dialogue_manager)
        && global.dialogue_manager.dialogue_input_consumed;
}

// Shared progress survives NPC recreation when rooms change. Treatment code
// should report Maya/Caleb outcomes through dialogue_set_patient_outcome.
function dialogue_story_reset() {
    global.dialogue_story_state = {
        maya_outcome: "unknown",
        caleb_outcome: "unknown",
        thea_tutorial_complete: false,
        jacob_met: false,
        lily_met: false,
        ethan_met: false,
        lily_outcome_delivered: false,
        ethan_outcome_delivered: false
    };
    return global.dialogue_story_state;
}

function dialogue_story_state() {
    if (!variable_global_exists("dialogue_story_state")) {
        return dialogue_story_reset();
    }

    // Keep the state backward-compatible when the manager survives a room
    // restart or a hot reload from an older version of the dialogue code.
    var _state = global.dialogue_story_state;
    if (!is_struct(_state)) return dialogue_story_reset();
    if (!variable_struct_exists(_state, "maya_outcome")) _state.maya_outcome = "unknown";
    if (!variable_struct_exists(_state, "caleb_outcome")) _state.caleb_outcome = "unknown";
    if (!variable_struct_exists(_state, "thea_tutorial_complete")) _state.thea_tutorial_complete = false;
    if (!variable_struct_exists(_state, "jacob_met")) _state.jacob_met = false;
    if (!variable_struct_exists(_state, "lily_met")) _state.lily_met = false;
    if (!variable_struct_exists(_state, "ethan_met")) _state.ethan_met = false;
    if (!variable_struct_exists(_state, "lily_outcome_delivered")) _state.lily_outcome_delivered = false;
    if (!variable_struct_exists(_state, "ethan_outcome_delivered")) _state.ethan_outcome_delivered = false;
    return _state;
}

function dialogue_get_patient_outcome(_patient) {
    var _state = dialogue_story_state();
    switch (_patient) {
        case "maya": return _state.maya_outcome;
        case "caleb": return _state.caleb_outcome;
    }
    show_debug_message("DIALOGUE ERROR: unknown patient '" + string(_patient) + "'.");
    return "unknown";
}

function dialogue_set_patient_outcome(_patient, _outcome) {
    if (_outcome != "unknown" && _outcome != "lived" && _outcome != "died") {
        show_debug_message("DIALOGUE ERROR: invalid patient outcome '" + string(_outcome) + "'.");
        return false;
    }

    var _state = dialogue_story_state();
    switch (_patient) {
        case "maya":
            if (_state.maya_outcome != _outcome) _state.lily_outcome_delivered = false;
            _state.maya_outcome = _outcome;
            return true;
        case "caleb":
            if (_state.caleb_outcome != _outcome) _state.ethan_outcome_delivered = false;
            _state.caleb_outcome = _outcome;
            return true;
    }
    show_debug_message("DIALOGUE ERROR: unknown patient '" + string(_patient) + "'.");
    return false;
}
