#macro TOURNIQUET_TIGHTEN_TIME  5

function tourniquet_minigame_init() {
    if (!variable_global_exists("tourniquet_minigame")) {
        global.tourniquet_minigame = {
            active: false,
            phase: "CLOSED",
            owner: noone,
            patient_id: "",
            attempt_id: 0,
            position: 0.50,
            position_target: 0.47,
            position_score: 0,
            force: 0,
            force_target: 0.70,
            force_score: 0,
            timer: 0,
            mouse_tracking: false,
            mouse_angle: 0,
            rotation: 0,
            elapsed: 0,
            arm_sprite: ArmBase1,
            result_visible: false,
            total_score: 0,
            grade: "",
            failed: false,
            shake_seed: random(1000)
        };
    }
}

function tourniquet_minigame_is_active() {
    tourniquet_minigame_init();
    return global.tourniquet_minigame.active;
}

function tourniquet_minigame_get_result() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    return {
        position_score: _state.position_score,
        tightness_score: _state.force_score,
        total_score: _state.total_score,
        grade: _state.grade,
        failed: _state.failed
    };
}

function tourniquet_minigame_stress_percent() {
    // The current project stores Stress in 0..100. Higher Stress makes the
    // minigame harder: the player's windows become narrower and less stable.
    return clamp(stress_get_percent(), 0, 1);
}

function tourniquet_minigame_difficulty_percent() {
    // The treatment difficulty reaches its cap at Stress 80. Stress above 80
    // remains maximally difficult without making the minigame chaotic.
    return clamp(tourniquet_minigame_stress_percent() / 0.80, 0, 1);
}

function tourniquet_minigame_stress_instability() {
    // Keep low-Stress play stable. Instability starts around Stress 40,
    // ramps up gradually, and reaches its maximum at Stress 80. Values above
    // 80 stay at the same maximum instead of becoming needlessly chaotic.
    return clamp((tourniquet_minigame_stress_percent() - 0.38) / 0.42, 0, 1);
}

function tourniquet_minigame_position_tolerance() {
    // Use a more even curve so Stress 50 is visibly harder than the starting
    // value, while the high-Stress end is still very narrow.
    var _difficulty = power(tourniquet_minigame_difficulty_percent(), 0.95);
    return lerp(0.070, 0.015, _difficulty);
}

function tourniquet_minigame_force_window() {
    // The green force range follows the same more noticeable Stress curve.
    var _difficulty = power(tourniquet_minigame_difficulty_percent(), 0.95);
    return lerp(0.090, 0.020, _difficulty);
}

function tourniquet_minigame_force_per_turn() {
    var _instability = tourniquet_minigame_stress_instability();
    // Account for the faster high-Stress decay while keeping a full treatment
    // near five to six turns over the existing five-second window.
    return lerp(0.20, 0.31, _instability);
}

// Shared GUI geometry keeps the mouse target and the drawing in the same place.
function tourniquet_minigame_layout() {
    var _gui_w = display_get_gui_width();
    var _gui_h = display_get_gui_height();
    var _w = min(740, _gui_w - 32);
    var _h = min(540, _gui_h - 32);
    var _x = (_gui_w - _w) * 0.5;
    var _y = (_gui_h - _h) * 0.5;
    var _scale = min(_w / 740, _h / 540);
    return {
        x: _x, y: _y, w: _w, h: _h, scale: _scale,
        arm_x: _x + _w * 0.27,
        arm_top: _y + 62 * _scale,
        arm_height: 335 * _scale,
        dial_x: _x + _w * 0.73,
        dial_y: _y + 216 * _scale,
        dial_radius: 72 * _scale
    };
}

// Positive is clockwise. Wrapping avoids a jump when the cursor passes 0 degrees.
function tourniquet_minigame_turn_delta(_previous, _current) {
    return ((_previous - _current + 540) mod 360) - 180;
}

