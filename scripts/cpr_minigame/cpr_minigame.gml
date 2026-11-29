/// Timed CPR rhythm treatment with patient result reporting.
#macro CPR_DURATION_MIN 22.0
#macro CPR_DURATION_MAX 30.0
#macro CPR_SUCCESS_PROGRESS 0.70
#macro CPR_FIRST_BEAT 1.2
#macro CPR_BEAT_INTERVAL 0.60
#macro CPR_HIT_WINDOW 0.16
#macro CPR_WAVE_START_STRENGTH 0.22
#macro CPR_WAVE_SAMPLE_STEP (1 / 60)
#macro CPR_WAVE_HISTORY 4.0

function cpr_minigame_duration(_stress, _roll) {
    var _weight = power(clamp(_roll, 0, 1), lerp(2, 0.5, clamp(_stress, 0, 1)));
    return lerp(CPR_DURATION_MIN, CPR_DURATION_MAX, _weight);
}

function cpr_minigame_state(_owner, _duration) {
    // Leave enough time after the last peak for its full input window.
    var _beats = _duration > 0
        ? floor((_duration - CPR_HIT_WINDOW - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL) + 1 : 0;
    return {
        active: _duration > 0, phase: _duration > 0 ? "PLAY" : "CLOSED", owner: _owner,
        patient_id: "", attempt_id: 0, practice: false, last_practice_hit: -1,
        elapsed: 0, duration: _duration, progress: 0, success: false, misuse: false,
        beat_count: _beats, beat_hits: array_create(_beats, false), hit_count: 0, hit_flash: 0,
        wave_strength: CPR_WAVE_START_STRENGTH,
        wave_sample_time: 0, wave_samples: [{ time: 0, value: 0 }]
    };
}

function cpr_minigame_init() {
    if (!variable_global_exists("cpr_minigame")) {
        global.cpr_minigame = cpr_minigame_state(noone, 0);
    }
}

function cpr_minigame_is_active() {
    cpr_minigame_init();
    return global.cpr_minigame.active;
}

function cpr_minigame_start(_owner, _practice = false) {
    cpr_minigame_init();
    if (global.cpr_minigame.active || tourniquet_minigame_is_active() || gauze_minigame_is_active() || box_breath_is_active()) return false;
    var _patient = _practice ? "" : patient_id_from_npc(_owner);
    var _attempt = _patient == "" ? 0 : patient_begin_treatment(_patient, PatientTreatment.CPR);
    if (_patient != "" && _attempt == 0) return false;
    var _duration = cpr_minigame_duration(stress_get_percent(), random(1));
    global.cpr_minigame = cpr_minigame_state(_owner, _duration);
    global.cpr_minigame.practice = _practice;
    if (_practice) global.cpr_minigame.beat_count = TUTORIAL_CPR_BEATS;
    global.cpr_minigame.patient_id = _patient;
    global.cpr_minigame.attempt_id = _attempt;
    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function cpr_minigame_get_result() {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    return { progress: _s.progress, success: _s.success, complete: _s.phase == "RESULT" };
}

// The waveform, prompts and input judgment share the same beat times.
function cpr_minigame_press(_state) {
    if (_state.phase != "PLAY" || (!_state.practice && _state.elapsed >= _state.duration)) return false;
    var _beat = round((_state.elapsed - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL);
    if (_beat < 0) return false;
    if (_state.practice) {
        if (_beat == _state.last_practice_hit) return false;
    } else if (_beat >= _state.beat_count || _state.beat_hits[_beat]) return false;
    var _time = CPR_FIRST_BEAT + _beat * CPR_BEAT_INTERVAL;
    if (abs(_state.elapsed - _time) > CPR_HIT_WINDOW + 0.00001) return false;
    if (_state.practice) _state.last_practice_hit = _beat;
    else _state.beat_hits[_beat] = true;
    _state.hit_count += 1;
    // Longer attempts require proportionally more repetitions.
    _state.progress = _state.hit_count / _state.beat_count;
    _state.hit_flash = 0.18;
    return true;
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
        var _status = patient_apply_treatment_result(_s.patient_id, PatientTreatment.CPR, { success: _s.success }, _s.attempt_id);
        if (_status == PatientTreatmentStatus.UNAVAILABLE) { cpr_minigame_close(); return; }
        _s.misuse = _status == PatientTreatmentStatus.MISUSE;
        if (_s.misuse) _s.success = false;
    }
}

function cpr_minigame_step(_seconds) {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    if (!_s.active) return;
    global.inventory_input_consumed = true;

    if (!_s.practice && keyboard_check_pressed(vk_escape)) {
        audio_play_sfx(snd_ui_click);
        cpr_minigame_close();
        return;
    }
    if (_s.phase == "RESULT") {
        return;
    }

    var _dt = max(0, _seconds);
    _s.elapsed = _s.practice ? _s.elapsed + _dt : min(_s.duration, _s.elapsed + _dt);
    _s.hit_flash = max(0, _s.hit_flash - _dt);
    var _pressed = keyboard_check_pressed(ord("E")) || mouse_check_button_pressed(mb_left);
    if ((_s.practice || _s.elapsed < _s.duration) && _pressed) {
        if (cpr_minigame_press(_s)) stress_timer_reset();
    }
    var _quality = clamp(_s.progress / CPR_SUCCESS_PROGRESS, 0, 1);
    var _strength = lerp(CPR_WAVE_START_STRENGTH, 1, _quality);
    _s.wave_strength = lerp(_s.wave_strength, _strength, 1 - exp(-6 * _dt));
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
    if ((_s.practice && _s.progress >= CPR_SUCCESS_PROGRESS)
        || (!_s.practice && _s.elapsed >= _s.duration)) {
        cpr_minigame_finish();
    }
}

// Keep the existing heartbeat sound aligned with the new scoring peaks.
function cpr_minigame_heartbeat_sound(_state) {
    if (_state.elapsed < CPR_FIRST_BEAT || (!_state.practice && _state.elapsed >= _state.duration)) return;
    if (!variable_struct_exists(_state, "heartbeat_last")) _state.heartbeat_last = -1;
    var _beat = floor((_state.elapsed - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL);
    if (_beat > _state.heartbeat_last) {
        _state.heartbeat_last = _beat;
        var _quality = clamp(_state.progress / CPR_SUCCESS_PROGRESS, 0, 1);
        audio_play_sfx(snd_heartbeat, lerp(0.35, 1, _quality));
    }
}

// A stylized CPR feedback trace.
function cpr_minigame_wave(_time, _state) {
    var _beat = round((_time - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL);
    if (_beat < 0) return 0;
    var _d = _time - (CPR_FIRST_BEAT + _beat * CPR_BEAT_INTERVAL);
    var _spike = max(0, 1 - abs(_d) / 0.045);
    var _before = max(0, 1 - abs(_d + 0.08) / 0.04);
    var _after = max(0, 1 - abs(_d - 0.07) / 0.045);
    return (_spike - _before * 0.20 - _after * 0.25) * _state.wave_strength;
}

function cpr_minigame_draw() {
    cpr_minigame_init();
    var _s = global.cpr_minigame;
    if (!_s.active) return;

    var _gw = minigame_gui_width();
    var _gh = minigame_gui_height();
    var _w = min(740, _gw - 32);
    var _h = min(540, _gh - 32);
    var _scale = min(_w / 740, _h / 540);
    var _x = (_gw - _w) * 0.5;
    var _y = (_gh - _h) * 0.5;
    var _old_font = draw_get_font();
    draw_set_font(-1);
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
    draw_text(_bx1, _by + 32 * _scale, _s.practice ? "Reach the marker to complete practice" : "Reach the marker and keep going until time runs out");
    if (!_s.practice) draw_text(_bx1, _by + 64 * _scale, "Time: " + string_format(max(0, _s.duration - _s.elapsed), 1, 1));

    var _left = _x + 38 * _scale;
    var _right = _x + _w - 38 * _scale;
    var _center_y = _y + 300 * _scale;
    var _pixels_per_second = 180 * _scale;
    var _target_x = lerp(_left, _right, 0.30);
    var _top = _center_y - 92 * _scale;
    var _bottom = _center_y + 68 * _scale;
    draw_set_color(make_color_rgb(34, 46, 45));
    draw_rectangle(_left, _top, _right, _bottom, false);
    draw_set_color(make_color_rgb(46, 72, 60));
    var _window_width = CPR_HIT_WINDOW * _pixels_per_second;
    draw_rectangle(_target_x - _window_width, _top, _target_x + _window_width, _bottom, false);
    draw_set_color(_s.hit_flash > 0 ? c_white : make_color_rgb(110, 180, 135));
    draw_line(_target_x, _top, _target_x, _bottom);
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    if (_s.phase == "PLAY") {
        draw_text_transformed(_target_x, _top - 28 * _scale, "PRESS HERE", 0.85 * _scale, 0.85 * _scale, 0);
    }
    draw_set_halign(fa_left);
    draw_set_color(make_color_rgb(100, 225, 160));
    var _px = _left;
    var _py = _center_y;
    var _samples = _s.wave_samples;
    for (var _i = 0; _i < array_length(_samples); ++_i) {
        var _sample = _samples[_i];
        var _nx = _target_x - (_s.elapsed - _sample.time) * _pixels_per_second;
        if (_nx < _left) continue;
        var _ny = _center_y - _sample.value * 54 * _scale;
        draw_line(_px, _py, _nx, _ny);
        _px = _nx;
        _py = _ny;
    }
    for (var _nx = _target_x; _nx <= _right; _nx += max(1, 2 * _scale)) {
        var _time = _s.elapsed + (_nx - _target_x) / _pixels_per_second;
        var _ny = _center_y - cpr_minigame_wave(_time, _s) * 54 * _scale;
        draw_line(_px, _py, _nx, _ny);
        _px = _nx;
        _py = _ny;
    }

    if (_s.phase == "PLAY") {
        draw_set_halign(fa_center);
        var _first = max(0, floor((_s.elapsed - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL) - 1);
        var _last = _s.practice ? ceil((_s.elapsed + (_right - _target_x) / _pixels_per_second - CPR_FIRST_BEAT) / CPR_BEAT_INTERVAL) + 1 : _s.beat_count;
        for (var _beat = _first; _beat < _last; ++_beat) {
            var _time = CPR_FIRST_BEAT + _beat * CPR_BEAT_INTERVAL;
            var _nx = _target_x + (_time - _s.elapsed) * _pixels_per_second;
            if (_nx < _left + 30 * _scale || _nx > _right - 30 * _scale) continue;
            if (_time < _s.elapsed - CPR_HIT_WINDOW) continue;
            var _ready = abs(_time - _s.elapsed) <= CPR_HIT_WINDOW;
            var _hit = _s.practice ? _beat == _s.last_practice_hit : _s.beat_hits[_beat];
            draw_set_color(_hit ? make_color_rgb(100, 225, 160) : (_ready ? c_white : make_color_rgb(180, 205, 190)));
            var _peak_y = _center_y - cpr_minigame_wave(_time, _s) * 54 * _scale;
            draw_text_transformed(_nx, _peak_y - 24 * _scale, "E / LMB", 0.85 * _scale, 0.85 * _scale, 0);
        }
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_color(c_white);
        if (!_s.practice) draw_text(_left, _y + _h - 55 * _scale, "ESC: cancel");
    } else {
        draw_set_color(_s.success ? make_color_rgb(130, 230, 145) : make_color_rgb(240, 100, 90));
        draw_text(_left, _y + _h - 110 * _scale, _s.misuse ? "Incorrect treatment" : (_s.success ? "CPR complete" : "CPR failed"));
        draw_set_color(c_white);
        draw_text(_left, _y + _h - 70 * _scale, _s.practice ? "Practice complete" : "Press ESC to return");
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_font(_old_font);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
