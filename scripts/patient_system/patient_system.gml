enum PatientTreatmentStatus {
    UNAVAILABLE,
    READY,
    LOCKED,
    COMPLETE,
    MISUSE,
    REJECT
}

function patient_states() {
    // Keep storage separate from the script name: GML functions are global symbols.
    if (!variable_global_exists("patient_runtime_state") || is_undefined(global.patient_runtime_state)) {
        global.patient_runtime_state = {};
        var _catalog = patient_catalog();
        for (var _i = 0; _i < array_length(_catalog); ++_i) {
            var _create_definition = _catalog[_i];
            patient_register(_create_definition());
        }
    }
    return global.patient_runtime_state;
}

// Durations use seconds. Penalty stress values are nonnegative points.
function patient_defaults() {
    return {
        enabled: true, deadline: 90, has_deadline: true, can_die: true, examination_key: "",
        examination_speed: 0.06, examination_wait: 1.0,
        failure: {}, misuse: {}, portrait_sprite: undefined, world_object: undefined, looks: {},
        rescue_task: undefined, report_task: undefined, report_family: "",
        pending_rules: "Configuration is disabled",
        initialize: undefined, update: undefined, treatment_status: undefined,
        treatment_result: undefined, examination: undefined, outcome_changed: undefined,
        rejection_message: "Treatment refused", locked_message: ""
    };
}

function patient_config_error(_id, _field, _reason) {
    return "Patient '" + string(_id) + "': " + _field + " " + _reason;
}

function patient_valid_number(_value, _minimum) {
    if (!is_numeric(_value)) return false;
    return !is_nan(_value) && !is_infinity(_value) && _value >= _minimum;
}

