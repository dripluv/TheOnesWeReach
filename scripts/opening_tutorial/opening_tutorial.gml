#macro TUTORIAL_CANVAS_WIDTH 800
#macro TUTORIAL_CANVAS_HEIGHT 580
#macro TUTORIAL_BREATH_HITS 16
#macro TUTORIAL_CPR_BEATS 12

function opening_tutorial_reset() {
    global.opening_tutorial = { active: false, completed: false, stage: 0, passed_wait: 0, speaker: noone };
}

function opening_tutorial_is_active() {
    return variable_global_exists("opening_tutorial") && global.opening_tutorial.active;
}

// Only practice renders in this virtual canvas. Normal treatment keeps its GUI.
function minigame_gui_width() {
    return opening_tutorial_is_active() ? TUTORIAL_CANVAS_WIDTH : display_get_gui_width();
}

function minigame_gui_height() {
    return opening_tutorial_is_active() ? TUTORIAL_CANVAS_HEIGHT : display_get_gui_height();
}

function opening_tutorial_box_height() {
    return max(155, floor(display_get_gui_height() * 0.28));
}

function opening_tutorial_rect() {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _margin = max(16, floor(_gw * 0.03));
    // Leave space above the dialogue for Tina's name plate as well as the panel.
    var _nameplate_h = string_height("Mg") + 14;
    var _available_h = max(1, _gh - _margin - opening_tutorial_box_height() - _nameplate_h - 24);
    var _scale = min((_gw - _margin * 2) / TUTORIAL_CANVAS_WIDTH, _available_h / TUTORIAL_CANVAS_HEIGHT);
    return { x: (_gw - TUTORIAL_CANVAS_WIDTH * _scale) * 0.5, y: 16, scale: _scale };
}

function minigame_mouse_x() {
    var _mx = device_mouse_x_to_gui(0);
    if (!opening_tutorial_is_active()) return _mx;
    var _r = opening_tutorial_rect();
    return (_mx - _r.x) / _r.scale;
}

function minigame_mouse_y() {
    var _my = device_mouse_y_to_gui(0);
    if (!opening_tutorial_is_active()) return _my;
    var _r = opening_tutorial_rect();
    return (_my - _r.y) / _r.scale;
}

function opening_tutorial_start(_speaker, _game) {
    opening_tutorial_reset();
    var _s = global.opening_tutorial;
    _s.active = true;
    _s.speaker = _speaker;

    // The opening scene ambulance loop should end as soon as practice begins.
    if (variable_global_exists("intro_ambulance") && global.intro_ambulance != -1) {
        audio_stop_sound(global.intro_ambulance);
        global.intro_ambulance = -1;
    }

    opening_tutorial_begin_stage(_game);
}

function opening_tutorial_begin_stage(_game) {
    var _s = global.opening_tutorial;
    var _keys = ["tina_practice_breath", "tina_practice_gauze", "tina_practice_cpr", "tina_practice_tourniquet"];
    // Keep Tina in place and the full instruction visible while input belongs to practice.
    _game.dialogue_chain_owner = _s.speaker;
    _game.start_dialogue(_s.speaker, _keys[_s.stage], 0, 0, true);
    _game.dialogue_chain_owner = noone;
    _game.dialogue_reveal_count = string_length(_game.dialogue_entry.body);
    _game.dialogue_stage = "HOLD";
    _game.dialogue_portrait_anim = 1;
    _s.passed_wait = 0;
    switch (_s.stage) {
        case 0: box_breath_start(true); break;
        case 1: gauze_minigame_start(noone, true); break;
        case 2: cpr_minigame_start(noone, true); break;
        case 3: tourniquet_minigame_start(noone, true); break;
    }
}

function opening_tutorial_stage_passed() {
    switch (global.opening_tutorial.stage) {
        case 0: return global.box_breath.practice_hits >= TUTORIAL_BREATH_HITS;
        case 1: return global.gauze_minigame.phase == "RESULT" && global.gauze_minigame.success;
        case 2: return global.cpr_minigame.phase == "RESULT" && global.cpr_minigame.success;
        case 3: return global.tourniquet_minigame.phase == "RESULT" && !global.tourniquet_minigame.failed;
    }
    return false;
}

function opening_tutorial_close_stage() {
    switch (global.opening_tutorial.stage) {
        case 0: box_breath_close(); break;
        case 1: gauze_minigame_close(); break;
        case 2: cpr_minigame_close(); break;
        case 3: tourniquet_minigame_cancel(); break;
    }
}

function opening_tutorial_step(_seconds, _game) {
    var _s = global.opening_tutorial;
    if (!opening_tutorial_stage_passed()) {
        switch (_s.stage) {
            case 0: box_breath_step(_seconds); break;
            case 1: gauze_minigame_step(_seconds); break;
            case 2: cpr_minigame_step(_seconds); break;
            case 3: tourniquet_minigame_step(_seconds); break;
        }
    }
    if (!opening_tutorial_stage_passed()) return;
    _s.passed_wait += max(0, _seconds);
    if (_s.passed_wait < 0.8) return;

    opening_tutorial_close_stage();
    _game.dialogue_close_and_callback(DialogueResult.AUTO_CLOSE);
    _s.stage++;
    if (_s.stage < 4) {
        opening_tutorial_begin_stage(_game);
        return;
    }
    _s.active = false;
    _s.completed = true;
    _game.dialogue_chain_owner = _s.speaker;
    _s.speaker.call_dialogue("tina_intro_remember", 0.04, 2.5);
    _game.dialogue_chain_owner = noone;
}

function opening_tutorial_draw() {
    var _r = opening_tutorial_rect();
    var _old_matrix = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_build(_r.x, _r.y, 0, 0, 0, 0, _r.scale, _r.scale, 1));
    tourniquet_minigame_draw();
    cpr_minigame_draw();
    gauze_minigame_draw();
    box_breath_draw();
    if (opening_tutorial_stage_passed()) {
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(make_color_rgb(130, 230, 145));
        draw_text(TUTORIAL_CANVAS_WIDTH * 0.5, 8, "Practice complete");
        draw_set_color(c_white);
        draw_set_halign(fa_left);
    }
    matrix_set(matrix_world, _old_matrix);
}
