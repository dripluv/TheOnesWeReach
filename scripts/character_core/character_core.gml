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
    portrait_sprite = -1; // dialogue portrait; -1 = use the character's world sprite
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
        lily_met: false,
        ethan_met: false,
        lily_return_to_root_after_treatment: false,
        ethan_return_to_root_after_treatment: false,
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
    if (!variable_struct_exists(_state, "lily_met")) _state.lily_met = false;
    if (!variable_struct_exists(_state, "ethan_met")) _state.ethan_met = false;
    if (!variable_struct_exists(_state, "lily_return_to_root_after_treatment")) _state.lily_return_to_root_after_treatment = false;
    if (!variable_struct_exists(_state, "ethan_return_to_root_after_treatment")) _state.ethan_return_to_root_after_treatment = false;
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
    var _previous = dialogue_get_patient_outcome(_patient);
    if (_previous != _outcome) {
        stress_timer_reset();
        if (_outcome == "lived") stress_add(STRESS_PATIENT_LIVED, _patient + " lived");
        if (_outcome == "died")  stress_add(STRESS_PATIENT_DIED, _patient + " died");
    }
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


#region Stress system
// Stress lives on the player:  obj_player.stress  (0 .. STRESS_MAX)
// You can read/write obj_player.stress directly, but prefer these helpers
// from dialogue, minigames, triggers etc. - they clamp, persist across rooms,
// show the HUD pop-up, and log every change to the Output window.
//
//   stress_add(5, "wasted time");      // + raises, - lowers
//   stress_increase(5, "reason");      // always raises
//   stress_reduce(10, "saved Maya");   // always lowers
//   stress_set(50);  stress_get();  stress_get_percent();  stress_get_level();

#macro STRESS_MAX              100
#macro STRESS_START            40
#macro STRESS_REPEAT_QUESTION  2    // asking the same dialogue question again (wasting time)
#macro STRESS_PATIENT_LIVED   -15   // applied by dialogue_set_patient_outcome
#macro STRESS_PATIENT_DIED     20

function stress_get() {
    if (instance_exists(obj_player)) return obj_player.stress;
    return variable_global_exists("player_stress") ? global.player_stress : STRESS_START;
}

function stress_set(_value, _reason = "") {
    var _old = stress_get();
    var _new = clamp(_value, 0, STRESS_MAX);
    global.player_stress = _new;
    if (instance_exists(obj_player)) obj_player.stress = _new;

    var _delta = _new - _old;
    if (_delta != 0) {
        global.stress_last_change = _delta;
        global.stress_flash_time = 1.5;
        show_debug_message("STRESS " + (_delta > 0 ? "+" : "") + string(_delta)
            + " -> " + string(_new) + (_reason != "" ? " (" + _reason + ")" : ""));
    }
    return _new;
}

function stress_add(_amount, _reason = "") {
    if (_amount == 0) return stress_get();
    return stress_set(stress_get() + _amount, _reason);
}

function stress_increase(_amount, _reason = "") { return stress_add(abs(_amount), _reason); }
function stress_reduce(_amount, _reason = "")   { return stress_add(-abs(_amount), _reason); }
function stress_get_percent() { return stress_get() / STRESS_MAX; }

// "calm" (< 34%), "tense" (< 67%), "overwhelmed" (67%+). Handy for branching later.
function stress_get_level() {
    var _p = stress_get_percent();
    if (_p < 0.34) return "calm";
    if (_p < 0.67) return "tense";
    return "overwhelmed";
}

function stress_reset() {
    global.dialogue_asked = {};
    return stress_set(STRESS_START, "reset");
}
#endregion


#region Idle stress timer
// Top-right timer. While the player isn't acting, the idle meter fills over
// STRESS_IDLE_GRACE seconds; after that stress rises by STRESS_IDLE_AMOUNT
// every STRESS_IDLE_INTERVAL seconds until they do something.
// Dialogue choices, starting a conversation and patient outcomes reset it
// automatically. Call stress_timer_reset() from minigames/puzzles when the
// player does something meaningful. Use stress_timer_pause(true) during
// cutscenes or menus (and false to resume).

#macro STRESS_IDLE_GRACE          15     // seconds of no action before stress starts rising
#macro STRESS_IDLE_INTERVAL       3      // seconds between each stress tick after that
#macro STRESS_IDLE_AMOUNT         1      // stress added per tick
#macro STRESS_IDLE_RESET_ON_MOVE  false  // true = walking counts as an action

function stress_timer_init() {
    if (!variable_global_exists("game_time"))           global.game_time = 0;
    if (!variable_global_exists("stress_idle_time"))    global.stress_idle_time = 0;
    if (!variable_global_exists("stress_idle_tick"))    global.stress_idle_tick = 0;
    if (!variable_global_exists("stress_timer_paused")) global.stress_timer_paused = false;
}

function stress_timer_reset() {
    stress_timer_init();
    global.stress_idle_time = 0;
    global.stress_idle_tick = 0;
}

function stress_timer_pause(_paused) {
    stress_timer_init();
    global.stress_timer_paused = _paused;
}

// Call once per step with the elapsed seconds. _hold = true freezes the idle
// meter for this step (e.g. while dialogue text is still typing).
function stress_timer_update(_seconds, _hold = false) {
    stress_timer_init();
    if (global.stress_timer_paused) return;
    global.game_time += _seconds;
    if (_hold) return;

    global.stress_idle_time += _seconds;
    if (global.stress_idle_time >= STRESS_IDLE_GRACE) {
        global.stress_idle_tick += _seconds;
        while (global.stress_idle_tick >= STRESS_IDLE_INTERVAL) {
            global.stress_idle_tick -= STRESS_IDLE_INTERVAL;
            stress_add(STRESS_IDLE_AMOUNT, "idle too long");
        }
    }
}

// 0..1 how full the idle meter is (1 = stress is rising).
function stress_timer_get_idle_percent() {
    stress_timer_init();
    return clamp(global.stress_idle_time / max(0.01, STRESS_IDLE_GRACE), 0, 1);
}
#endregion