function patient_definition_error(_definition) {
    if (!is_struct(_definition)) return patient_config_error("<unknown>", "definition", "must be a struct");
    var _id = variable_struct_exists(_definition, "id") ? _definition.id : "<missing>";
    var _strings = ["id", "display_name"];
    for (var _i = 0; _i < array_length(_strings); ++_i) {
        var _field = _strings[_i];
        if (!variable_struct_exists(_definition, _field)) return patient_config_error(_id, _field, "is required");
        var _text = variable_struct_get(_definition, _field);
        if (!is_string(_text) || string_length(string_trim(_text)) == 0) return patient_config_error(_id, _field, "must be a nonempty string");
    }
    if (!is_bool(_definition.enabled)) return patient_config_error(_id, "enabled", "must be true or false");
    if (!is_bool(_definition.has_deadline) || !is_bool(_definition.can_die)) return patient_config_error(_id, "timing and mortality", "must be true or false");
    if (!is_string(_definition.report_family)) return patient_config_error(_id, "report_family", "must be a string");
    var _hooks = ["initialize", "update", "treatment_status", "treatment_result", "examination", "outcome_changed"];
    for (var _h = 0; _h < array_length(_hooks); ++_h) {
        var _hook = variable_struct_get(_definition, _hooks[_h]);
        if (!is_undefined(_hook) && !is_callable(_hook)) return patient_config_error(_id, _hooks[_h], "must be callable");
    }
    if (!is_string(_definition.examination_key) || (_definition.enabled && _definition.examination_key == "")) {
        return patient_config_error(_id, "examination_key", "must name an examination dialogue");
    }
    if (_definition.enabled && (!variable_struct_exists(_definition, "world_sprite") || is_undefined(_definition.world_sprite))) {
        return patient_config_error(_id, "world_sprite", "is required for an enabled patient");
    }
    var _times = ["deadline", "examination_speed", "examination_wait"];
    for (var _i = 0; _i < array_length(_times); ++_i) {
        var _field = _times[_i];
        var _value = variable_struct_get(_definition, _field);
        if (!patient_valid_number(_value, 0) || (_field == "deadline" && _value == 0)) {
            return patient_config_error(_id, _field, "must be finite seconds (deadline must be positive)");
        }
    }
    if (!variable_struct_exists(_definition, "sequence") || !is_array(_definition.sequence)) {
        return patient_config_error(_id, "sequence", "must be an array of treatment IDs");
    }
    var _sequence = _definition.sequence;
    if (_definition.enabled && array_length(_sequence) == 0) return patient_config_error(_id, "sequence", "must contain a required treatment");
    for (var _i = 0; _i < array_length(_sequence); ++_i) {
        if (!is_numeric(_sequence[_i]) || is_undefined(treatment_definition(_sequence[_i]))) {
            return patient_config_error(_id, "sequence[" + string(_i) + "]", "contains an unknown treatment ID");
        }
        for (var _j = 0; _j < _i; ++_j) {
            if (_sequence[_j] == _sequence[_i]) return patient_config_error(_id, "sequence", "must not repeat a treatment");
        }
    }
    var _groups = ["failure", "misuse"];
    var _treatments = treatment_definitions();
    for (var _i = 0; _i < array_length(_groups); ++_i) {
        var _group = _groups[_i];
        var _rules = variable_struct_get(_definition, _group);
        if (!is_struct(_rules)) return patient_config_error(_id, _group, "must be a struct keyed by treatment name");
        var _keys = variable_struct_get_names(_rules);
        for (var _j = 0; _j < array_length(_keys); ++_j) {
            var _key = _keys[_j];
            var _found = false;
            for (var _k = 0; _k < array_length(_treatments); ++_k) {
                if (_treatments[_k].key == _key) _found = true;
            }
            var _field = _group + "." + _key;
            if (!_found) return patient_config_error(_id, _field, "uses an unknown treatment key");
            var _penalty = variable_struct_get(_rules, _key);
            if (!is_struct(_penalty)) return patient_config_error(_id, _field, "must contain stress and seconds");
            var _amounts = ["stress", "seconds"];
            for (var _k = 0; _k < array_length(_amounts); ++_k) {
                var _amount = _amounts[_k];
                if (!variable_struct_exists(_penalty, _amount) || !patient_valid_number(variable_struct_get(_penalty, _amount), 0)) {
                    return patient_config_error(_id, _field + "." + _amount, "must be a finite nonnegative number");
                }
            }
        }
    }
    var _tasks = ["rescue_task", "report_task"];
    for (var _i = 0; _i < array_length(_tasks); ++_i) {
        var _field = _tasks[_i];
        var _task = variable_struct_get(_definition, _field);
        if (is_undefined(_task)) continue;
        if (!is_struct(_task) || !variable_struct_exists(_task, "id") || !variable_struct_exists(_task, "text")) {
            return patient_config_error(_id, _field, "must contain id and text");
        }
        if (!is_string(_task.id) || _task.id == "" || !is_string(_task.text) || _task.text == "") {
            return patient_config_error(_id, _field, "requires nonempty id and text strings");
        }
    }
    return "";
}

function patient_register(_definition) {
    if (!is_struct(_definition)) show_error(patient_config_error("<unknown>", "definition", "must be a struct"), true);
    var _defaults = patient_defaults();
    var _fields = variable_struct_get_names(_defaults);
    for (var _i = 0; _i < array_length(_fields); ++_i) {
        var _field = _fields[_i];
        if (!variable_struct_exists(_definition, _field)) {
            variable_struct_set(_definition, _field, variable_struct_get(_defaults, _field));
        }
    }
    var _error = patient_definition_error(_definition);
    if (_error != "") show_error(_error, true);
    var _states = patient_states();
    if (variable_struct_exists(_states, _definition.id)) show_error(patient_config_error(_definition.id, "id", "is already registered"), true);
    var _state = {
        definition: _definition, remaining: -1, next_step: 0, outcome: "unknown",
        attempt_serial: 0, pending_attempt: 0, pending_treatment: -1,
        saved_room: noone, evacuated: false, encountered: false, outcome_stress_applied: false
    };
    variable_struct_set(_states, _definition.id, _state);
    var _initialize = _definition.initialize;
    if (!is_undefined(_initialize)) _initialize(_state);
    return true;
}

