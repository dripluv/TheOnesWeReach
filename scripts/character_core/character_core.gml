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
    // To-do: the rescue is over either way; next, tell the family.
    if (_outcome != "unknown") {
        switch (_patient) {
            case "maya":
                todo_complete("find_tourniquet", false);
                todo_complete("save_maya");
                todo_add("tell_lily", "Tell Lily what happened to Maya");
                break;
            case "caleb":
                todo_complete("find_tourniquet", false);
                todo_complete("save_caleb");
                todo_add("tell_ethan", "Tell Ethan what happened to Caleb");
                break;
        }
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


#region Mouse hover + click interaction
// Anything the player can click on (NPCs, floor pickups) needs:
//   - get_hover_bounds()  method returning [left, top, right, bottom] in room space
//   - interact()          method that runs when it's clicked while in range
//   - interaction_range   how close the player must be for a click to work
// obj_player calls interact_hover_update() every step; Draw events ask
// interact_is_hovered(id) to decide whether to draw the highlight outline.
// To make a new object clickable, add it to INTERACTABLE_TYPES below.

#macro INTERACTABLE_TYPES    [obj_character, obj_item_pickup]
#macro HIGHLIGHT_OUTLINE_PX  2   // outline thickness in pixels

function interact_hover_update() {
    global.hover_target = noone;
    if (dialogue_is_active() || tourniquet_minigame_is_active() || breakdown_is_active()) return noone;
    if (todo_mouse_over_ui()) return noone; // mouse is on the to-do tab/clipboard

    var _mx = mouse_x;
    var _my = mouse_y;
    var _best = noone;
    var _best_depth = infinity;
    var _types = INTERACTABLE_TYPES;

    for (var _t = 0; _t < array_length(_types); ++_t) {
        with (_types[_t]) {
            if (variable_instance_exists(id, "can_interact") && !can_interact) continue;
            if (!variable_instance_exists(id, "get_hover_bounds")) continue;
            var _b = get_hover_bounds();
            if (_mx >= _b[0] && _mx <= _b[2] && _my >= _b[1] && _my <= _b[3]) {
                // Lowest depth is drawn on top, so it wins overlapping hovers.
                if (depth < _best_depth) {
                    _best_depth = depth;
                    _best = id;
                }
            }
        }
    }

    global.hover_target = _best;
    return _best;
}

function interact_is_hovered(_inst) {
    return variable_global_exists("hover_target")
        && global.hover_target != noone
        && global.hover_target == _inst;
}

function interact_in_range(_target, _player) {
    if (!instance_exists(_target) || !instance_exists(_player)) return false;
    return point_distance(_target.x, _target.y, _player.x, _player.y) <= _target.interaction_range;
}

// Draws a yellow outline around a sprite (drawn underneath the real sprite).
function draw_sprite_highlight(_sprite, _subimg, _x, _y, _xscale, _yscale) {
    var _o = HIGHLIGHT_OUTLINE_PX;
    shader_set(shd_silhouette);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y,      _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y,      _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x,      _y - _o, _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x,      _y + _o, _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y - _o, _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y - _o, _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y + _o, _xscale, _yscale, 0, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y + _o, _xscale, _yscale, 0, c_white, 1);
    shader_reset();
}
#endregion


#region Stress effects (fuzzy dialogue, slow movement)
// Every effect ramps from 0 at its START percent to full strength at 100% stress.
// Tweak these numbers to tune how stress feels.

#macro STRESS_FUZZ_START        0.50  // NPC dialogue starts getting fuzzy at 50% stress
#macro STRESS_FUZZ_MAX_SCRAMBLE 0.30  // at max stress, up to 30% of letters are scrambled
#macro STRESS_FUZZ_MAX_GHOST    0.55  // opacity of the blurry "double vision" copy at max
#macro STRESS_FUZZ_REFRESH      0.12  // seconds between scramble flickers

#macro STRESS_SLOW_START        0.40  // player starts slowing at 40% stress
#macro STRESS_SLOW_MIN_MULT     0.45  // at max stress the player moves at 45% speed

// 0..1 ramp for an effect that begins at _start (fraction of max stress).
function stress_effect_amount(_start) {
    return clamp((stress_get_percent() - _start) / max(0.01, 1 - _start), 0, 1);
}

function stress_fuzz_amount() { return stress_effect_amount(STRESS_FUZZ_START); }

// Movement multiplier: 1 = normal speed, STRESS_SLOW_MIN_MULT at max stress.
function stress_move_multiplier() {
    return lerp(1, STRESS_SLOW_MIN_MULT, stress_effect_amount(STRESS_SLOW_START));
}

// Returns _text with some letters swapped for noise, more as stress rises.
// Spaces/newlines/punctuation are kept so word wrapping doesn't jump around.
function stress_fuzz_text(_text) {
    var _amount = stress_fuzz_amount();
    if (_amount <= 0) return _text;

    var _chance = _amount * STRESS_FUZZ_MAX_SCRAMBLE;
    var _noise = "abcdefghijklmnopqrstuvwxyz#%&?~";
    var _noise_len = string_length(_noise);
    var _tick = floor(current_time / (STRESS_FUZZ_REFRESH * 1000));
    var _out = "";
    var _len = string_length(_text);

    for (var _i = 1; _i <= _len; ++_i) {
        var _ch = string_char_at(_text, _i);
        var _is_letter = string_lettersdigits(_ch) != "";
        // Cheap deterministic hash so letters flicker per tick, not every frame.
        var _h = ((_i * 7919 + _tick * 104729) mod 10007) / 10007;
        if (_is_letter && _h < _chance) {
            var _pick = 1 + ((_i * 31 + _tick * 17) mod _noise_len);
            _out += string_char_at(_noise, _pick);
        } else {
            _out += _ch;
        }
    }
    return _out;
}