function tourniquet_minigame_start(_owner) {
    tourniquet_minigame_init();

    if (!inventory_has(TOURNIQUET_ITEM_ID)) {
        ui_show_toast("You need a tourniquet first");
        return false;
    }
    if (global.tourniquet_minigame.active || cpr_minigame_is_active() || gauze_minigame_is_active() || box_breath_is_active()) return false;
    var _patient = patient_id_from_npc(_owner);
    var _attempt = _patient == "" ? 0 : patient_begin_treatment(_patient, PatientTreatment.TOURNIQUET);
    if (_patient != "" && _attempt == 0) return false;

    var _state = global.tourniquet_minigame;
    _state.active = true;
    _state.phase = "POSITION";
    _state.owner = _owner;
    _state.patient_id = _patient;
    _state.attempt_id = _attempt;
    _state.position = 0.50;
    _state.position_target = 0.47;
    _state.position_score = 0;
    _state.force = 0;
    _state.force_target = 0.70;
    _state.force_score = 0;
    _state.timer = TOURNIQUET_TIGHTEN_TIME;
    _state.mouse_tracking = false;
    _state.mouse_angle = 0;
    _state.rotation = 0;
    _state.elapsed = 0;
    _state.arm_sprite = choose(ArmBase1, ArmBase2, ArmBase3);
    _state.result_visible = false;
    _state.total_score = 0;
    _state.grade = "";
    _state.failed = false;
    _state.shake_seed = random(1000);
    global.tourniquet_minigame = _state;

    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function tourniquet_minigame_restart() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active || _state.phase == "RESULT") return;

    _state.phase = "POSITION";
    _state.position = 0.50;
    _state.position_score = 0;
    _state.force = 0;
    _state.force_score = 0;
    _state.timer = TOURNIQUET_TIGHTEN_TIME;
    _state.mouse_tracking = false;
    _state.mouse_angle = 0;
    _state.rotation = 0;
    _state.elapsed = 0;
    _state.result_visible = false;
    _state.total_score = 0;
    _state.grade = "";
    _state.failed = false;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_score_reward(_score) {
    if (_score >= 90) return 50;
    if (_score >= 75) return 30;
    return 15;
}

