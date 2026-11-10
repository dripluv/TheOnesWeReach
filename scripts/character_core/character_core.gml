/// parent character configuration, interaction, and dialogue helpers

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
    portrait_sprite = -1; // -1 = use the character's world sprite (default)
}

function character_cell_blocked(_moving_character, _target_x, _target_y) {
    var _left = _target_x - 8;
    var _right = _target_x + 8;
    var _top = _target_y - 8;
    var _bottom = _target_y + 6;

    var _push_door = collision_rectangle(_left, _top, _right, _bottom, obj_door_push, false, true);
    if (_push_door != noone && !_push_door.is_open) return true;
    var _is_doorway = _push_door != noone;
    if (!_is_doorway) {
        with (obj_door_pull) {
            var _r = get_trigger_rect();
            if (point_in_rectangle(_target_x, _target_y, _r[0], _r[1], _r[2], _r[3])) {
                _is_doorway = true;
                break;
            }
        }
    }

    var _wall_layers = _is_doorway ? [] : ["WorldWalls", "Walls", "walls"];
    for (var _i = 0; _i < array_length(_wall_layers); _i++) {
        var _layer = layer_get_id(_wall_layers[_i]);
        if (_layer == -1) continue;
        var _wall_map = layer_tilemap_get_id(_layer);
        if (_wall_map == -1) continue;
        if (tilemap_get_at_pixel(_wall_map, _left, _top) != 0
        || tilemap_get_at_pixel(_wall_map, _right, _top) != 0
        || tilemap_get_at_pixel(_wall_map, _left, _bottom) != 0
        || tilemap_get_at_pixel(_wall_map, _right, _bottom) != 0) {
            return true;
        }
    }

    // Sprites placed on an Asset layer (cars, rubble, palms...) block too.
    if (!_is_doorway && asset_layers_blocked(_left, _top, _right, _bottom)) return true;

    var _tile_x = floor(_target_x / 32);
    var _tile_y = floor(_target_y / 32);
    var _blocked = false;
    with (obj_character) {
        if (id == _moving_character) continue;
        if ((floor(x / 32) == _tile_x && floor(y / 32) == _tile_y)
        || (variable_instance_exists(id, "target_x") && floor(target_x / 32) == _tile_x && floor(target_y / 32) == _tile_y)) {
            _blocked = true;
            break;
        }
    }
    if (_blocked) return true;
    with (obj_player) {
        if (id == _moving_character) continue;
        if ((floor(x / 32) == _tile_x && floor(y / 32) == _tile_y)
        || (floor(target_x / 32) == _tile_x && floor(target_y / 32) == _tile_y)) {
            _blocked = true;
            break;
        }
    }
    if (_blocked) return true;
    if (collision_rectangle(_left, _top, _right, _bottom, obj_ambulance, false, true) != noone) return true;
    return false;
}

#region Asset layer collision
// Every sprite on these Asset layers blocks movement, using the sprite's collision

#macro BLOCKING_ASSET_LAYERS ["Assets", "assets", "WorldAssets"]

function asset_layers_build() {
    global.asset_block_room = room;
    global.asset_block_rects = [];
    var _names = BLOCKING_ASSET_LAYERS;
    for (var _n = 0; _n < array_length(_names); _n++) {
        var _layer = layer_get_id(_names[_n]);
        if (_layer == -1) continue;
        var _elements = layer_get_all_elements(_layer);
        for (var _e = 0; _e < array_length(_elements); _e++) {
            var _el = _elements[_e];
            if (layer_get_element_type(_el) != layerelementtype_sprite) continue;
            var _spr = layer_sprite_get_sprite(_el);
            if (!sprite_exists(_spr)) continue;

            var _sx = layer_sprite_get_x(_el);
            var _sy = layer_sprite_get_y(_el);
            var _xs = layer_sprite_get_xscale(_el);
            var _ys = layer_sprite_get_yscale(_el);
            var _ang = layer_sprite_get_angle(_el);
            var _xo = sprite_get_xoffset(_spr);
            var _yo = sprite_get_yoffset(_spr);
         
            var _l = sprite_get_bbox_left(_spr) - _xo;
            var _r = sprite_get_bbox_right(_spr) + 1 - _xo;
            var _t = sprite_get_bbox_top(_spr) - _yo;
            var _b = sprite_get_bbox_bottom(_spr) + 1 - _yo;
            var _cx = [_l, _r, _r, _l];
            var _cy = [_t, _t, _b, _b];
            var _c = dcos(_ang), _s = dsin(_ang);
            var _minx = infinity, _miny = infinity, _maxx = -infinity, _maxy = -infinity;
            for (var _k = 0; _k < 4; _k++) {
                var _px = _cx[_k] * _xs;
                var _py = _cy[_k] * _ys;
               
                var _rx = _sx + _px * _c + _py * _s;
                var _ry = _sy - _px * _s + _py * _c;
                _minx = min(_minx, _rx); _maxx = max(_maxx, _rx);
                _miny = min(_miny, _ry); _maxy = max(_maxy, _ry);
            }
            array_push(global.asset_block_rects, [_minx, _miny, _maxx, _maxy]);
        }
    }
}

