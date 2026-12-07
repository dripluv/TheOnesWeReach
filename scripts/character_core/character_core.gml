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

#region Puddle footsteps
#macro PUDDLE_LAYERS ["Decals"]
#macro PUDDLE_STEP_VOLUME 1.4

function puddle_layers_build() {
    global.puddle_room = room;
    global.puddle_rects = [];
    var _names = PUDDLE_LAYERS;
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
            var _xo = sprite_get_xoffset(_spr);
            var _yo = sprite_get_yoffset(_spr);
            var _x1 = _sx + (sprite_get_bbox_left(_spr) - _xo) * _xs;
            var _x2 = _sx + (sprite_get_bbox_right(_spr) + 1 - _xo) * _xs;
            var _y1 = _sy + (sprite_get_bbox_top(_spr) - _yo) * _ys;
            var _y2 = _sy + (sprite_get_bbox_bottom(_spr) + 1 - _yo) * _ys;
            array_push(global.puddle_rects, [min(_x1, _x2), min(_y1, _y2), max(_x1, _x2), max(_y1, _y2)]);
        }
    }
}

function puddle_at(_x, _y) {
    if (!variable_global_exists("puddle_room") || global.puddle_room != room) puddle_layers_build();
    var _rects = global.puddle_rects;
    for (var _i = 0; _i < array_length(_rects); _i++) {
        var _r = _rects[_i];
        if (_x >= _r[0] && _x < _r[2] && _y >= _r[1] && _y < _r[3]) return true;
    }
    return false;
}

function puddle_step_update() {
    if (!variable_global_exists("puddle_inst")) global.puddle_inst = -1;
    var _wet = is_moving && puddle_at(x, y);
    var _playing = global.puddle_inst != -1 && audio_is_playing(global.puddle_inst);
    if (_wet && !_playing) {
        var _gain = PUDDLE_STEP_VOLUME * global.audio_volume_master * global.audio_volume_sfx;
        global.puddle_inst = audio_play_sound(snd_puddle_steps, 6, false, _gain);
    } else if (!_wet && _playing) {
        audio_sound_gain(global.puddle_inst, 0, 150);
        global.puddle_inst = -1;
    }
}
#endregion

#region Wandering NPCs
function wander_tile_forbidden(_x, _y) {
    var _l = _x - 16 - 32;
    var _t = _y - 16 - 32;
    var _r = _x + 16 + 32;
    var _b = _y + 16 + 32;
    if (collision_rectangle(_l, _t, _r, _b, obj_door_push, false, true) != noone) return true;
    var _hit = false;
    with (obj_door_pull) {
        var _d = get_trigger_rect();
        if (_l < _d[2] + 1 && _r > _d[0] && _t < _d[3] + 1 && _b > _d[1]) {
            _hit = true;
            break;
        }
    }
    return _hit;
}

function wanderer_step() {
    if (dialogue_is_active() || tourniquet_minigame_is_active() || cpr_minigame_is_active()
        || gauze_minigame_is_active() || box_breath_is_active() || breakdown_is_active()) return;
    if (is_moving) {
        var _remaining = abs(target_x - x) + abs(target_y - y);
        if (_remaining > wander_speed) {
            x += sign(target_x - x) * wander_speed;
            y += sign(target_y - y) * wander_speed;
        } else {
            x = target_x;
            y = target_y;
            is_moving = false;
            wander_wait = random_range(wander_wait_min, wander_wait_max);
        }
        depth = -y;
        return;
    }
    wander_wait -= delta_time / 1000000;
    if (wander_wait > 0) return;
    wander_wait = 0.5;
    var _dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
    var _start = irandom(3);
    for (var _i = 0; _i < 4; _i++) {
        var _dir = _dirs[(_start + _i) mod 4];
        var _nx = x + _dir[0] * tile_size;
        var _ny = y + _dir[1] * tile_size;
        if (abs(_nx - wander_home_x) > wander_radius * tile_size || abs(_ny - wander_home_y) > wander_radius * tile_size) continue;
        if (wander_tile_forbidden(_nx, _ny)) continue;
        if (character_cell_blocked(id, _nx, _ny)) continue;
        target_x = _nx;
        target_y = _ny;
        is_moving = true;
        break;
    }
}
#endregion