function tourniquet_minigame_finish() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active || _state.phase == "RESULT") return;
    tourniquet_minigame_tighten_stop();

    var _position_error = abs(_state.position - _state.position_target);
    var _position_tolerance = tourniquet_minigame_position_tolerance();
    var _position_falloff = max(_position_tolerance * 2.0, 0.05);
    _state.position_score = (_position_error <= _position_tolerance)
        ? 1
        : clamp(1 - (_position_error - _position_tolerance) / _position_falloff, 0, 1);

    var _force_error = abs(_state.force - _state.force_target);
    var _force_window = tourniquet_minigame_force_window();
    var _force_falloff = max(_force_window * 1.5, 0.08);
    _state.force_score = (_force_error <= _force_window)
        ? 1
        : clamp(1 - (_force_error - _force_window) / _force_falloff, 0, 1);

    // Each dynamic correct region is a full-score zone. A miss outside the
    // region falls off gradually, while a very poor placement or force fails.
    var _position_hard_fail = _position_error > max(0.18, _position_tolerance * 3.0);
    var _force_hard_fail = _force_error > max(0.18, _force_window * 3.0);
    _state.total_score = (_state.position_score + _state.force_score) * 50;
    _state.failed = _position_hard_fail || _force_hard_fail || _state.total_score < 60;

    _state.grade = _state.failed ? "Failed" : (_state.total_score >= 90 ? "Excellent"
        : (_state.total_score >= 75 ? "Good" : "Acceptable"));
    var _patient = _state.patient_id;
    if (_patient != "") {
        var _status = patient_apply_treatment_result(_patient, PatientTreatment.TOURNIQUET,
            { success: !_state.failed, score: _state.total_score }, _state.attempt_id);
        if (_status == PatientTreatmentStatus.UNAVAILABLE) {
            tourniquet_minigame_cancel();
            return;
        }
        if (!_state.active) return;
        if (_status == PatientTreatmentStatus.MISUSE) {
            _state.grade = "Incorrect treatment";
            _state.failed = true;
        }
    } else {
        inventory_remove(TOURNIQUET_ITEM_ID, 1);
        if (_state.failed) stress_increase(20, "tourniquet treatment failed");
        else stress_reduce(tourniquet_score_reward(_state.total_score), "successful tourniquet treatment");
    }

    _state.phase = "RESULT";
    _state.mouse_tracking = false;
    _state.result_visible = true;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_minigame_cancel() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;
    tourniquet_minigame_tighten_stop();

    // Before submission Escape does not consume the item; after a result it
    // only closes the already-completed attempt.
    if (_state.patient_id != "") patient_cancel_treatment(_state.patient_id, _state.attempt_id);
    _state.active = false;
    _state.phase = "CLOSED";
    _state.owner = noone;
    _state.patient_id = "";
    _state.attempt_id = 0;
    _state.result_visible = false;
    _state.mouse_tracking = false;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_minigame_step(_seconds) {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;
    _state.elapsed += _seconds;

    // Prevent the same key press from moving the player or opening another
    // interaction while the treatment overlay owns the controls.
    global.inventory_input_consumed = true;

    if (keyboard_check_pressed(vk_escape)) {
        audio_play_sfx(snd_ui_click);
        tourniquet_minigame_cancel();
        return;
    }

    if (!shift_gameplay_locked() && keyboard_check_pressed(ord("R")) && _state.phase != "RESULT") {
        tourniquet_minigame_restart();
        return;
    }

    if (_state.phase == "POSITION") {
        var _instability = tourniquet_minigame_stress_instability();
        var _direction = keyboard_check(vk_down) || keyboard_check(ord("S"));
        var _up = keyboard_check(vk_up) || keyboard_check(ord("W"));
        var _axis = _direction - _up;
        if (_axis != 0) {
            // High Stress makes movement less predictable and more likely to
            // overshoot. The effect starts around Stress 40 and peaks at 80.
            var _variation_spread = lerp(0.04, 0.18, _instability);
            var _variation = lerp(1.0, 0.72, _instability)
                * random_range(1 - _variation_spread, 1 + _variation_spread);
            _state.position += _axis * _seconds * 0.62 * _variation;
            stress_timer_reset();
        }
        // Replace most of the visual shake with actual position drift. Two
        // waves keep it from feeling like a perfectly predictable wobble.
        if (_instability > 0) {
            var _position_drift = sin(global.game_time * 4.0 + _state.shake_seed)
                + sin(global.game_time * 6.7 + _state.shake_seed * 1.73) * 0.45;
            _state.position += _position_drift * _seconds * 0.045 * _instability;
        }
        _state.position = clamp(_state.position, 0.10, 0.90);

        if (keyboard_check_pressed(ord("E"))) {
            var _position_error = abs(_state.position - _state.position_target);
            var _position_tolerance = tourniquet_minigame_position_tolerance();
            var _position_falloff = max(_position_tolerance * 2.0, 0.05);
            _state.position_score = (_position_error <= _position_tolerance)
                ? 1
                : clamp(1 - (_position_error - _position_tolerance) / _position_falloff, 0, 1);
            _state.phase = "TIGHTEN";
            _state.force = 0;
            _state.timer = TOURNIQUET_TIGHTEN_TIME;
            _state.mouse_tracking = false;
            _state.rotation = 0;
            stress_timer_reset();
        }
    } else if (_state.phase == "TIGHTEN") {
        _state.timer -= _seconds;
        var _instability = tourniquet_minigame_stress_instability();
        _state.force = max(0, _state.force - _seconds * lerp(0.10, 0.25, _instability));

        // Force now wanders directly instead of relying on screen shake to
        // communicate difficulty. At high Stress this can move the meter out
        // of the green zone even when the player pauses between inputs.
        if (_instability > 0) {
            var _force_drift = sin(global.game_time * 5.1 + _state.shake_seed * 0.7)
                + sin(global.game_time * 8.3 + _state.shake_seed * 1.41) * 0.35;
            _state.force = clamp(_state.force + _force_drift * _seconds * 0.08 * _instability, 0, 1);
        }

        var _layout = tourniquet_minigame_layout();
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);
        var _radius = point_distance(_layout.dial_x, _layout.dial_y, _mx, _my);
        var _in_ring = _radius >= 24 * _layout.scale && _radius <= 112 * _layout.scale;
        var _spinning = false;
        if (mouse_check_button(mb_left) && _in_ring) {
            var _angle = point_direction(_layout.dial_x, _layout.dial_y, _mx, _my);
            if (_state.mouse_tracking) {
                var _turn = tourniquet_minigame_turn_delta(_state.mouse_angle, _angle);
                // Ignore teleports across the dial. Re-gripping only sets a baseline.
                if (abs(_turn) <= 90) {
                    _state.force = clamp(_state.force
                        + _turn / 360 * tourniquet_minigame_force_per_turn(), 0, 1);
                    _state.rotation += _turn;
                    if (abs(_turn) > 0.25) {
                        stress_timer_reset();
                        _spinning = true;
                    }
                }
            }
            _state.mouse_angle = _angle;
            _state.mouse_tracking = true;
        } else {
            _state.mouse_tracking = false;
        }
        tourniquet_minigame_tighten_sound(_spinning, _seconds);

        if (keyboard_check_pressed(ord("E"))) {
            tourniquet_minigame_finish();
            return;
        }
        if (_state.timer <= 0) {
            // Timeout submits the current force automatically.
            tourniquet_minigame_finish();
            return;
        }
    }

    global.tourniquet_minigame = _state;
}