function patient_get_state(_patient) {
    var _states = patient_states();
    if (!variable_struct_exists(_states, _patient)) return undefined;
    return variable_struct_get(_states, _patient);
}

function patient_binding_error(_definition, _dialogues) {
    var _id = _definition.id;
    if (!_definition.enabled) return patient_config_error(_id, "enabled", "is false: " + _definition.pending_rules);
    var _fields = ["world_sprite", "portrait_sprite"];
    for (var _i = 0; _i < array_length(_fields); ++_i) {
        var _field = _fields[_i];
        var _sprite = variable_struct_get(_definition, _field);
        if (_field == "portrait_sprite" && is_undefined(_sprite)) continue;
        if (is_undefined(_sprite) || !sprite_exists(_sprite)) return patient_config_error(_id, _field, "must reference an existing Sprite");
    }
    if (!variable_struct_exists(_dialogues, _definition.examination_key)) {
        return patient_config_error(_id, "examination_key", "references missing dialogue '" + _definition.examination_key + "'");
    }
    if (is_undefined(_definition.world_object)) return patient_config_error(_id, "world_object", "must reference the patient's NPC object");
    return "";
}

function patient_bind(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state)) show_error(patient_config_error(_patient, "id", "is not in patient_catalog"), true);
    var _def = _state.definition;
    // Room instance order may create a patient before obj_game.
    var _dialogues = variable_global_exists("dialogue_texts") ? global.dialogue_texts : DialogueDatabase_Create();
    var _error = patient_binding_error(_def, _dialogues);
    if (_error != "") show_error(_error, true);
    patient_id = _patient;
    display_name = _def.display_name;
    config.display_name = display_name;
    sprite_index = _def.world_sprite;
    if (!is_undefined(_def.portrait_sprite)) portrait_sprite = _def.portrait_sprite;
    patient_apply_sprite();
    if (_state.outcome == "lived" && _state.evacuated && room == _state.saved_room) {
        instance_destroy();
        return;
    }
}

function patient_mark_room_exit(_source_room) {
    var _states = patient_states();
    var _ids = variable_struct_get_names(_states);
    for (var _i = 0; _i < array_length(_ids); ++_i) {
        var _state = variable_struct_get(_states, _ids[_i]);
        if (_state.outcome == "lived" && !_state.evacuated && _state.saved_room == _source_room) {
            _state.evacuated = true;
        }
    }
}

function patient_evacuation_sync() {
    if (room != rm_apartment_base || instance_number(obj_ambulance) <= 0) return;
    var _catalog = patient_catalog();
    var _slot = 0;
    for (var _i = 0; _i < array_length(_catalog); ++_i) {
        var _create_definition = _catalog[_i];
        var _definition = _create_definition();
        var _state = patient_get_state(_definition.id);
        if (is_undefined(_state) || _state.outcome != "lived" || !_state.evacuated) continue;
        var _patient_object = _state.definition.world_object;
        if (instance_number(_patient_object) == 0) {
            // Three compact slots form a row beneath the ambulance; a second row holds the rest.
            var _col = _slot mod 3;
            var _row = floor(_slot / 3);
            var _x = 176 + _col * 48;
            var _y = 688 + _row * 48;
            var _evacuee = instance_create_layer(_x, _y, "Spawns", _patient_object);
            _evacuee.x = _x;
            _evacuee.y = _y;
            _evacuee.depth = -_y;
        }
        _slot += 1;
    }
}

function patient_state_sprite(_state) {
    var _looks = _state.definition.looks;
    if (_state.outcome == "died" && variable_struct_exists(_looks, "died")) return _looks.died;
    if (_state.outcome == "lived" && variable_struct_exists(_looks, "lived")) return _looks.lived;
    if (variable_struct_exists(_looks, "stages")) {
        var _stages = _looks.stages;
        return _stages[clamp(_state.next_step, 0, array_length(_stages) - 1)];
    }
    if (variable_struct_exists(_looks, "hurt")) return _looks.hurt;
    return undefined;
}