function character_init_dialogue_events() {
    image_speed = 1;
    npc_visual_scale = 1.5;

    dialogue_method = function(_speaker) {
        survivor_talk_register(_speaker);
        with (_speaker) {
            event_user(1);
        }
    };
    can_interact = true;
    config.dialogue_method = dialogue_method;
    config.can_interact = can_interact;
    dialogue_result_key = "";
    dialogue_choice_index = -1;
    dialogue_result_treatment = PatientTreatment.NONE;
    dialogue_result = function(_key, _choice_index, _treatment = PatientTreatment.NONE) {
        dialogue_result_key = _key;
        dialogue_choice_index = _choice_index;
        dialogue_result_treatment = _treatment;
        event_user(0);
    };
}

#macro SURVIVOR_TALK_GOAL 3

function survivor_talk_register(_speaker) {
    if (_speaker.object_index == obj_tina_blackwell) return;
    var _talked = dialogue_story_state().survivors_talked;
    if (!array_contains(_talked, _speaker.object_index)) array_push(_talked, _speaker.object_index);
    survivor_talk_update();
}

function survivor_talk_update(_notify = true) {
    if (array_length(dialogue_story_state().survivors_talked) >= SURVIVOR_TALK_GOAL) todo_complete("talk_to_survivors", _notify);
}

function intro_followup_tasks() {
    todo_add("talk_to_survivors", "Talk to the survivors");
    todo_add("explore_second_floor", "Explore the second floor", false);
    survivor_talk_update(false);
    if (dialogue_story_state().second_floor_visited) todo_complete("explore_second_floor", false);
}

function character_find_interactable(_x, _y, _radius, _ignore) {
    var _list = ds_list_create();
    var _count = collision_circle_list(_x, _y, _radius, obj_character, false, true, _list, false);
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

function dialogue_call(_owner, _key, _popup_speed, _waiting_time, _show_body = true, _speaker = undefined) {
    if (!variable_global_exists("dialogue_manager") || !instance_exists(global.dialogue_manager)) {
        ui_show_toast("Dialogue manager is not available");
        return false;
    }
    return global.dialogue_manager.start_dialogue(_owner, _key, _popup_speed, _waiting_time, _show_body, _speaker);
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
        lily_met: false,
        ethan_met: false,
        lily_return_to_root_after_treatment: false,
        ethan_return_to_root_after_treatment: false,
        lily_outcome_delivered: false,
        ethan_outcome_delivered: false,
        survivors_talked: [],
        second_floor_visited: false
    };
    return global.dialogue_story_state;
}

function dialogue_story_state() {
    if (!variable_global_exists("dialogue_story_state")) {
        return dialogue_story_reset();
    }
    var _state = global.dialogue_story_state;
    if (!is_struct(_state)) return dialogue_story_reset();
    if (!variable_struct_exists(_state, "lily_met")) _state.lily_met = false;
    if (!variable_struct_exists(_state, "ethan_met")) _state.ethan_met = false;
    if (!variable_struct_exists(_state, "lily_return_to_root_after_treatment")) _state.lily_return_to_root_after_treatment = false;
    if (!variable_struct_exists(_state, "ethan_return_to_root_after_treatment")) _state.ethan_return_to_root_after_treatment = false;
    if (!variable_struct_exists(_state, "lily_outcome_delivered")) _state.lily_outcome_delivered = false;
    if (!variable_struct_exists(_state, "ethan_outcome_delivered")) _state.ethan_outcome_delivered = false;
    if (!variable_struct_exists(_state, "survivors_talked")) _state.survivors_talked = [];
    if (!variable_struct_exists(_state, "second_floor_visited")) _state.second_floor_visited = false;
    return _state;
}

function dialogue_get_patient_outcome(_patient) {
    return patient_known_outcome(_patient);
}

function dialogue_set_patient_outcome(_patient, _outcome) {
    return patient_set_outcome(_patient, _outcome);
}

