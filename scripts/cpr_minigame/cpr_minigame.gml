/// Timed CPR rhythm treatment with patient result reporting.
#macro CPR_DURATION 15.0
#macro CPR_SUCCESS_PROGRESS 0.70
#macro CPR_IDEAL_INTERVAL_MIN 0.50
#macro CPR_IDEAL_INTERVAL_MAX 0.60
#macro CPR_MIN_INTERVAL 0.35
#macro CPR_MAX_INTERVAL 0.80
#macro CPR_PROGRESS_PER_PERFECT 0.05
#macro CPR_WAVE_SAMPLE_STEP (1 / 60)
#macro CPR_WAVE_HISTORY 4.0

function cpr_minigame_init() {
    if (!variable_global_exists("cpr_minigame")) {
        global.cpr_minigame = {
            active: false, phase: "CLOSED", owner: noone, patient_id: "", attempt_id: 0,
            elapsed: 0, progress: 0, last_press: -1, first_press: -1,
            wave_sample_time: 0, wave_samples: [{ time: 0, value: 0 }], success: false
        };
    }
}

function cpr_minigame_is_active() {
    cpr_minigame_init();
    return global.cpr_minigame.active;
}

function cpr_minigame_start(_owner) {
    cpr_minigame_init();
    if (global.cpr_minigame.active || tourniquet_minigame_is_active() || gauze_minigame_is_active()) return false;
    var _patient = patient_id_from_npc(_owner);
    var _attempt = _patient == "" ? 0 : patient_begin_treatment(_patient, PatientTreatment.CPR);
    if (_patient != "" && _attempt == 0) return false;
    global.cpr_minigame = {
        active: true, phase: "PLAY", owner: _owner, patient_id: _patient, attempt_id: _attempt,
        elapsed: 0, progress: 0, last_press: -1, first_press: -1,
        wave_sample_time: 0, wave_samples: [{ time: 0, value: 0 }], success: false
    };
    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function cpr_minigame_get_result() {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    return { progress: _s.progress, success: _s.success, complete: _s.phase == "RESULT" };
}

// Judge the player's own intervals rather than an invisible fixed beat.
function cpr_minigame_press(_state) {
    if (_state.first_press < 0) _state.first_press = _state.elapsed;
    if (_state.last_press < 0) {
        _state.last_press = _state.elapsed;
        return;
    }
    var _interval = _state.elapsed - _state.last_press;
    _state.last_press = _state.elapsed;
    var _epsilon = 0.00001;
    if (_interval < CPR_MIN_INTERVAL - _epsilon || _interval > CPR_MAX_INTERVAL + _epsilon) return;

    var _accuracy = 1;
    if (_interval < CPR_IDEAL_INTERVAL_MIN - _epsilon) {
        _accuracy = lerp(0.35, 1, clamp((_interval - CPR_MIN_INTERVAL)
            / (CPR_IDEAL_INTERVAL_MIN - CPR_MIN_INTERVAL), 0, 1));
    } else if (_interval > CPR_IDEAL_INTERVAL_MAX + _epsilon) {
        _accuracy = lerp(1, 0.35, clamp((_interval - CPR_IDEAL_INTERVAL_MAX)
            / (CPR_MAX_INTERVAL - CPR_IDEAL_INTERVAL_MAX), 0, 1));
    }
    _state.progress = min(1, _state.progress + CPR_PROGRESS_PER_PERFECT * _accuracy);
}

function cpr_minigame_close() {
    var _s = global.cpr_minigame;
    if (_s.patient_id != "") patient_cancel_treatment(_s.patient_id, _s.attempt_id);
    _s.active = false;
    _s.phase = "CLOSED";
    _s.owner = noone;
    _s.patient_id = "";
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function cpr_minigame_finish() {
    var _s = global.cpr_minigame;
    if (!_s.active || _s.phase != "PLAY") return;
    _s.success = _s.progress >= CPR_SUCCESS_PROGRESS;
    _s.phase = "RESULT";
    if (_s.patient_id != "") {
        patient_apply_treatment_result(_s.patient_id, PatientTreatment.CPR, { success: _s.success }, _s.attempt_id);
    }
}

function cpr_minigame_step(_seconds) {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    if (!_s.active) return;
    global.inventory_input_consumed = true;

    if (keyboard_check_pressed(vk_escape)) {
        audio_play_sfx(snd_ui_click);
        cpr_minigame_close();
        return;
    }
    if (_s.phase == "RESULT") {
        return;
    }

    _s.elapsed = min(CPR_DURATION, _s.elapsed + max(0, _seconds));
    if (_s.elapsed < CPR_DURATION && keyboard_check_pressed(ord("E"))) {
        cpr_minigame_press(_s);
        stress_timer_reset();
    }
    cpr_minigame_heartbeat_sound(_s);
    // Keep a short sampled history so earlier parts of the trace do not change
    // retroactively when the player's progress increases.
    while (_s.wave_sample_time + CPR_WAVE_SAMPLE_STEP <= _s.elapsed) {
        _s.wave_sample_time += CPR_WAVE_SAMPLE_STEP;
        array_push(_s.wave_samples, {
            time: _s.wave_sample_time,
            value: cpr_minigame_wave(_s.wave_sample_time, _s)
        });
    }
    while (array_length(_s.wave_samples) > 2
        && _s.wave_samples[1].time < _s.elapsed - CPR_WAVE_HISTORY) {
        array_delete(_s.wave_samples, 0, 1);
    }
    if (_s.elapsed >= CPR_DURATION) {
        cpr_minigame_finish();
    }
}

// A stylized CPR feedback trace.
function cpr_minigame_wave(_time, _state) {
    if (_state.first_press < 0 || _time < _state.first_press) return 0;
    var _quality = clamp(_state.progress / CPR_SUCCESS_PROGRESS, 0, 1);
    var _since_start = _time - _state.first_press;
    var _wobble = sin(_since_start * 3.7) * 0.07 * (1 - _quality);
    var _phase_time = _since_start + _wobble;
    var _period = 0.55;
    var _beat = round(_phase_time / _period);
    var _d = _phase_time - _beat * _period;
    var _spike = max(0, 1 - abs(_d) / 0.045);
    var _before = max(0, 1 - abs(_d + 0.08) / 0.04);
    var _after = max(0, 1 - abs(_d - 0.07) / 0.045);
    var _amplitude = lerp(0.10, 1, _quality);
    var _noise = sin(_since_start * 12) * 0.05 * (1 - _quality);
    return (_spike - _before * 0.20 - _after * 0.25 + _noise) * _amplitude;
}

function cpr_minigame_draw() {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    if (!_s.active) return;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _w = min(740, _gw - 32);
    var _h = min(540, _gh - 32);
    var _scale = min(_w / 740, _h / 540);
    var _x = (_gw - _w) * 0.5;
    var _y = (_gh - _h) * 0.5;
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(24, 22, 30));
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_color(make_color_rgb(72, 68, 80));
    draw_rectangle(_x, _y, _x + _w, _y + _h, true);

    draw_set_color(c_white);
    draw_text(_x + 24 * _scale, _y + 20 * _scale, "CPR");
    var _bx1 = _x + 38 * _scale;
    var _bx2 = _x + _w - 38 * _scale;
    var _by = _y + 68 * _scale;
    var _bh = 22 * _scale;
    draw_set_color(make_color_rgb(45, 45, 50));
    draw_rectangle(_bx1, _by, _bx2, _by + _bh, false);
    if (_s.progress > 0) {
        draw_set_color(make_color_rgb(80, 190, 115));
        draw_rectangle(_bx1, _by, lerp(_bx1, _bx2, _s.progress), _by + _bh, false);
    }
    draw_set_color(c_white);
    draw_rectangle(_bx1, _by, _bx2, _by + _bh, true);
    var _threshold_x = lerp(_bx1, _bx2, CPR_SUCCESS_PROGRESS);
    draw_line(_threshold_x, _by - 5 * _scale, _threshold_x, _by + _bh + 5 * _scale);
    draw_text(_bx1, _by + 32 * _scale, "Reach the marker before time runs out");
    draw_text(_bx1, _by + 64 * _scale, "Time: " + string_format(max(0, CPR_DURATION - _s.elapsed), 1, 1));

    var _left = _x + 38 * _scale;
    var _right = _x + _w - 38 * _scale;
    var _center_y = _y + 300 * _scale;
    var _pixels_per_second = 180 * _scale;
    draw_set_color(make_color_rgb(34, 46, 45));
    draw_rectangle(_left, _center_y - 92 * _scale, _right, _center_y + 68 * _scale, false);
    draw_set_color(make_color_rgb(100, 225, 160));
    var _px = _left;
    var _py = _center_y;
    var _samples = _s.wave_samples;
    for (var _i = 0; _i < array_length(_samples); ++_i) {
        var _sample = _samples[_i];
        var _nx = _right - (_s.elapsed - _sample.time) * _pixels_per_second;
        if (_nx < _left) continue;
        var _ny = _center_y - _sample.value * 42 * _scale;
        draw_line(_px, _py, _nx, _ny);
        _px = _nx;
        _py = _ny;
    }
    draw_line(_px, _py, _right, _py);

    if (_s.phase == "PLAY") {
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_color(c_white);
        draw_text(_left, _y + _h - 100 * _scale, "Press E about twice per second");
        draw_text(_left, _y + _h - 55 * _scale, "ESC: cancel");
    } else {
        draw_set_color(_s.success ? make_color_rgb(130, 230, 145) : make_color_rgb(240, 100, 90));
        draw_text(_left, _y + _h - 110 * _scale, _s.success ? "CPR complete" : "CPR failed");
        draw_set_color(c_white);
        draw_text(_left, _y + _h - 70 * _scale, "Press ESC to return");
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

function cpr_minigame_heartbeat_sound(_state) {
    if (_state.first_press < 0 || _state.elapsed >= CPR_DURATION) return;
    if (!variable_struct_exists(_state, "heartbeat_last")) _state.heartbeat_last = -1;
    var _quality = clamp(_state.progress / CPR_SUCCESS_PROGRESS, 0, 1);
    var _since_start = _state.elapsed - _state.first_press;
    var _phase_time = _since_start + sin(_since_start * 3.7) * 0.07 * (1 - _quality);
    var _beat = floor(_phase_time / 0.55);
    if (_beat > _state.heartbeat_last) {
        _state.heartbeat_last = _beat;
        audio_play_sfx(snd_heartbeat, lerp(0.35, 1, _quality));
    }
}