function patient_apply_sprite() {
    if (patient_id == "") return;
    var _state = patient_get_state(patient_id);
    if (is_undefined(_state)) return;
    var _sprite = patient_state_sprite(_state);
    if (!is_undefined(_sprite) && sprite_exists(_sprite)) sprite_index = _sprite;
}

function patient_assign_rescue_task(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || patient_known_outcome(_patient) != "unknown") return;
    var _task = _state.definition.rescue_task;
    if (!is_undefined(_task)) todo_add(_task.id, _task.text, true, patient_task_priority([_patient]));
}

function patient_complete_report_task(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state)) return;
    var _task = _state.definition.report_task;
    if (!is_undefined(_task)) todo_complete(_task.id);
}

function patient_id_from_npc(_owner) {
    if (!instance_exists(_owner) || !variable_instance_exists(_owner, "patient_id")) return "";
    return _owner.patient_id;
}

function patient_get_outcome(_patient) {
    var _state = patient_get_state(_patient);
    return is_undefined(_state) ? "unknown" : _state.outcome;
}

// An unexamined death is not information the player can report to a family.
function patient_known_outcome(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || (_state.outcome == "died" && !_state.encountered)) return "unknown";
    return _state.outcome;
}

function patient_sync_report_task(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || patient_known_outcome(_patient) == "unknown") return;
    var _definition = _state.definition;
    var _report = _definition.report_task;
    if (is_undefined(_report) || _definition.report_family == "") return;
    var _story = dialogue_story_state();
    var _met = _definition.report_family + "_met";
    var _delivered = _definition.report_family + "_outcome_delivered";
    if (!variable_struct_exists(_story, _met) || !variable_struct_get(_story, _met)) return;
    if (!is_undefined(_definition.rescue_task)) todo_complete(_definition.rescue_task.id);
    if (!variable_struct_exists(_story, _delivered) || !variable_struct_get(_story, _delivered)) {
        todo_add(_report.id, _report.text);
    }
}

function patient_encounter(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state)) return;
    _state.encountered = true;
    patient_sync_report_task(_patient);
    var _changed = _state.definition.outcome_changed;
    if (_state.outcome != "unknown" && !is_undefined(_changed)) _changed(_state);
}

// Unseen deaths call this later, on their debrief report line, exactly once.
function patient_apply_outcome_stress(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || _state.outcome == "unknown" || _state.outcome_stress_applied) return false;
    _state.outcome_stress_applied = true;
    stress_timer_reset();
    stress_add(_state.outcome == "lived" ? STRESS_PATIENT_LIVED : STRESS_PATIENT_DIED, _patient + " " + _state.outcome);
    return true;
}

function patient_set_outcome(_patient, _outcome) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || !_state.definition.enabled) return false;
    if (_state.outcome == _outcome) return true;
    if (_state.outcome != "unknown" || (_outcome != "lived" && _outcome != "died")) return false;
    if (_outcome == "died" && !_state.definition.can_die) return false;
    _state.outcome = _outcome;
    if (_outcome == "lived") {
        _state.saved_room = room;
        _state.evacuated = false;
    }
    if (variable_struct_exists(_state, "has_pulse")) _state.has_pulse = _outcome == "lived";
    if (_outcome == "died" && variable_struct_exists(_state, "conscious")) _state.conscious = false;
    _state.pending_attempt = 0;
    if (_outcome == "lived" || _state.encountered) patient_apply_outcome_stress(_patient);
    patient_sync_report_task(_patient);
    var _changed = _state.definition.outcome_changed;
    if (!is_undefined(_changed)) _changed(_state);
    return true;
}

function patient_start(_patient) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || !_state.definition.enabled || _state.outcome != "unknown") return false;
    if (_state.remaining < 0) _state.remaining = _state.definition.deadline;
    return true;
}

