#macro SHIFT_DURATION_SECONDS 360

enum ShiftPhase {
    PLAYING,
    ENDING_PENDING,
    ENDING
}

function shift_reset() {
    global.shift_phase = ShiftPhase.PLAYING;
    global.shift_end_time = undefined;
}

function shift_gameplay_locked() {
    return variable_global_exists("shift_phase") && global.shift_phase != ShiftPhase.PLAYING;
}

// Returns true on the frame the results open, so Step can stop gameplay there.
function shift_update(_game) {
    if (is_undefined(global.shift_end_time)) {
        // Start after the intro, or immediately in a room launched from the editor.
        if (!intro_cover_active()) {
            global.shift_end_time = global.game_time + SHIFT_DURATION_SECONDS;
            patient_start_shift_deadlines();
        }
        return false;
    }

    if (global.shift_phase == ShiftPhase.PLAYING && global.game_time >= global.shift_end_time) {
        global.shift_phase = ShiftPhase.ENDING_PENDING;
        global.hover_target = noone;
        if (box_breath_is_active()) box_breath_close();

        // Keep the conversation open and remove any treatment that hasn't started.
        _game.dialogue_options = array_filter(_game.dialogue_options, function(_option) {
            return _option.treatment == PatientTreatment.NONE;
        });
        _game.dialogue_selected_option = clamp(_game.dialogue_selected_option, 0, max(0, array_length(_game.dialogue_options) - 1));
        _game.dialogue_option_rects = [];
        ui_show_toast("Time is up. Finish what you're doing.", 4);
    }

    if (global.shift_phase != ShiftPhase.ENDING_PENDING) return false;
    var _door_in_motion = variable_global_exists("door_transitioning") && global.door_transitioning;
    if (_game.dialogue_active || treatment_minigame_is_active() || breakdown_is_active() || _door_in_motion) return false;

    global.shift_phase = ShiftPhase.ENDING;
    audio_shutdown();
    audio_stop_all();
    room_goto(rm_shift_ending);
    return true;
}

function shift_ending_lines() {
    var _dialogues = global.dialogue_texts;
    var _dialogue_keys = variable_struct_get_names(_dialogues);
    array_sort(_dialogue_keys, true);

    var _tina = { name: "Tina Blackwell", portrait: TinaWorld };
    var _eli = { name: "Eli Pearson", portrait: EliWorldSprite };
    var _families = [
        { patient: "maya", speaker: { name: "Lily Nguyen", portrait: LilyWorld } },
        { patient: "caleb", speaker: { name: "Ethan Schaefer", portrait: EthanWorld } },
        { patient: "nia", speaker: _eli },
        { patient: "vivian", speaker: _eli },
        { patient: "charlotte", speaker: { name: "Bella May Gilmore", portrait: Bella_MayWorldSprite } }
    ];
    var _lines = [{ key: "tina_ending_intro", speaker: _tina }];

    for (var _i = 0; _i < array_length(_families); ++_i) {
        var _family = _families[_i];
        var _patient = patient_get_state(_family.patient);
        var _state = _patient.outcome;
        var _report_key = "ending_" + _family.patient + "_report";
        var _template = variable_struct_get(_dialogues, "tina_ending_" + _state);
        var _body = string_replace_all(_template.body, "{name}", _patient.definition.display_name);
        _body = string_replace_all(_body, "{state}", _state);
        variable_struct_set(_dialogues, _report_key, new DialogueText(_body));
        array_push(_lines, { key: _report_key, speaker: _tina, patient: _family.patient });

        var _reaction_prefix = "ending_" + _family.patient + "_" + _state + "_";
        for (var _j = 0; _j < array_length(_dialogue_keys); ++_j) {
            var _key = _dialogue_keys[_j];
            if (string_starts_with(_key, _reaction_prefix)) {
                array_push(_lines, { key: _key, speaker: _family.speaker });
            }
        }
    }

    array_push(_lines, { key: "tina_ending_goodbye", speaker: _tina });
    return _lines;
}

// Returns true while a line should advance through the shared dialogue Step.
function shift_ending_update(_game) {
    if (_game.dialogue_active) return true;

    var _next = _game.ending_next_line;
    if (_next >= array_length(_game.ending_lines)) return false;
    var _line = _game.ending_lines[_next];
    if (!dialogue_call(noone, _line.key, 0.04, 1.6, true, _line.speaker)) return false;
    if (variable_struct_exists(_line, "patient")) patient_apply_outcome_stress(_line.patient);
    if (_next > 0 && _game.ending_lines[_next - 1].speaker.name == _line.speaker.name) {
        _game.dialogue_portrait_anim = 1;
    }
    _game.ending_next_line = _next + 1;
    return true;
}