// Draws NPC dialogue text with stress fuzz (scrambled letters + blurry ghost copy).
function draw_text_stress_fuzzy(_x, _y, _text, _sep, _w) {
    var _amount = stress_fuzz_amount();
    if (_amount <= 0) {
        draw_text_ext(_x, _y, _text, _sep, _w);
        return;
    }
    var _fuzzed = stress_fuzz_text(_text);
    var _wobble = current_time / 180;
    var _off = 1 + _amount * 3;
    var _old_alpha = draw_get_alpha();
    var _old_col = draw_get_color();

    // Blurry ghost copies that drift around the real text.
    draw_set_alpha(_old_alpha * STRESS_FUZZ_MAX_GHOST * _amount);
    draw_set_color(merge_colour(_old_col, make_color_rgb(255, 120, 120), _amount * 0.5));
    draw_text_ext(_x + sin(_wobble) * _off, _y + cos(_wobble * 1.3) * _off * 0.5, _fuzzed, _sep, _w);
    draw_text_ext(_x - sin(_wobble * 0.8) * _off, _y - cos(_wobble) * _off * 0.5, _fuzzed, _sep, _w);

    draw_set_alpha(_old_alpha);
    draw_set_color(_old_col);
    draw_text_ext(_x, _y, _fuzzed, _sep, _w);
}
#endregion


#region Breakdown (stress maxed out)
// When stress hits STRESS_MAX the player freezes, any conversation is cut off,
// and the breakdown cutscene plays. When it finishes, stress resets to
// STRESS_BREAKDOWN_RESET. If the tourniquet minigame is running, the
// breakdown waits until it ends.
//
// FOR ARTISTS - three ways to plug in the real cutscene:
//   1. Player animation: make a sprite named  spr_player_breakdown.
//      obj_player plays it automatically while the breakdown is active.
//   2. Full-screen art / overlay: replace the body of breakdown_draw_gui().
//   3. Longer/shorter scene: change BREAKDOWN_DURATION, or call
//      breakdown_finish() yourself when your sequence/animation is done
//      (and set BREAKDOWN_DURATION very high so the timer doesn't end it first).

#macro STRESS_BREAKDOWN_RESET  50    // stress after a breakdown (middle of the bar)
#macro BREAKDOWN_DURATION      4.0   // seconds the placeholder cutscene lasts

function breakdown_init() {
    if (!variable_global_exists("breakdown_active")) global.breakdown_active = false;
    if (!variable_global_exists("breakdown_time")) global.breakdown_time = 0;
}

function breakdown_is_active() {
    breakdown_init();
    return global.breakdown_active;
}

// 0..1 progress through the cutscene (handy for fades in the draw code).
function breakdown_progress() {
    breakdown_init();
    return clamp(global.breakdown_time / max(0.01, BREAKDOWN_DURATION), 0, 1);
}

function breakdown_start() {
    breakdown_init();
    if (global.breakdown_active) return;
    // Cut off any conversation. NPCs ignore CANCEL, so story state is untouched.
    if (variable_global_exists("dialogue_manager") && instance_exists(global.dialogue_manager)
    && global.dialogue_manager.dialogue_active) {
        global.dialogue_manager.dialogue_close_and_callback(DialogueResult.CANCEL);
    }
    global.breakdown_active = true;
    global.breakdown_time = 0;
    show_debug_message("BREAKDOWN started (stress maxed)");
}

function breakdown_finish() {
    breakdown_init();
    if (!global.breakdown_active) return;
    global.breakdown_active = false;
    global.breakdown_time = 0;
    stress_set(STRESS_BREAKDOWN_RESET, "breakdown recovery");
    stress_timer_reset();
    show_debug_message("BREAKDOWN finished");
}

// Called every step by obj_game. Starts the breakdown when stress maxes out.
function breakdown_update(_seconds) {
    breakdown_init();
    if (!global.breakdown_active) {
        if (stress_get() >= STRESS_MAX && !tourniquet_minigame_is_active()) {
            breakdown_start();
        }
        return;
    }
    global.breakdown_time += _seconds;
    if (global.breakdown_time >= BREAKDOWN_DURATION) breakdown_finish();
}

// PLACEHOLDER cutscene drawn on the GUI layer. Artists: replace this.
function breakdown_draw_gui() {
    if (!breakdown_is_active()) return;
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    var _p = breakdown_progress();
    // Fade in quickly, hold, fade out at the end.
    var _fade = min(1, _p * 5, (1 - _p) * 4);
    var _pulse = 0.5 + 0.5 * sin(current_time / 140);

    draw_set_alpha(0.55 * _fade);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _w, _h, false);
    // Red edges that pulse like a heartbeat.
    var _edge = 60 + _pulse * 40;
    draw_set_alpha((0.35 + 0.25 * _pulse) * _fade);
    draw_set_color(make_color_rgb(140, 0, 0));
    draw_rectangle(0, 0, _w, _edge, false);
    draw_rectangle(0, _h - _edge, _w, _h, false);
    draw_rectangle(0, 0, _edge, _h, false);
    draw_rectangle(_w - _edge, 0, _w, _h, false);

    draw_set_alpha(_fade);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _shake = 3 * _pulse;
    draw_text(_w * 0.5 + irandom_range(-_shake, _shake), _h * 0.5 + irandom_range(-_shake, _shake),
        "I can't... I can't do this.");
    draw_set_color(c_ltgray);
    draw_text(_w * 0.5, _h * 0.5 + 32, "[ breakdown cutscene placeholder ]");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
}
#endregion