function patient_start_shift_deadlines() {
    var _states = patient_states();
    var _ids = variable_struct_get_names(_states);
    for (var _i = 0; _i < array_length(_ids); ++_i) {
        var _definition = variable_struct_get(_states, _ids[_i]).definition;
        if (_definition.enabled && _definition.has_deadline && _definition.can_die) patient_start(_ids[_i]);
    }
}

function patient_treatment_status(_patient, _treatment) {
    var _state = patient_get_state(_patient);
    if (is_undefined(_state) || !_state.definition.enabled || _state.outcome != "unknown") {
        return PatientTreatmentStatus.UNAVAILABLE;
    }
    var _status_hook = _state.definition.treatment_status;
    if (!is_undefined(_status_hook)) {
        var _custom_status = _status_hook(_state, _treatment);
        if (!is_undefined(_custom_status)) return _custom_status;
    }
    var _seq = _state.definition.sequence;
    for (var _i = 0; _i < array_length(_seq); ++_i) {
        if (_seq[_i] != _treatment) continue;
        if (_i < _state.next_step) return PatientTreatmentStatus.COMPLETE;
        if (_i > _state.next_step) return PatientTreatmentStatus.LOCKED;
        return PatientTreatmentStatus.READY;
    }
    var _definition = treatment_definition(_treatment);
    if (is_undefined(_definition)) return PatientTreatmentStatus.UNAVAILABLE;
    if (variable_struct_exists(_state.definition.misuse, _definition.key)) return PatientTreatmentStatus.MISUSE;
    if (variable_struct_exists(_definition, "available_without_requirement") && _definition.available_without_requirement) {
        return PatientTreatmentStatus.READY;
    }
    return PatientTreatmentStatus.UNAVAILABLE;
}

function patient_can_treat(_patient, _treatment) {
    var _status = patient_treatment_status(_patient, _treatment);
    return _status == PatientTreatmentStatus.READY || _status == PatientTreatmentStatus.MISUSE;
}

function patient_begin_treatment(_patient, _treatment) {
    if (!patient_can_treat(_patient, _treatment) || !patient_start(_patient)) return 0;
    var _state = patient_get_state(_patient);
    if (_state.pending_attempt != 0) return 0;
    patient_encounter(_patient);
    _state.attempt_serial += 1;
    _state.pending_attempt = _state.attempt_serial;
    _state.pending_treatment = _treatment;
    return _state.pending_attempt;
}

function patient_cancel_treatment(_patient, _attempt) {
    var _state = patient_get_state(_patient);
    if (!is_undefined(_state) && _state.pending_attempt == _attempt) _state.pending_attempt = 0;
}

function patient_expire(_state) {
    if (!_state.definition.has_deadline || !_state.definition.can_die || _state.outcome != "unknown") return;
    var _patient = _state.definition.id;
    if (tourniquet_minigame_is_active() && global.tourniquet_minigame.patient_id == _patient) tourniquet_minigame_cancel();
    if (cpr_minigame_is_active() && global.cpr_minigame.patient_id == _patient) cpr_minigame_close();
    if (gauze_minigame_is_active() && global.gauze_minigame.patient_id == _patient) gauze_minigame_close();
    patient_set_outcome(_patient, "died");
    if (_state.encountered) ui_show_toast(_state.definition.display_name + " died before treatment was completed", 3.0);
}