// Rotate around the image centre without changing the source Sprite origins.
function tourniquet_minigame_draw_centered(_sprite, _frame, _cx, _cy, _scale, _angle = 0) {
    var _ox = (sprite_get_width(_sprite) * 0.5 - sprite_get_xoffset(_sprite)) * _scale;
    var _oy = (sprite_get_height(_sprite) * 0.5 - sprite_get_yoffset(_sprite)) * _scale;
    draw_sprite_ext(_sprite, _frame,
        _cx - lengthdir_x(_ox, _angle) - lengthdir_x(_oy, _angle - 90),
        _cy - lengthdir_y(_ox, _angle) - lengthdir_y(_oy, _angle - 90),
        _scale, _scale, _angle, c_white, 1);
}

function tourniquet_minigame_draw() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;

    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    var _layout = tourniquet_minigame_layout();
    var _s = _layout.scale;
    var _panel_x = _layout.x;
    var _panel_y = _layout.y;
    var _panel_w = _layout.w;
    var _panel_h = _layout.h;
    // Keep the mouse target stable; Stress still affects placement and pressure.
    var _old_filter = gpu_get_texfilter();
    gpu_set_texfilter(false);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _w, _h, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(24, 22, 30));
    draw_rectangle(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, false);
    // Neutral outline keeps the treatment panel readable without the old
    // orange placeholder frame competing with the injury itself.
    draw_set_color(make_color_rgb(72, 68, 80));
    draw_rectangle(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, true);

    var _limb_x = _layout.arm_x;
    var _limb_y1 = _layout.arm_top;
    var _limb_y2 = _limb_y1 + _layout.arm_height;
    tourniquet_minigame_draw_centered(_state.arm_sprite, 0, _limb_x,
        (_limb_y1 + _limb_y2) * 0.5, _s);
    var _wound_frame = floor(_state.elapsed * 6) mod sprite_get_number(WoundAnimated);
    tourniquet_minigame_draw_centered(WoundAnimated, _wound_frame,
        _limb_x, lerp(_limb_y1, _limb_y2, 0.68), _s * 0.65);
    draw_set_color(c_white);
    draw_text(_panel_x + 24, _panel_y + 20, "Tourniquet");

    // The position correct region is visible, while the player still has to
    // move the band into it manually with W/S.
    if (_state.phase == "POSITION") {
        var _position_tolerance = tourniquet_minigame_position_tolerance();
        var _zone_y1 = lerp(_limb_y1, _limb_y2, _state.position_target - _position_tolerance);
        var _zone_y2 = lerp(_limb_y1, _limb_y2, _state.position_target + _position_tolerance);
        draw_set_alpha(0.38);
        draw_set_color(make_color_rgb(75, 205, 105));
        draw_rectangle(_limb_x - 60 * _s, _zone_y1, _limb_x + 60 * _s, _zone_y2, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(130, 240, 150));
        draw_rectangle(_limb_x - 60 * _s, _zone_y1, _limb_x + 60 * _s, _zone_y2, true);
    }

    var _band_y = lerp(_limb_y1, _limb_y2, _state.position);
    if (_state.phase == "POSITION") {
        tourniquet_minigame_draw_centered(Tourniquet, 0, _limb_x, _band_y, _s);
    } else {
        var _spread = lerp(2, -10, _state.force) * _s;
        tourniquet_minigame_draw_centered(TourniquetLeftHalf, 0, _limb_x - _spread, _band_y, _s);
        tourniquet_minigame_draw_centered(TourniquetRightHalf, 0, _limb_x + _spread, _band_y, _s);
        tourniquet_minigame_draw_centered(WindlassRod, 0, _limb_x, _band_y,
            _s * 0.46, 90 - _state.rotation);
    }

    var _text_x = _panel_x + _panel_w * 0.49;
    var _text_w = _panel_w * 0.47 - 20;

    if (_state.phase == "POSITION") {
        draw_set_color(c_white);
        draw_text(_text_x, _panel_y + 90 * _s, "1. POSITION");
        draw_text_ext(_text_x, _panel_y + 124 * _s,
            "Move the strap onto the green area above the wound.", -1, _text_w);
        draw_text(_text_x, _panel_y + 214 * _s, "W / S: move strap");
        draw_text(_text_x, _panel_y + 248 * _s, "E: lock position");
    } else if (_state.phase == "TIGHTEN") {
        draw_set_color(c_white);
        draw_text(_text_x, _panel_y + 58 * _s, "2. TIGHTEN");
        draw_text_ext(_text_x, _panel_y + 88 * _s,
            "Hold left mouse and circle around the rod.", -1, _text_w);
        var _cx = _layout.dial_x;
        var _cy = _layout.dial_y;
        var _radius = _layout.dial_radius;
        draw_set_color(_state.mouse_tracking ? make_color_rgb(130, 230, 190) : make_color_rgb(110, 120, 140));
        draw_circle(_cx, _cy, _radius, true);
        draw_triangle(_cx + _radius, _cy + 18 * _s,
            _cx + _radius - 6 * _s, _cy + 6 * _s,
            _cx + _radius + 6 * _s, _cy + 6 * _s, false);
        draw_triangle(_cx - _radius, _cy - 18 * _s,
            _cx - _radius - 6 * _s, _cy - 6 * _s,
            _cx - _radius + 6 * _s, _cy - 6 * _s, false);
        if (_state.mouse_tracking) {
            draw_circle(_cx + lengthdir_x(_radius, _state.mouse_angle),
                _cy + lengthdir_y(_radius, _state.mouse_angle), 5 * _s, false);
        }
        tourniquet_minigame_draw_centered(WindlassRod, 0, _cx, _cy, _s * 1.15, 90 - _state.rotation);
        draw_set_color(c_white);
        draw_text(_text_x, _panel_y + 302 * _s, "Clockwise: tighten");
        draw_text(_text_x, _panel_y + 328 * _s, "Counterclockwise: loosen");

        var _bar_x1 = _text_x;
        var _bar_x2 = _panel_x + _panel_w - 28;
        var _bar_y = _panel_y + _panel_h - 150 * _s;
        var _bar_h = 20 * _s;
        var _window = tourniquet_minigame_force_window();
        var _window_x1 = lerp(_bar_x1, _bar_x2, _state.force_target - _window);
        var _window_x2 = lerp(_bar_x1, _bar_x2, _state.force_target + _window);
        draw_set_color(make_color_rgb(45, 45, 50));
        draw_rectangle(_bar_x1, _bar_y, _bar_x2, _bar_y + _bar_h, false);
        draw_set_color(make_color_rgb(80, 190, 100));
        draw_rectangle(_window_x1, _bar_y, _window_x2, _bar_y + _bar_h, false);
        draw_set_color(make_color_rgb(235, 210, 70));
        draw_rectangle(_bar_x1, _bar_y + _bar_h * 0.65,
            lerp(_bar_x1, _bar_x2, _state.force), _bar_y + _bar_h, false);
        draw_set_color(c_white);
        draw_rectangle(_bar_x1, _bar_y, _bar_x2, _bar_y + _bar_h, true);
        var _pressure_x = lerp(_bar_x1, _bar_x2, _state.force);
        draw_line(_pressure_x, _bar_y - 3, _pressure_x, _bar_y + _bar_h + 3);
        draw_text(_text_x, _bar_y - 26 * _s,
            "Tightness: " + string_format(_state.force * 100, 2, 0) + "%");
        draw_text(_text_x, _panel_y + _panel_h - 100 * _s,
            "Time: " + string_format(max(0, _state.timer), 2, 1) + "    E: submit");
    } else if (_state.phase == "RESULT") {
        var _result_y = _panel_y + 110 * _s;
        draw_set_color(_state.failed ? make_color_rgb(240, 100, 90) : make_color_rgb(130, 230, 145));
        draw_text(_text_x, _result_y, _state.grade);
        draw_set_color(c_white);
        draw_text(_text_x, _result_y + 42, "Position: " + string_format(_state.position_score * 100, 2, 0) + "%");
        draw_text(_text_x, _result_y + 76, "Tightness: " + string_format(_state.force_score * 100, 2, 0) + "%");
        draw_text(_text_x, _result_y + 110, "Total: " + string_format(_state.total_score, 2, 0) + "%");
        draw_text(_text_x, _result_y + 170, "Press ESC to return");
    }

    if (_state.phase != "RESULT") {
        draw_set_color(make_color_rgb(190, 190, 200));
        draw_text(_panel_x + 24, _panel_y + _panel_h - 42, shift_gameplay_locked() ? "ESC: cancel" : "R: restart     ESC: cancel");
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    gpu_set_texfilter(_old_filter);
}