// Family groups own their shared tasks; individual patients retain independent state.
function patient_families() {
    static _families = [
        { id: "eli", patients: ["nia", "vivian"], root: "eli_root", outcome_root: "eli_nia_",
          rescue: { id: "save_nia", text: "Find and help Nia and Vivian, Eli's daughters" },
          report: { id: "tell_eli", text: "Tell Eli what happened to Nia and Vivian" } },
        { id: "bella", patients: ["charlotte"], root: "bella_root", outcome_root: "bella_charlotte_",
          rescue: { id: "save_charlotte", text: "Find and help Charlotte, Bella May's mother" },
          report: { id: "tell_bella", text: "Tell Bella May what happened to Charlotte" } }
    ];
    return _families;
}

function patient_family(_id) {
    var _families = patient_families();
    for (var _i = 0; _i < array_length(_families); ++_i) {
        if (_families[_i].id == _id) return _families[_i];
    }
    return undefined;
}

function patient_family_outcome(_family) {
    var _outcome = "lived";
    for (var _i = 0; _i < array_length(_family.patients); ++_i) {
        var _patient_outcome = patient_known_outcome(_family.patients[_i]);
        if (_patient_outcome == "unknown") return "unknown";
        if (_patient_outcome == "died") _outcome = "died";
    }
    return _outcome;
}

function patient_task_priority(_patients) {
    for (var _i = 0; _i < array_length(_patients); ++_i) {
        var _state = patient_get_state(_patients[_i]);
        if (!is_undefined(_state) && _state.definition.has_deadline && _state.definition.can_die) return TodoPriority.CRITICAL;
    }
    return TodoPriority.URGENT;
}

function patient_family_known_outcome(_family) {
    for (var _i = 0; _i < array_length(_family.patients); ++_i) {
        if (patient_known_outcome(_family.patients[_i]) == "unknown") return "unknown";
    }
    return patient_family_outcome(_family);
}

function patient_family_flags(_id) {
    var _story = dialogue_story_state();
    var _key = _id + "_family";
    if (!variable_struct_exists(_story, _key)) {
        variable_struct_set(_story, _key, { met: false, delivered: false, return_to_root: false });
    }
    return variable_struct_get(_story, _key);
}

function patient_family_update(_changed_patient) {
    var _families = patient_families();
    for (var _i = 0; _i < array_length(_families); ++_i) {
        var _family = _families[_i];
        var _flags = patient_family_flags(_family.id);
        if (!_flags.met || patient_family_known_outcome(_family) == "unknown") continue;
        todo_complete(_family.rescue.id);
        if (!_flags.delivered) todo_add(_family.report.id, _family.report.text);
    }
}

function patient_family_talk(_owner, _id) {
    var _family = patient_family(_id);
    var _flags = patient_family_flags(_id);
    var _outcome = patient_family_known_outcome(_family);
    var _key = _family.root;
    if (_outcome != "unknown") {
        _key = _family.outcome_root + _outcome + (_flags.delivered ? "_passive" : "");
    } else if (_flags.return_to_root) {
        _flags.return_to_root = false;
    } else if (_flags.met) {
        _key += "_passive";
    }
    if (!_owner.call_dialogue(_key, 0.04, 1.5)) return false;
    _flags.met = true;
    if (_outcome == "unknown") {
        todo_add(_family.rescue.id, _family.rescue.text, true, patient_task_priority(_family.patients));
        for (var _i = 0; _i < array_length(_family.patients); ++_i) patient_start(_family.patients[_i]);
    } else {
        patient_family_update(undefined);
    }
    return true;
}

function dialogue_result_is_final_exit(_owner) {
    return _owner.dialogue_result_treatment == PatientTreatment.NONE
        && (_owner.dialogue_choice_index == DialogueResult.ACTION_CLOSE || _owner.dialogue_choice_index == DialogueResult.AUTO_CLOSE);
}

function patient_family_finish_report(_owner, _id) {
    if (!dialogue_result_is_final_exit(_owner)) return false;
    var _family = patient_family(_id);
    if (patient_family_known_outcome(_family) == "unknown") return false;
    patient_family_flags(_id).delivered = true;
    todo_complete(_family.report.id);
    return true;
}