function patient_apply_treatment_result(_patient, _treatment, _result, _attempt) {
    var _state = patient_get_state(_patient);
    if (_attempt <= 0 || is_undefined(_state) || _state.outcome != "unknown"
        || _state.pending_attempt != _attempt || _state.pending_treatment != _treatment) {
        return PatientTreatmentStatus.UNAVAILABLE;
    }
    var _status = patient_treatment_status(_patient, _treatment);
    if (_status != PatientTreatmentStatus.READY && _status != PatientTreatmentStatus.MISUSE) {
        return PatientTreatmentStatus.UNAVAILABLE;
    }
    _state.pending_attempt = 0;
    var _treatment_def = treatment_definition(_treatment);
    if (_treatment_def.item != "" && !inventory_remove(_treatment_def.item, 1)) {
        return PatientTreatmentStatus.UNAVAILABLE;
    }

    var _misuse = _status == PatientTreatmentStatus.MISUSE;
    var _result_hook = _state.definition.treatment_result;
    if (!is_undefined(_result_hook) && _result_hook(_state, _treatment, _result, _status)) return _status;
    if (_misuse || !_result.success) {
        if (!_misuse && _treatment == PatientTreatment.CPR) {
            patient_set_outcome(_patient, "died");
            return _status;
        }
        var _rules = _misuse ? _state.definition.misuse : _state.definition.failure;
        if (variable_struct_exists(_rules, _treatment_def.key)) {
            var _penalty = variable_struct_get(_rules, _treatment_def.key);
            stress_increase(_penalty.stress, _misuse ? "incorrect treatment" : "treatment failed");
            if (_state.definition.has_deadline) _state.remaining = max(0, _state.remaining - _penalty.seconds);
        }
        if (_state.remaining == 0) patient_expire(_state);
        else if (_misuse) ui_show_toast(_treatment == PatientTreatment.TOURNIQUET ? "The tourniquet worsened the injury" : "That wasn't what they needed. You wasted precious time");
        return _status;
    }

    if (_treatment == PatientTreatment.TOURNIQUET) {
        stress_reduce(tourniquet_score_reward(_result.score), "successful tourniquet treatment");
    }
    var _seq = _state.definition.sequence;
    if (_state.next_step < array_length(_seq) && _seq[_state.next_step] == _treatment) {
        _state.next_step += 1;
        if (_state.next_step == array_length(_seq)) patient_set_outcome(_patient, "lived");
    }
    return _status;
}

function patient_treatment_is_paused(_patient) {
    if (!variable_global_exists("cpr_minigame")) return false;
    var _cpr = global.cpr_minigame;
    return _cpr.active && _cpr.phase == "PLAY" && _cpr.patient_id == _patient;
}

function patient_treatment_update(_seconds) {
    if (variable_global_exists("stress_timer_paused") && global.stress_timer_paused) return;
    var _states = patient_states();
    var _patients = variable_struct_get_names(_states);
    for (var _i = 0; _i < array_length(_patients); ++_i) {
        var _patient = _patients[_i];
        var _state = variable_struct_get(_states, _patient);
        if (_state.remaining < 0 || _state.outcome != "unknown") continue;
        var _update = _state.definition.update;
        if (!is_undefined(_update)) _update(_state, max(0, _seconds));
        if (!_state.definition.has_deadline || _state.outcome != "unknown" || patient_treatment_is_paused(_patient)) continue;
        _state.remaining = max(0, _state.remaining - max(0, _seconds));
        if (_state.remaining == 0) patient_expire(_state);
    }
}

function patient_examination_key(_state) {
    var _examination = _state.definition.examination;
    return is_undefined(_examination) ? _state.definition.examination_key : _examination(_state);
}

// Refresh only this patient's open examination when a timed condition changes.
function patient_refresh_examination(_state) {
    if (!dialogue_is_active()) return;
    var _manager = global.dialogue_manager;
    var _owner = _manager.dialogue_owner;
    if (patient_id_from_npc(_owner) != _state.definition.id) return;
    _manager.dialogue_close_and_callback(DialogueResult.CANCEL);
    with (_owner) event_user(1);
}

function patient_treatment_draw_gui() {
    var _states = patient_states();
    var _patients = variable_struct_get_names(_states);
    var _y = 16 + 14 + string_height("M") + 24;
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    for (var _i = 0; _i < array_length(_patients); ++_i) {
        var _patient = _patients[_i];
        var _state = variable_struct_get(_states, _patient);
        var _remaining = _state.remaining;
        if (!_state.definition.has_deadline || _remaining < 0 || _state.outcome != "unknown") continue;
        var _seconds = ceil(_remaining);
        var _part = _seconds mod 60;
        var _text = _state.definition.display_name + ": " + string(_seconds div 60)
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
