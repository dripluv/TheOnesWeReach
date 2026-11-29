#macro GAUZE_ITEM_ID          "gauze"
#macro GAUZE_TIME_LIMIT       15
#macro GAUZE_WOUNDS           3
#macro GAUZE_CLICKS_CALM      5
#macro GAUZE_CLICKS_STRESSED  10
#macro GAUZE_SHAKE_MAX        14
#macro GAUZE_SUCCESS_REWARD   15
#macro GAUZE_FAIL_STRESS      20

function gauze_minigame_init() {
    if (!variable_global_exists("gauze_minigame")) {
        global.gauze_minigame = { active: false, phase: "CLOSED", owner: noone, patient_id: "", attempt_id: 0, practice: false };
    }
}

function gauze_minigame_is_active() {
    gauze_minigame_init();
    return global.gauze_minigame.active;
}

function gauze_minigame_difficulty() {
    return clamp(stress_get_percent() / 0.80, 0, 1);
}

function gauze_minigame_layout() {
    var _gw = minigame_gui_width();
    var _gh = minigame_gui_height();
    var _w = min(740, _gw - 32);
    var _h = min(540, _gh - 32);
    var _x = (_gw - _w) * 0.5;
    var _y = (_gh - _h) * 0.5;
    var _s = min(_w / 740, _h / 540);
    return {
        x: _x, y: _y, w: _w, h: _h, scale: _s,
        body_x1: _x + 40 * _s, body_y1: _y + 70 * _s,
        body_x2: _x + _w * 0.62, body_y2: _y + _h - 70 * _s,
        bag_x1: _x + _w * 0.70, bag_y1: _y + 150 * _s,
        bag_x2: _x + _w - 36 * _s, bag_y2: _y + 300 * _s,
        wound_r: 30 * _s
    };
}

function gauze_minigame_wound_pos(_layout, _wound) {
    return {
        x: lerp(_layout.body_x1, _layout.body_x2, _wound.px),
        y: lerp(_layout.body_y1, _layout.body_y2, _wound.py)
    };
}