// Single-patient families also support meeting the relative after the rescue.
function patient_single_family_talk(_owner, _patient, _family, _speed, _wait) {
    var _story = dialogue_story_state();
    var _outcome = patient_known_outcome(_patient);
    var _met = _family + "_met";
    var _delivered = _family + "_outcome_delivered";
    var _return = _family + "_return_to_root_after_treatment";
    var _key = _family + "_root";
    if (_outcome != "unknown") {
        _key = _family + "_" + _patient + "_" + _outcome + (variable_struct_get(_story, _delivered) ? "_passive" : "");
        _speed = 0.04;
        _wait = 1.0;
    } else if (!variable_struct_get(_story, _return) && variable_struct_get(_story, _met)) {
        _key += "_passive";
        _wait = 1.0;
    }
    if (!_owner.call_dialogue(_key, _speed, _wait)) return false;
    variable_struct_set(_story, _met, true);
    if (_outcome == "unknown") {
        variable_struct_set(_story, _return, false);
        patient_assign_rescue_task(_patient);
        patient_start(_patient);
    } else {
        patient_sync_report_task(_patient);
    }
    return true;
}

#region Stress system
// Stress lives on the playe:  obj_player.stress 
//   stress_add			+ raises, - lowers
//   stress_increase	always raises
//   stress_reduce		always lowers

#macro STRESS_MAX              125
#macro STRESS_BAR_FULL         100
#macro STRESS_START_MIN        5
#macro STRESS_START_MAX        14   
#macro STRESS_START            stress_start_value()
#macro STRESS_REPEAT_QUESTION  2    
#macro STRESS_PATIENT_LIVED   -5   
#macro STRESS_PATIENT_DIED     50
#macro STRESS_CPR_REJECTED     20    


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
function stress_get_percent() { return stress_get() / STRESS_BAR_FULL; }
function stress_overflow_amount() { return clamp((stress_get() - STRESS_BAR_FULL) / max(1, STRESS_MAX - STRESS_BAR_FULL), 0, 1); }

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

#macro STRESS_IDLE_GRACE          5     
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

#macro INTERACTABLE_TYPES    [obj_character, obj_item_pickup]
#macro HIGHLIGHT_OUTLINE_PX  2   

