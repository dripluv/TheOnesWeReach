/// Temporary tourniquet treatment minigame.
///
/// The minigame deliberately keeps the medical result separate from the UI:
/// it reports position/tightness scores now, while patient outcomes can consume
/// those scores later.

#macro TOURNIQUET_ITEM_ID       "tourniquet"
#macro TOURNIQUET_TIGHTEN_TIME  5

function tourniquet_minigame_init() {
    if (!variable_global_exists("tourniquet_minigame")) {
        global.tourniquet_minigame = {
            active: false,
            phase: "CLOSED",
            owner: noone,
            position: 0.50,
            position_target: 0.47,
            position_score: 0,
            force: 0,
            force_target: 0.70,
            force_score: 0,
            timer: 0,
            sequence: [ord("W"), ord("D"), ord("S"), ord("A")],
            sequence_index: 0,
            result_visible: false,
            total_score: 0,
            grade: "",
            failed: false,
            item_consumed: false,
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

function tourniquet_minigame_force_growth() {
    var _instability = tourniquet_minigame_stress_instability();
    // High Stress makes each correct input less predictable and less useful.
    return lerp(0.20, 0.12, _instability);
}

function tourniquet_minigame_start(_owner) {
    tourniquet_minigame_init();

    if (!inventory_has(TOURNIQUET_ITEM_ID)) {
        ui_show_toast("You need a tourniquet first");
        return false;
    }
    if (global.tourniquet_minigame.active) return false;

    var _state = global.tourniquet_minigame;
    _state.active = true;
    _state.phase = "POSITION";
    _state.owner = _owner;
    _state.position = 0.50;
    _state.position_target = 0.47;
    _state.position_score = 0;
    _state.force = 0;
    _state.force_target = 0.70;
    _state.force_score = 0;
    _state.timer = TOURNIQUET_TIGHTEN_TIME;
    _state.sequence_index = 0;
    _state.result_visible = false;
    _state.total_score = 0;
    _state.grade = "";
    _state.failed = false;
    _state.item_consumed = false;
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
    _state.sequence_index = 0;
    _state.result_visible = false;
    _state.total_score = 0;
    _state.grade = "";
    _state.failed = false;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_minigame_finish() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active || _state.phase == "RESULT") return;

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

    if (_state.failed) {
        _state.grade = "Failed";
        // Failed treatment adds a small amount of stress in the existing
        // project convention; the consumed item is not restored.
        stress_increase(5, "tourniquet treatment failed");
    } else if (_state.total_score >= 90) {
        _state.grade = "Excellent";
        stress_reduce(15, "excellent tourniquet treatment");
    } else if (_state.total_score >= 75) {
        _state.grade = "Good";
        stress_reduce(10, "good tourniquet treatment");
    } else {
        _state.grade = "Acceptable";
        stress_reduce(5, "acceptable tourniquet treatment");
    }

    if (!_state.item_consumed) {
        inventory_remove(TOURNIQUET_ITEM_ID, 1);
        _state.item_consumed = true;
    }

    _state.phase = "RESULT";
    _state.result_visible = true;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_minigame_cancel() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;

    // Escape is a non-attempt exit and therefore does not consume the item.
    _state.active = false;
    _state.phase = "CLOSED";
    _state.owner = noone;
    _state.result_visible = false;
    global.tourniquet_minigame = _state;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function tourniquet_minigame_read_pressed_key() {
    if (keyboard_check_pressed(ord("W"))) return ord("W");
    if (keyboard_check_pressed(ord("D"))) return ord("D");
    if (keyboard_check_pressed(ord("S"))) return ord("S");
    if (keyboard_check_pressed(ord("A"))) return ord("A");
    return -1;
}

function tourniquet_minigame_step(_seconds) {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;

    // Prevent the same key press from moving the player or opening another
    // interaction while the treatment overlay owns the controls.
    global.inventory_input_consumed = true;

    if (keyboard_check_pressed(vk_escape)) {
        tourniquet_minigame_cancel();
        return;
    }

    if (keyboard_check_pressed(ord("R")) && _state.phase != "RESULT") {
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
            _state.sequence_index = 0;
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

        var _pressed = tourniquet_minigame_read_pressed_key();
        if (_pressed != -1) {
            var _expected = _state.sequence[_state.sequence_index];
            if (_pressed == _expected) {
                var _growth_spread = lerp(0.06, 0.20, _instability);
                var _growth = tourniquet_minigame_force_growth()
                    * random_range(1 - _growth_spread, 1 + _growth_spread);
                _state.force = clamp(_state.force + _growth, 0, 1);
                _state.sequence_index = (_state.sequence_index + 1) mod array_length(_state.sequence);
            } else {
                // Wrong keys only reduce a little force, as agreed.
                _state.force = max(0, _state.force - 0.06);
            }
            stress_timer_reset();
        }

        if (keyboard_check_pressed(ord("E"))) {
            tourniquet_minigame_finish();
            return;
        }
        if (_state.timer <= 0) {
            // Timeout submits the current force automatically.
            tourniquet_minigame_finish();
            return;
        }
    } else if (_state.phase == "RESULT") {
        if (keyboard_check_pressed(ord("E"))) {
            _state.active = false;
            _state.phase = "CLOSED";
            _state.owner = noone;
            _state.result_visible = false;
            global.tourniquet_minigame = _state;
            global.inventory_input_consumed = true;
            stress_timer_reset();
        }
    }

    global.tourniquet_minigame = _state;
}

function tourniquet_minigame_draw() {
    tourniquet_minigame_init();
    var _state = global.tourniquet_minigame;
    if (!_state.active) return;

    var _w = display_get_gui_width();
    var _h = display_get_gui_height();
    // Keep the treatment panel mostly stable. A small shake reinforces stress
    // during the active phases, while the actionable difficulty still comes
    // from position/force drift. There is no shake on the result screen.
    var _shake_phase = (_state.phase == "POSITION" || _state.phase == "TIGHTEN");
    var _shake = _shake_phase ? tourniquet_minigame_stress_instability() * 0.75 : 0;
    var _sx = (_shake > 0) ? random_range(-_shake, _shake) : 0;
    var _sy = (_shake > 0) ? random_range(-_shake, _shake) : 0;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _w, _h, false);
    draw_set_alpha(1);

    var _panel_w = min(620, _w - 40);
    var _panel_h = min(500, _h - 40);
    var _panel_x = (_w - _panel_w) * 0.5 + _sx;
    var _panel_y = (_h - _panel_h) * 0.5 + _sy;
    draw_set_color(make_color_rgb(24, 22, 30));
    draw_rectangle(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, false);
    // Neutral outline keeps the treatment panel readable without the old
    // orange placeholder frame competing with the injury itself.
    draw_set_color(make_color_rgb(72, 68, 80));
    draw_rectangle(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, true);

    var _limb_x1 = _panel_x + _panel_w * 0.39;
    var _limb_x2 = _panel_x + _panel_w * 0.61;
    var _limb_y1 = _panel_y + 48;
    var _limb_y2 = _panel_y + _panel_h - 70;
    draw_set_color(make_color_rgb(184, 139, 111));
    draw_rectangle(_limb_x1, _limb_y1, _limb_x2, _limb_y2, false);
    draw_set_color(make_color_rgb(104, 72, 62));
    draw_rectangle(_limb_x1, _limb_y1, _limb_x2, _limb_y2, true);

    // Fixed red bleed area. The player must place the band above it.
    var _bleed_y = lerp(_limb_y1, _limb_y2, 0.68);
    draw_set_color(make_color_rgb(210, 45, 42));
    draw_circle((_limb_x1 + _limb_x2) * 0.5, _bleed_y, 18, false);
    draw_set_color(c_white);
    draw_text(_limb_x2 + 16, _bleed_y - 9, "BLEEDING");

    // The position correct region is visible, while the player still has to
    // move the band into it manually with W/S.
    if (_state.phase == "POSITION") {
        var _position_tolerance = tourniquet_minigame_position_tolerance();
        var _zone_y1 = lerp(_limb_y1, _limb_y2, _state.position_target - _position_tolerance);
        var _zone_y2 = lerp(_limb_y1, _limb_y2, _state.position_target + _position_tolerance);
        draw_set_alpha(0.38);
        draw_set_color(make_color_rgb(75, 205, 105));
        draw_rectangle(_limb_x1 - 10, _zone_y1, _limb_x2 + 10, _zone_y2, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(130, 240, 150));
        draw_rectangle(_limb_x1 - 10, _zone_y1, _limb_x2 + 10, _zone_y2, true);
    }

    var _band_y = lerp(_limb_y1, _limb_y2, _state.position);
    draw_set_color(make_color_rgb(210, 170, 52));
    draw_rectangle(_limb_x1 - 10, _band_y - 8, _limb_x2 + 10, _band_y + 8, false);
    draw_set_color(c_white);
    draw_rectangle(_limb_x1 - 10, _band_y - 8, _limb_x2 + 10, _band_y + 8, true);

    if (_state.phase == "POSITION") {
        draw_set_color(c_white);
        draw_text(_panel_x + 24, _panel_y + _panel_h - 52, "W/S: move tourniquet     E: confirm     R: restart     ESC: cancel");
    } else if (_state.phase == "TIGHTEN") {
        var _bar_x1 = _panel_x + 50;
        var _bar_x2 = _panel_x + _panel_w - 50;
        var _bar_y = _panel_y + _panel_h - 142;
        var _bar_h = 24;
        var _window = tourniquet_minigame_force_window();
        var _window_x1 = lerp(_bar_x1, _bar_x2, _state.force_target - _window);
        var _window_x2 = lerp(_bar_x1, _bar_x2, _state.force_target + _window);
        draw_set_color(make_color_rgb(45, 45, 50));
        draw_rectangle(_bar_x1, _bar_y, _bar_x2, _bar_y + _bar_h, false);
        draw_set_color(make_color_rgb(80, 190, 100));
        draw_rectangle(_window_x1, _bar_y, _window_x2, _bar_y + _bar_h, false);
        draw_set_color(c_white);
        draw_rectangle(_bar_x1, _bar_y, _bar_x2, _bar_y + _bar_h, true);
        draw_set_color(make_color_rgb(235, 210, 70));
        draw_rectangle(_bar_x1, _bar_y, lerp(_bar_x1, _bar_x2, _state.force), _bar_y + _bar_h, false);

        var _sequence_text = "Sequence: ";
        for (var _i = 0; _i < array_length(_state.sequence); ++_i) {
            var _letter = chr(_state.sequence[_i]);
            _sequence_text += (_i == _state.sequence_index ? "[" + _letter + "] " : _letter + " ");
        }
        draw_set_color(c_white);
        draw_text(_panel_x + 24, _panel_y + _panel_h - 112, _sequence_text);
        draw_text(_panel_x + 24, _panel_y + _panel_h - 82, "Time: " + string_format(max(0, _state.timer), 2, 1) + "    E: confirm");
        draw_text(_panel_x + 24, _panel_y + _panel_h - 52, "W-D-S-A: tighten     R: restart     ESC: cancel");
    } else if (_state.phase == "RESULT") {
        var _result_y = _panel_y + _panel_h - 140;
        draw_set_color(_state.failed ? make_color_rgb(240, 100, 90) : make_color_rgb(130, 230, 145));
        draw_text(_panel_x + 24, _result_y, _state.grade);
        draw_set_color(c_white);
        draw_text(_panel_x + 24, _result_y + 30, "Position: " + string_format(_state.position_score * 100, 2, 0) + "%");
        draw_text(_panel_x + 24, _result_y + 54, "Tightness: " + string_format(_state.force_score * 100, 2, 0) + "%");
        draw_text(_panel_x + 24, _result_y + 78, "Total: " + string_format(_state.total_score, 2, 0) + "%");
        draw_text(_panel_x + 24, _result_y + 112, "Press E to return");
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}