function gauze_minigame_start(_owner, _practice = false) {
    gauze_minigame_init();
    if (!_practice && !inventory_has(GAUZE_ITEM_ID)) {
        ui_show_toast("You need gauze first");
        return false;
    }
    if (global.gauze_minigame.active || tourniquet_minigame_is_active() || cpr_minigame_is_active() || box_breath_is_active()) return false;
    var _patient = _practice ? "" : patient_id_from_npc(_owner);
    var _attempt = _patient == "" ? 0 : patient_begin_treatment(_patient, PatientTreatment.GAUZE);
    if (_patient != "" && _attempt == 0) return false;

    var _slots = [[0.28, 0.22], [0.72, 0.20], [0.50, 0.45], [0.25, 0.70], [0.74, 0.68], [0.50, 0.85]];
    for (var _k = array_length(_slots) - 1; _k > 0; _k--) {
        var _j = irandom(_k);
        var _tmp = _slots[_k];
        _slots[_k] = _slots[_j];
        _slots[_j] = _tmp;
    }
    var _wounds = [];
    for (var _i = 0; _i < min(GAUZE_WOUNDS, array_length(_slots)); _i++) {
        array_push(_wounds, { px: _slots[_i][0], py: _slots[_i][1], has_gauze: false, packed: 0 });
    }

    global.gauze_minigame = {
        active: true, phase: "PLAY", owner: _owner, patient_id: _patient, attempt_id: _attempt, practice: _practice,
        elapsed: 0,
        wounds: _wounds,
        clicks_needed: round(lerp(GAUZE_CLICKS_CALM, GAUZE_CLICKS_STRESSED, _practice ? 0 : gauze_minigame_difficulty())),
        dragging: false,
        shake_seed: random(1000),
        success: false,
        result_text: ""
    };
    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function gauze_minigame_wounds_left(_s) {
    var _n = 0;
    for (var _i = 0; _i < array_length(_s.wounds); _i++) if (_s.wounds[_i].packed < _s.clicks_needed) _n++;
    return _n;
}

function gauze_minigame_rolls_left(_s) {
    var _n = 0;
    for (var _i = 0; _i < array_length(_s.wounds); _i++) if (!_s.wounds[_i].has_gauze) _n++;
    return _n;
}

function gauze_minigame_carry_pos(_s, _layout) {
    var _shake = GAUZE_SHAKE_MAX * _layout.scale * (_s.practice ? 0 : 1) * clamp((stress_get_percent() - 0.35) / 0.45, 0, 1);
    var _t = current_time / 1000;
    return {
        x: minigame_mouse_x() + (sin(_t * 7.3 + _s.shake_seed) + sin(_t * 11.1 + _s.shake_seed * 2) * 0.5) * _shake,
        y: minigame_mouse_y() + (cos(_t * 6.1 + _s.shake_seed) + sin(_t * 9.7 + _s.shake_seed * 3) * 0.5) * _shake
    };
}

function gauze_minigame_finish(_success) {
    var _s = global.gauze_minigame;
    if (!_s.active || _s.phase != "PLAY") return;
    _s.success = _success;
    _s.dragging = false;
    _s.result_text = _success ? "Wounds packed" : "Out of time";
    if (_s.patient_id != "") {
        var _status = patient_apply_treatment_result(_s.patient_id, PatientTreatment.GAUZE, { success: _success }, _s.attempt_id);
        if (_status == PatientTreatmentStatus.UNAVAILABLE) {
            gauze_minigame_close();
            return;
        }
        if (!_s.active) return;
        if (_status == PatientTreatmentStatus.MISUSE) {
            _s.success = false;
            _s.result_text = "Incorrect treatment";
        } else if (_success) {
            stress_reduce(GAUZE_SUCCESS_REWARD, "successful gauze treatment");
        }
    } else if (!_s.practice) {
        inventory_remove(GAUZE_ITEM_ID, 1);
        if (_success) stress_reduce(GAUZE_SUCCESS_REWARD, "successful gauze treatment");
        else stress_increase(GAUZE_FAIL_STRESS, "gauze treatment failed");
    }
    _s.phase = "RESULT";
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function gauze_minigame_close() {
    var _s = global.gauze_minigame;
    if (_s.phase == "PLAY" && _s.patient_id != "") patient_cancel_treatment(_s.patient_id, _s.attempt_id);
    _s.active = false;
    _s.phase = "CLOSED";
    _s.owner = noone;
    _s.patient_id = "";
    _s.attempt_id = 0;
    _s.dragging = false;
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function gauze_minigame_step(_seconds) {
    gauze_minigame_init();
    var _s = global.gauze_minigame;
    if (!_s.active) return;
    global.inventory_input_consumed = true;

    if (!_s.practice && keyboard_check_pressed(vk_escape)) {
        audio_play_sfx(snd_ui_click);
        gauze_minigame_close();
        return;
    }
    if (_s.phase == "RESULT") return;

    _s.elapsed += _seconds;
    var _layout = gauze_minigame_layout();
    var _mx = minigame_mouse_x();
    var _my = minigame_mouse_y();

    if (!_s.dragging) {
        if (mouse_check_button_pressed(mb_left)) {
            if (gauze_minigame_rolls_left(_s) > 0
            && point_in_rectangle(_mx, _my, _layout.bag_x1, _layout.bag_y1, _layout.bag_x2, _layout.bag_y2)) {
                _s.dragging = true;
                stress_timer_reset();
            } else {
                for (var _i = 0; _i < array_length(_s.wounds); _i++) {
                    var _wd = _s.wounds[_i];
                    var _p = gauze_minigame_wound_pos(_layout, _wd);
                    if (_wd.has_gauze && _wd.packed < _s.clicks_needed
                    && point_distance(_mx, _my, _p.x, _p.y) <= _layout.wound_r * 1.15) {
                        _wd.packed++;
                        stress_timer_reset();
                        break;
                    }
                }
            }
        }
    } else if (!mouse_check_button(mb_left)) {
        _s.dragging = false;
        var _carry = gauze_minigame_carry_pos(_s, _layout);
        for (var _j = 0; _j < array_length(_s.wounds); _j++) {
            var _w = _s.wounds[_j];
            var _wp = gauze_minigame_wound_pos(_layout, _w);
            if (!_w.has_gauze && point_distance(_carry.x, _carry.y, _wp.x, _wp.y) <= _layout.wound_r * 1.3) {
                _w.has_gauze = true;
                break;
            }
        }
    }

    if (gauze_minigame_wounds_left(_s) == 0) {
        gauze_minigame_finish(true);
    } else if (!_s.practice && _s.elapsed >= GAUZE_TIME_LIMIT) {
        gauze_minigame_finish(false);
    }
}

function gauze_minigame_draw_roll(_x, _y, _s) {
    draw_set_color(make_color_rgb(235, 235, 228));
    draw_roundrect_ext(_x - 16 * _s, _y - 12 * _s, _x + 16 * _s, _y + 12 * _s, 8 * _s, 8 * _s, false);
    draw_set_color(make_color_rgb(170, 170, 165));
    draw_roundrect_ext(_x - 16 * _s, _y - 12 * _s, _x + 16 * _s, _y + 12 * _s, 8 * _s, 8 * _s, true);
    draw_line(_x - 6 * _s, _y - 12 * _s, _x - 6 * _s, _y + 12 * _s);
}

function gauze_minigame_draw() {
    gauze_minigame_init();
    var _s = global.gauze_minigame;
    if (!_s.active) return;

    var _L = gauze_minigame_layout();
    var _sc = _L.scale;
    var _gw = minigame_gui_width();
    var _gh = minigame_gui_height();
    var _t = current_time / 1000;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(24, 22, 30));
    draw_rectangle(_L.x, _L.y, _L.x + _L.w, _L.y + _L.h, false);
    draw_set_color(make_color_rgb(72, 68, 80));
    draw_rectangle(_L.x, _L.y, _L.x + _L.w, _L.y + _L.h, true);
    draw_set_color(c_white);
    draw_text(_L.x + 24 * _sc, _L.y + 20 * _sc, "Gauze");

    draw_set_color(make_color_rgb(196, 150, 120));
    draw_roundrect_ext(_L.body_x1, _L.body_y1, _L.body_x2, _L.body_y2, 60 * _sc, 60 * _sc, false);
    draw_set_color(make_color_rgb(150, 110, 88));
    draw_roundrect_ext(_L.body_x1, _L.body_y1, _L.body_x2, _L.body_y2, 60 * _sc, 60 * _sc, true);

    for (var _i = 0; _i < array_length(_s.wounds); _i++) {
        var _w = _s.wounds[_i];
        var _p = gauze_minigame_wound_pos(_L, _w);
        var _r = _L.wound_r;
        var _pack = clamp(_w.packed / max(1, _s.clicks_needed), 0, 1);
        var _done = _pack >= 1;
        if (!_done) {
            var _pulse = 1 + 0.12 * sin(_t * 6 + _i * 2);
            draw_set_alpha(0.55 * (1 - _pack * 0.8));
            draw_set_color(make_color_rgb(140, 10, 16));
            draw_ellipse(_p.x - _r * 1.25 * _pulse, _p.y - _r * 0.9 * _pulse, _p.x + _r * 1.25 * _pulse, _p.y + _r * 0.9 * _pulse, false);
            draw_set_alpha(1);
        }
        draw_set_color(make_color_rgb(110, 0, 8));
        draw_ellipse(_p.x - _r * 0.8, _p.y - _r * 0.45, _p.x + _r * 0.8, _p.y + _r * 0.45, false);

        if (_w.has_gauze) {
            draw_set_color(make_color_rgb(235, 235, 228));
            draw_set_alpha(0.55 + 0.45 * _pack);
            draw_circle(_p.x, _p.y, _r * lerp(0.55, 0.95, _pack), false);
            draw_set_alpha(1);
            draw_set_color(_done ? make_color_rgb(130, 230, 145) : make_color_rgb(235, 210, 70));
            var _segs = 24;
            for (var _k = 0; _k < floor(_segs * _pack); _k++) {
                var _a1 = 90 - _k * 360 / _segs;
                var _a2 = 90 - (_k + 1) * 360 / _segs;
                draw_line_width(_p.x + lengthdir_x(_r * 1.15, _a1), _p.y + lengthdir_y(_r * 1.15, _a1),
                    _p.x + lengthdir_x(_r * 1.15, _a2), _p.y + lengthdir_y(_r * 1.15, _a2), 3 * _sc);
            }
        } else {
            draw_set_color(make_color_rgb(255, 120, 110));
            draw_circle(_p.x, _p.y, _r * 1.15, true);
        }
    }

    draw_set_color(make_color_rgb(92, 60, 40));
    draw_roundrect_ext(_L.bag_x1, _L.bag_y1, _L.bag_x2, _L.bag_y2, 12 * _sc, 12 * _sc, false);
    draw_set_color(make_color_rgb(150, 105, 70));
    draw_roundrect_ext(_L.bag_x1, _L.bag_y1, _L.bag_x2, _L.bag_y2, 12 * _sc, 12 * _sc, true);
    draw_set_color(c_white);
    draw_text(_L.bag_x1 + 10 * _sc, _L.bag_y1 + 8 * _sc, "Bag");
    var _rolls = gauze_minigame_rolls_left(_s) - (_s.dragging ? 1 : 0);
    var _bag_cx = (_L.bag_x1 + _L.bag_x2) * 0.5;
    for (var _n = 0; _n < _rolls; _n++) {
        gauze_minigame_draw_roll(_bag_cx + (_n - (_rolls - 1) * 0.5) * 38 * _sc, (_L.bag_y1 + _L.bag_y2) * 0.5 + 12 * _sc, _sc);
    }

    var _tx = _L.bag_x1;
    draw_set_color(c_white);
    if (_s.phase == "PLAY") {
        var _left = max(0, GAUZE_TIME_LIMIT - _s.elapsed);
        draw_set_color(!_s.practice && _left <= 5 ? make_color_rgb(240, 100, 90) : c_white);
        if (!_s.practice) draw_text(_tx, _L.bag_y2 + 24 * _sc, "Time: " + string_format(_left, 1, 1));
        draw_set_color(c_white);
        draw_text(_tx, _L.bag_y2 + 36 * _sc, "Wounds left: " + string(gauze_minigame_wounds_left(_s)));
        draw_set_color(make_color_rgb(190, 190, 200));
        draw_text(_L.x + 24 * _sc, _L.y + _L.h - 42 * _sc, _s.practice ? "Pack every wound to continue" : "ESC: cancel");
    } else {
        draw_set_color(_s.success ? make_color_rgb(130, 230, 145) : make_color_rgb(240, 100, 90));
        draw_text(_tx, _L.bag_y2 + 24 * _sc, _s.result_text);
        draw_set_color(c_white);
        draw_text(_tx, _L.bag_y2 + 60 * _sc, _s.practice ? "Practice complete" : "Press ESC to return");
    }

    if (_s.dragging) {
        var _c = gauze_minigame_carry_pos(_s, _L);
        gauze_minigame_draw_roll(_c.x, _c.y, _sc * 1.2);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