function tourniquet_minigame_tighten_sound(_spinning, _seconds) {
    if (!variable_global_exists("tourniquet_tighten_inst")) {
        global.tourniquet_tighten_inst = -1;
        global.tourniquet_tighten_idle = 0;
    }
    var _inst = global.tourniquet_tighten_inst;
    if (_spinning) {
        global.tourniquet_tighten_idle = 0;
        var _gain = global.audio_volume_master * global.audio_volume_sfx;
        if (_inst == -1 || !audio_exists(_inst)) {
            global.tourniquet_tighten_inst = audio_play_sound(snd_tighten, 4, true, _gain);
        } else if (audio_is_paused(_inst)) {
            audio_resume_sound(_inst);
        }
    } else if (_inst != -1 && audio_exists(_inst) && !audio_is_paused(_inst)) {
        global.tourniquet_tighten_idle += _seconds;
        if (global.tourniquet_tighten_idle >= 0.12) audio_pause_sound(_inst);
    }
}

function tourniquet_minigame_tighten_stop() {
    if (!variable_global_exists("tourniquet_tighten_inst")) return;
    if (global.tourniquet_tighten_inst != -1 && audio_exists(global.tourniquet_tighten_inst)) audio_stop_sound(global.tourniquet_tighten_inst);
    global.tourniquet_tighten_inst = -1;
}