function interact_hover_update() {
    global.hover_target = noone;
    if (dialogue_is_active() || tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active() || box_breath_is_active() || breakdown_is_active()) return noone;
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
            if (fog_point_hidden(x, y)) continue;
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
    if (dialogue_is_active() || breakdown_is_active() || tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active() || box_breath_is_active()) return false;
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
#macro STRESS_FUZZ_MAX_SCRAMBLE 0.40
#macro STRESS_FUZZ_MAX_GHOST    0.55
#macro STRESS_FUZZ_REFRESH      0.12

#macro STRESS_SLOW_START        0.20
#macro STRESS_SLOW_MIN_MULT     0.20

#macro STRESS_SHAKE_START       1.00
#macro STRESS_SHAKE_MAX         8
#macro STRESS_SHAKE_BREAKDOWN   10

#macro STRESS_VIGNETTE_START     0.30
#macro STRESS_VIGNETTE_MAX_ALPHA 0.92
#macro STRESS_VIGNETTE_MIN_SIZE  0.30
#macro STRESS_VIGNETTE_COLOUR    make_color_rgb(30, 0, 4)

#macro STRESS_FACE_SIZE          44


function stress_effect_amount(_start) {
    var _full = STRESS_MAX / STRESS_BAR_FULL;
    return clamp((stress_get_percent() - _start) / max(0.01, _full - _start), 0, 1);
}

function stress_fuzz_amount() { return stress_effect_amount(STRESS_FUZZ_START); }


function stress_move_multiplier() {
    return lerp(1, STRESS_SLOW_MIN_MULT, stress_effect_amount(STRESS_SLOW_START));
}

function stress_shake_amount() {
    if (room == rm_shift_ending) return 0;
    if (breakdown_is_active()) return STRESS_SHAKE_BREAKDOWN;
    return STRESS_SHAKE_MAX * power(stress_effect_amount(STRESS_SHAKE_START), 1.5);
}

function stress_face_sprite() {
    switch (stress_get_level()) {
        case "calm":  return smile;
        case "tense": return melting;
    }
    return melten;
}

function stress_vignette_draw_gui() {
    var _amount = stress_effect_amount(STRESS_VIGNETTE_START);
    if (_amount <= 0) return;
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    var _cx = _w * 0.5;
    var _cy = _h * 0.5;
    var _beat = 1 - 0.05 * _amount * (0.5 + 0.5 * sin(current_time / (260 - 120 * _amount)));
    var _inner = lerp(1.05, STRESS_VIGNETTE_MIN_SIZE, _amount) * _beat;
    var _alpha = STRESS_VIGNETTE_MAX_ALPHA * _amount;
    var _col = STRESS_VIGNETTE_COLOUR;
    var _steps = 64;

    draw_set_alpha(1);
    draw_primitive_begin(pr_trianglestrip);
    for (var _i = 0; _i <= _steps; _i++) {
        var _a = _i / _steps * 2 * pi;
        var _dx = cos(_a) * _cx;
        var _dy = sin(_a) * _cy;
        draw_vertex_colour(_cx + _dx * _inner, _cy + _dy * _inner, _col, 0);
        draw_vertex_colour(_cx + _dx, _cy + _dy, _col, _alpha);
    }
    draw_primitive_end();

    draw_primitive_begin(pr_trianglestrip);
    for (var _i = 0; _i <= _steps; _i++) {
        var _a = _i / _steps * 2 * pi;
        var _dx = cos(_a) * _cx;
        var _dy = sin(_a) * _cy;
        draw_vertex_colour(_cx + _dx, _cy + _dy, _col, _alpha);
        draw_vertex_colour(_cx + _dx * 2, _cy + _dy * 2, _col, _alpha);
    }
    draw_primitive_end();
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
function draw_text_stress_fuzzy(_x, _y, _text, _sep, _w, _fuzz = true) {
    var _amount = _fuzz ? stress_fuzz_amount() : 0;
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

#macro STRESS_BREAKDOWN_BREATHE_TO  90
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
    global.breakdown_ring_inst = audio_play_sfx(snd_earringing);
    show_debug_message("BREAKDOWN started (stress maxed)");
}

function breakdown_finish() {
    breakdown_init();
    if (!global.breakdown_active) return;
    global.breakdown_active = false;
    global.breakdown_time = 0;
    if (variable_global_exists("breakdown_ring_inst") && audio_exists(global.breakdown_ring_inst)) audio_sound_gain(global.breakdown_ring_inst, 0, 400);
    stress_timer_reset();
    if (!box_breath_start(false, true)) stress_set(STRESS_BREAKDOWN_BREATHE_TO, "breakdown recovery");
    show_debug_message("BREAKDOWN finished");
}


function breakdown_update(_seconds) {
    breakdown_init();
    if (!global.breakdown_active) {
        if (stress_get() >= STRESS_MAX && !box_breath_is_active() && !tourniquet_minigame_is_active() && !cpr_minigame_is_active() && !gauze_minigame_is_active()) {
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

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// --------------------------------------
#endregion

#region Opening scene
function intro_cover_active() {
    return variable_global_exists("intro_playing") && global.intro_playing;
}

function intro_cover_draw() {
    if (!intro_cover_active()) return;
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    var _t = current_time / 1000;
    var _sprite = AmbulanceAnimation;
    var _scale = max(1, floor(_h * 0.62 / sprite_get_height(_sprite)));
    var _sw = sprite_get_width(_sprite) * _scale;
    var _sh = sprite_get_height(_sprite) * _scale;
    var _cx = _w * 0.5;
    var _ground_y = round(_h * 0.66);
    var _x = _cx - _sw * 0.5;
    var _y = _ground_y - (sprite_get_bbox_bottom(_sprite) + 1) * _scale;
    var _old_filter = gpu_get_texfilter();
    gpu_set_texfilter(false);

    draw_set_alpha(1);
    var _sky_top = make_color_rgb(8, 10, 22);
    var _sky_low = make_color_rgb(38, 24, 36);
    draw_rectangle_color(0, 0, _w, _ground_y, _sky_top, _sky_top, _sky_low, _sky_low, false);
    var _street_top = make_color_rgb(30, 28, 34);
    var _street_low = make_color_rgb(10, 10, 14);
    draw_rectangle_color(0, _ground_y, _w, _h, _street_top, _street_top, _street_low, _street_low, false);
    draw_set_color(make_color_rgb(70, 62, 70));
    draw_line_width(0, _ground_y, _w, _ground_y, 2);

    draw_set_color(c_black);
    draw_set_alpha(0.35);
    draw_ellipse(_x + _sw * 0.08, _ground_y - _sh * 0.04, _x + _sw * 0.92, _ground_y + _sh * 0.1, false);
    draw_set_alpha(1);

    var _glow = _sh * 0.9;
    var _red_a = 0.5 + 0.5 * sin(_t * 6);
    var _blue_a = 0.5 + 0.5 * sin(_t * 6 + pi);
    gpu_set_blendmode(bm_add);
    draw_circle_color(_cx - _sw * 0.35, _y + _sh * 0.25, _glow, merge_color(c_black, make_color_rgb(200, 30, 40), _red_a * 0.55), c_black, false);
    draw_circle_color(_cx + _sw * 0.35, _y + _sh * 0.25, _glow, merge_color(c_black, make_color_rgb(40, 70, 220), _blue_a * 0.55), c_black, false);
    gpu_set_blendmode(bm_normal);

    var _frame = floor(_t * 3) mod max(1, sprite_get_number(_sprite));
    draw_sprite_ext(_sprite, _frame, _x, _y, _scale, _scale, 0, c_white, 1);

    gpu_set_texfilter(_old_filter);
    draw_set_color(c_white);
    draw_set_alpha(1);
}
#endregion

#region Fog of war
#macro FOG_LAYER_OUTSIDE "OutsideScreen"
#macro FOG_LAYER_INSIDE  "InsideScreen"
#macro FOG_DEPTH         -15000

function fog_init() {
    global.fog_inside = false;
    global.fog_needs_start = true;
    var _names = [FOG_LAYER_OUTSIDE, FOG_LAYER_INSIDE];
    for (var _i = 0; _i < 2; _i++) {
        var _layer = layer_get_id(_names[_i]);
        if (_layer != -1) layer_depth(_layer, FOG_DEPTH - _i);
    }
}

function fog_update() {
    if (!variable_global_exists("fog_needs_start") || !global.fog_needs_start) return;
    var _p = instance_find(obj_player, 0);
    if (_p == noone) return;
    global.fog_needs_start = false;
    fog_set_inside(fog_outside_tile_at(_p.x, _p.y), true);
}

function fog_set_inside(_inside, _force = false) {
    if (!_force && variable_global_exists("fog_inside") && global.fog_inside == _inside) return;
    global.fog_inside = _inside;
    var _out = layer_get_id(FOG_LAYER_OUTSIDE);
    var _in  = layer_get_id(FOG_LAYER_INSIDE);
    if (_out != -1) layer_set_visible(_out, !_inside);
    if (_in  != -1) layer_set_visible(_in, _inside);
}

function fog_is_inside() {
    return variable_global_exists("fog_inside") && global.fog_inside;
}

function fog_tile_at(_layer_name, _x, _y) {
    var _layer = layer_get_id(_layer_name);
    if (_layer == -1) return false;
    var _map = layer_tilemap_get_id(_layer);
    if (_map == -1) return false;
    var _data = tilemap_get_at_pixel(_map, _x, _y);
    return _data != -1 && tile_get_index(_data) != 0;
}

function fog_outside_tile_at(_x, _y) {
    return fog_tile_at(FOG_LAYER_OUTSIDE, _x, _y);
}

function fog_point_hidden(_x, _y) {
    var _name = fog_is_inside() ? FOG_LAYER_INSIDE : FOG_LAYER_OUTSIDE;
    var _layer = layer_get_id(_name);
    if (_layer == -1 || !layer_get_visible(_layer)) return false;
    return fog_tile_at(_name, _x, _y);
}
#endregion