function asset_layers_blocked(_left, _top, _right, _bottom) {
    if (!variable_global_exists("asset_block_room") || global.asset_block_room != room) asset_layers_build();
    var _rects = global.asset_block_rects;
    for (var _i = 0; _i < array_length(_rects); _i++) {
        var _r = _rects[_i];
        if (_left < _r[2] && _right > _r[0] && _top < _r[3] && _bottom > _r[1]) return true;
    }
    return false;
}

// Call this if you add/move/remove asset sprites in game
function asset_layers_refresh() {
    asset_layers_build();
}
#endregion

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

function dialogue_story_reset() {
    global.dialogue_story_state = {
		maya_outcome: "unknown",
        caleb_outcome: "unknown",
        lily_met: false,
        ethan_met: false,
        lily_return_to_root_after_treatment: false,
        ethan_return_to_root_after_treatment: false,
        lily_outcome_delivered: false,
        ethan_outcome_delivered: false,
        patient_treatment_remaining: { maya: -1, caleb: -1 }
    };
    return global.dialogue_story_state;
}

function dialogue_story_state() {
    if (!variable_global_exists("dialogue_story_state")) {
        return dialogue_story_reset();
    }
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
    if (!variable_struct_exists(_state, "patient_treatment_remaining")) {
        _state.patient_treatment_remaining = { maya: -1, caleb: -1 };
    }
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
    if (_patient != "maya" && _patient != "caleb") {
        show_debug_message("DIALOGUE ERROR: unknown patient '" + string(_patient) + "'.");
        return false;
    }
    if (_outcome != "unknown" && _outcome != "lived" && _outcome != "died") {
        show_debug_message("DIALOGUE ERROR: invalid patient outcome '" + string(_outcome) + "'.");
        return false;
    }

    var _state = dialogue_story_state();
    var _previous = dialogue_get_patient_outcome(_patient);
    // A completed treatment or missed deadline is final for this run.
    if (_previous == _outcome) return true;
    if (_previous != "unknown") return false;
    if (_previous != _outcome) {
        stress_timer_reset();
        if (_outcome == "lived") stress_add(STRESS_PATIENT_LIVED, _patient + " lived");
        if (_outcome == "died")  stress_add(STRESS_PATIENT_DIED, _patient + " died");
    }
	
    if (_outcome != "unknown") {
        switch (_patient) {
            case "maya":
                todo_complete("save_maya");
                todo_add("tell_lily", "Tell Lily what happened to Maya");
                break;
            case "caleb":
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

#region Patient treatment deadlines
#macro PATIENT_TREATMENT_TIME 90.0

function patient_id_from_npc(_owner) {
    if (!instance_exists(_owner) || !variable_instance_exists(_owner, "patient_id")) return "";
    return _owner.patient_id;
}

function patient_treatment_start(_patient) {
    var _timers = dialogue_story_state().patient_treatment_remaining;
    if (!variable_struct_exists(_timers, _patient)) return false;
    if (dialogue_get_patient_outcome(_patient) != "unknown") return false;
    // Repeated conversations must not replenish the patient's time.
    if (variable_struct_get(_timers, _patient) < 0) {
        variable_struct_set(_timers, _patient, PATIENT_TREATMENT_TIME);
    }
    return true;
}

function patient_treatment_is_paused(_patient) {
    if (!variable_global_exists("cpr_minigame")) return false;
    var _cpr = global.cpr_minigame;
    return _cpr.active && _cpr.phase == "PLAY"
        && variable_struct_exists(_cpr, "patient_id") && _cpr.patient_id == _patient;
}

function patient_treatment_update(_seconds) {
    if (variable_global_exists("stress_timer_paused") && global.stress_timer_paused) return;
    var _timers = dialogue_story_state().patient_treatment_remaining;
    var _patients = ["maya", "caleb"];
    var _names = ["Maya", "Caleb"];
    for (var _i = 0; _i < array_length(_patients); ++_i) {
        var _patient = _patients[_i];
        var _remaining = variable_struct_get(_timers, _patient);
        if (_remaining < 0 || dialogue_get_patient_outcome(_patient) != "unknown") continue;
        if (patient_treatment_is_paused(_patient)) continue;
        _remaining = max(0, _remaining - max(0, _seconds));
        variable_struct_set(_timers, _patient, _remaining);
        if (_remaining <= 0) {
            dialogue_set_patient_outcome(_patient, "died");
            ui_show_toast(_names[_i] + " died before treatment", 3.0);
        }
    }
}

function patient_treatment_draw_gui() {
    var _timers = dialogue_story_state().patient_treatment_remaining;
    var _patients = ["maya", "caleb"];
    var _names = ["Maya", "Caleb"];
    var _y = 16 + 14 + string_height("M") + 24;
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    for (var _i = 0; _i < array_length(_patients); ++_i) {
        var _patient = _patients[_i];
        var _remaining = variable_struct_get(_timers, _patient);
        if (_remaining < 0 || dialogue_get_patient_outcome(_patient) != "unknown") continue;
        var _seconds = ceil(_remaining);
        var _part = _seconds mod 60;
        var _text = _names[_i] + ": " + string(_seconds div 60)
            + ":" + (_part < 10 ? "0" : "") + string(_part);
        if (patient_treatment_is_paused(_patient)) _text += " (treating)";
        draw_set_color(c_black);
        draw_set_alpha(0.75);
        draw_rectangle(12, _y - 2, 24 + string_width(_text), _y + string_height(_text) + 2, false);
        draw_set_alpha(1);
        draw_set_color(_remaining <= 15 ? c_red : c_white);
        draw_text(16, _y, _text);
        _y += string_height(_text) + 8;
    }
    draw_set_color(c_white);
}
#endregion


#region Stress system
// Stress lives on the playe:  obj_player.stress 
//   stress_add			+ raises, - lowers
//   stress_increase	always raises
//   stress_reduce		always lowers

#macro STRESS_MAX              100
#macro STRESS_START_MIN        3    
#macro STRESS_START_MAX        14   
#macro STRESS_START            stress_start_value()
#macro STRESS_REPEAT_QUESTION  2    
#macro STRESS_PATIENT_LIVED   -15   
#macro STRESS_PATIENT_DIED     20
#macro STRESS_CPR_REJECTED      8    


enum CprReaction {
    NONE,     // no CPR option at all
    REJECT,   // refuses, berates the player (cpr_reject_dialogue), adds STRESS_CPR_REJECTED
    NEEDS     // actually needs it: starts the CPR minigame
}

function stress_start_value(_reroll = false) {
    if (_reroll || !variable_global_exists("stress_start_rolled")) {
        randomize();
        global.stress_start_rolled = irandom_range(STRESS_START_MIN, STRESS_START_MAX);
    }
    return global.stress_start_rolled;
}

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

// "calm" (< 34%), "tense" (< 67%), "overwhelmed" (67%+)
function stress_get_level() {
    var _p = stress_get_percent();
    if (_p < 0.34) return "calm";
    if (_p < 0.67) return "tense";
    return "overwhelmed";
}

function stress_reset() {
    global.dialogue_asked = {};
    return stress_set(stress_start_value(true), "reset");
}
#endregion


#region Idle stress timer
// Dialogue choices, starting a conversation and patient outcomes reset it
// automatically. Call stress_timer_reset() from minigames/puzzles when the
// player does something meaningful. Use stress_timer_pause(true) during
// cutscenes or menus (and false to resume).

#macro STRESS_IDLE_GRACE          12     
#macro STRESS_IDLE_INTERVAL       1      
#macro STRESS_IDLE_AMOUNT         1      
#macro STRESS_IDLE_RESET_ON_MOVE  false  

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

function stress_timer_get_idle_percent() {
    stress_timer_init();
    return clamp(global.stress_idle_time / max(0.01, STRESS_IDLE_GRACE), 0, 1);
}
#endregion


#region Mouse hover + click interaction
// Anything the player can click on (NPCs, floor pickups) needs ALL of the folowing
//   - get_hover_bounds()  method returning [left, top, right, bottom] in room space
//   - interact()          method that runs when it's clicked while in range
//   - interaction_range   how close the player must be for a click to work
// To make a new object clickable, add it to INTERACTABLE_TYPES below.

#macro INTERACTABLE_TYPES    [obj_character, obj_item_pickup, obj_door_push]
#macro HIGHLIGHT_OUTLINE_PX  2   

function interact_hover_update() {
    global.hover_target = noone;
    if (dialogue_is_active() || tourniquet_minigame_is_active() || cpr_minigame_is_active() || breakdown_is_active()) return noone;
    if (todo_mouse_over_ui()) return noone;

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

// Outline
function draw_sprite_highlight(_sprite, _subimg, _x, _y, _xscale, _yscale, _rot = 0) {
    var _o = HIGHLIGHT_OUTLINE_PX;
    shader_set(shd_silhouette);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y,      _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y,      _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x,      _y - _o, _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x,      _y + _o, _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y - _o, _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y - _o, _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x - _o, _y + _o, _xscale, _yscale, _rot, c_white, 1);
    draw_sprite_ext(_sprite, _subimg, _x + _o, _y + _o, _xscale, _yscale, _rot, c_white, 1);
    shader_reset();
}


function draw_world_label(_x, _bottom, _text, _col = c_yellow) {
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var _w = string_width(_text);
    var _h = string_height(_text);
    var _lx = _x - _w * 0.5;
    var _ly = _bottom - _h - 4;
    draw_set_alpha(0.85);
    draw_set_color(c_black);
    draw_roundrect(_lx - 4, _ly - 4, _lx + _w + 4, _ly + _h + 4, false);
    draw_set_alpha(1);
    draw_set_color(_col);
    draw_text(_lx, _ly, _text);
    draw_set_color(c_white);
}


function world_mouse_hovering(_left, _top, _right, _bottom) {
    if (dialogue_is_active() || breakdown_is_active() || tourniquet_minigame_is_active() || cpr_minigame_is_active()) return false;
    if (todo_mouse_over_ui()) return false;
    if (variable_global_exists("hover_target") && global.hover_target != noone) return false;
    return point_in_rectangle(mouse_x, mouse_y, _left, _top, _right, _bottom);
}


function room_display_name(_room) {
    if (_room == noone || !room_exists(_room)) return "";
    var _n = room_get_name(_room);
    if (string_copy(_n, 1, 3) == "rm_") _n = string_delete(_n, 1, 3);
    _n = string_replace_all(_n, "_", " ");
    if (_n != "" && string_digits(_n) == _n) return "Room " + _n;
    var _out = "";
    var _cap = true;
    for (var _i = 1; _i <= string_length(_n); _i++) {
        var _c = string_char_at(_n, _i);
        _out += _cap ? string_upper(_c) : _c;
        _cap = (_c == " ");
    }
    return _out;
}
#endregion


#region Stress effects

#macro STRESS_FUZZ_START        0.50 
#macro STRESS_FUZZ_MAX_SCRAMBLE 0.30 
#macro STRESS_FUZZ_MAX_GHOST    0.55 
#macro STRESS_FUZZ_REFRESH      0.12  

#macro STRESS_SLOW_START        0.40  
#macro STRESS_SLOW_MIN_MULT     0.45  


function stress_effect_amount(_start) {
    return clamp((stress_get_percent() - _start) / max(0.01, 1 - _start), 0, 1);
}

function stress_fuzz_amount() { return stress_effect_amount(STRESS_FUZZ_START); }


function stress_move_multiplier() {
    return lerp(1, STRESS_SLOW_MIN_MULT, stress_effect_amount(STRESS_SLOW_START));
}

// text jumbling with stress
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

// text haze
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

// FOR ARTISTS - three ways to plug in the real cutscene:
//   1. Player animation: make a sprite named  spr_player_breakdown.
//      obj_player plays it automatically while the breakdown is active.
//   2. Full-screen art / overlay: replace the body of breakdown_draw_gui().
//   3. Longer/shorter scene: change BREAKDOWN_DURATION, or call
//      breakdown_finish() yourself when your sequence/animation is done
//      (and set BREAKDOWN_DURATION very high so the timer doesn't end it first).

#macro STRESS_BREAKDOWN_RESET  10    
#macro BREAKDOWN_DURATION      4.0   

function breakdown_init() {
    if (!variable_global_exists("breakdown_active")) global.breakdown_active = false;
    if (!variable_global_exists("breakdown_time")) global.breakdown_time = 0;
}

function breakdown_is_active() {
    breakdown_init();
    return global.breakdown_active;
}


function breakdown_progress() {
    breakdown_init();
    return clamp(global.breakdown_time / max(0.01, BREAKDOWN_DURATION), 0, 1);
}

function breakdown_start() {
    breakdown_init();
    if (global.breakdown_active) return;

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


function breakdown_update(_seconds) {
    breakdown_init();
    if (!global.breakdown_active) {
        if (stress_get() >= STRESS_MAX && !tourniquet_minigame_is_active() && !cpr_minigame_is_active()) {
            breakdown_start();
        }
        return;
    }
    global.breakdown_time += _seconds;
    if (global.breakdown_time >= BREAKDOWN_DURATION) breakdown_finish();
}

// PLACEHOLDER cutscene drawn on the GUI layer. replace all between comments

// ----------------------------------
function breakdown_draw_gui() {
    if (!breakdown_is_active()) return;
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    var _p = breakdown_progress();

    var _fade = min(1, _p * 5, (1 - _p) * 4);
    var _pulse = 0.5 + 0.5 * sin(current_time / 140);

    draw_set_alpha(0.55 * _fade);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _w, _h, false);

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

// --------------------------------------
#endregion
