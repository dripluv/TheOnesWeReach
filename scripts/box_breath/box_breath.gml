/// Box breathing practice. Each side takes four seconds.
#macro BOX_BREATH_WINDOW 0.25
#macro BOX_BREATH_REWARD 1
#macro BOX_BREATH_FORCED_REWARD 2
#macro BOX_BREATH_RIPPLE 0.7
#macro BOX_BREATH_IN_GAIN 6
#macro BOX_BREATH_OUT_GAIN 3

function box_breath_init() {
    if (!variable_global_exists("box_breath")) {
        global.box_breath = {
            active: false, forced: false, elapsed: 0, last_hit: -1, flash: 0, practice: false, practice_hits: 0,
            ripple: 0, ripple_node: -1, phase: -1, breath: -1,
            music: -1, paused_audio: []
        };
    }
}

function box_breath_is_active() {
    box_breath_init();
    return global.box_breath.active;
}

function box_breath_start(_practice = false, _forced = false) {
    box_breath_init();
    if (global.box_breath.active || (!_practice && dialogue_is_active()) || breakdown_is_active()
        || tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active()) return false;
    if (variable_global_exists("door_transitioning") && global.door_transitioning) return false;

    var _s = global.box_breath;
    _s.active = true;
    _s.forced = _forced;
    _s.practice = _practice;
    _s.practice_hits = 0;
    _s.elapsed = 0;
    _s.last_hit = -1;
    _s.flash = 0;
    _s.ripple = 0;
    _s.ripple_node = -1;
    _s.phase = -1;
    _s.breath = -1;
    _s.paused_audio = [];
    if (_practice && variable_global_exists("audio") && is_struct(global.audio)) {
        var _audio = global.audio;
        for (var _i = 0; _i < array_length(_audio.stems); ++_i) {
            var _inst = _audio.stems[_i].inst;
            if (audio_is_playing(_inst)) {
                audio_pause_sound(_inst);
                array_push(_s.paused_audio, _inst);
            }
        }
        if (audio_is_playing(_audio.infra_inst)) {
            audio_pause_sound(_audio.infra_inst);
            array_push(_s.paused_audio, _audio.infra_inst);
        }
        audio_emitter_gain(_audio.amb_emitter, 0, 0);
    }
    // Opening tutorial practice stays quiet. Regular breathing keeps the live game mix.
    _s.music = -1;
    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function box_breath_close() {
    var _s = global.box_breath;
    if (!_s.active) return;
    if (_s.music != -1) audio_stop_sound(_s.music);
    if (_s.breath != -1) audio_stop_sound(_s.breath);
    if (_s.practice) {
        if (variable_global_exists("audio") && is_struct(global.audio)) {
            var _audio = global.audio;
            for (var _i = 0; _i < array_length(_audio.stems); ++_i) {
                _audio.stems[_i].gain = 0;
                audio_sound_gain(_audio.stems[_i].inst, 0, 0);
            }
            _audio.infra_gain = 0;
            audio_sound_gain(_audio.infra_inst, 0, 0);
        }
        for (var _i = 0; _i < array_length(_s.paused_audio); ++_i) {
            if (audio_is_paused(_s.paused_audio[_i])) audio_resume_sound(_s.paused_audio[_i]);
        }
        if (variable_global_exists("audio") && is_struct(global.audio)) {
            audio_emitter_gain(global.audio.amb_emitter, 1, 0);
        }
    }
    _s.active = false;
    _s.forced = false;
    _s.music = -1;
    _s.breath = -1;
    _s.phase = -1;
    _s.paused_audio = [];
    global.inventory_input_consumed = true;
    stress_timer_reset();
}

function box_breath_press(_key) {
    var _s = global.box_breath;
    if (!_s.active) return false;
    var _beat = round(_s.elapsed) - 1;
    if (_beat < 0 || _beat <= _s.last_hit || _key != (_beat mod 4) + 1) return false;
    if (abs(_s.elapsed - (_beat + 1)) > BOX_BREATH_WINDOW + 0.00001) return false;
    _s.last_hit = _beat;
    _s.flash = 0.35;
    _s.ripple = BOX_BREATH_RIPPLE;
    _s.ripple_node = _beat mod 16;
    if (_s.practice) _s.practice_hits++;
    else stress_reduce(_s.forced ? BOX_BREATH_FORCED_REWARD : BOX_BREATH_REWARD, "box breathing");
    stress_timer_reset();
    return true;
}

function box_breath_phase(_elapsed) {
    return floor(max(0, _elapsed - 0.5) / 4) mod 4;
}

function box_breath_update_breath() {
    var _s = global.box_breath;
    if (_s.elapsed < 0.5) return;
    var _phase = box_breath_phase(_s.elapsed);
    if (_phase == _s.phase) return;
    _s.phase = _phase;
    if (_s.breath != -1) audio_stop_sound(_s.breath);
    _s.breath = -1;
    var _master = variable_global_exists("audio_volume_master") ? global.audio_volume_master : 1;
    var _sfx = variable_global_exists("audio_volume_sfx") ? global.audio_volume_sfx : 1;
    if (_phase == 0) _s.breath = audio_play_sound(snd_breathe_in, 11, false, BOX_BREATH_IN_GAIN * _master * _sfx);
    else if (_phase == 2) _s.breath = audio_play_sound(snd_breathe_out, 11, false, BOX_BREATH_OUT_GAIN * _master * _sfx);
}

function box_breath_step(_seconds) {
    var _s = global.box_breath;
    if (!_s.active) return;
    global.inventory_input_consumed = true;
    if (!_s.practice && !_s.forced && keyboard_check_pressed(vk_escape)) {
        box_breath_close();
        return;
    }
    _s.elapsed += max(0, _seconds);
    _s.flash = max(0, _s.flash - max(0, _seconds));
    _s.ripple = max(0, _s.ripple - max(0, _seconds));
    box_breath_update_breath();
    for (var _key = 1; _key <= 4; ++_key) {
        if (keyboard_check_pressed(ord("0") + _key)) box_breath_press(_key);
    }
    if (_s.forced && stress_get() <= STRESS_BREAKDOWN_BREATHE_TO) {
        box_breath_close();
        ui_show_toast("You steady yourself.");
        return;
    }
    if (_s.music != -1 && audio_is_playing(_s.music)) {
        var _master = variable_global_exists("audio_volume_master") ? global.audio_volume_master : 1;
        var _music = variable_global_exists("audio_volume_music") ? global.audio_volume_music : 1;
        audio_sound_gain(_s.music, 0.55 * _master * _music, 0);
    }
}

function box_breath_perimeter_point(_u, _x1, _y1, _x2, _y2) {
    var _side = floor(_u / 4) mod 4;
    var _pos = (_u mod 4) / 4;
    switch (_side) {
        case 0: return { x: lerp(_x1, _x2, _pos), y: _y1 };
        case 1: return { x: _x2, y: lerp(_y1, _y2, _pos) };
        case 2: return { x: lerp(_x2, _x1, _pos), y: _y2 };
    }
    return { x: _x1, y: lerp(_y2, _y1, _pos) };
}

function box_breath_draw() {
    if (!box_breath_is_active()) {
        if (!dialogue_is_active() && !breakdown_is_active()
            && !tourniquet_minigame_is_active() && !cpr_minigame_is_active() && !gauze_minigame_is_active()) {
            draw_set_color(c_white);
            draw_set_alpha(0.75);
            draw_text(16, 70, "B: breathe");
            draw_set_alpha(1);
        }
        return;
    }

    var _s = global.box_breath;
    var _gw = minigame_gui_width();
    var _gh = minigame_gui_height();
    var _size = min(600, _gw - 32, _gh - 32);
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;
    var _left = _cx - _size * 0.5;
    var _top = _cy - _size * 0.5;
    var _right = _cx + _size * 0.5;
    var _bottom = _cy + _size * 0.5;
    var _pad = _size * 0.18;
    var _x1 = _left + _pad;
    var _x2 = _right - _pad;
    var _y1 = _top + _pad;
    var _y2 = _bottom - _pad;
    var _radius = max(12, _size * 0.034);
    var _line = make_color_rgb(180, 151, 195);
    var _dark = make_color_rgb(58, 47, 66);
    var _phase = box_breath_phase(_s.elapsed);
    var _labels = ["BREATHE IN", "HOLD", "BREATHE OUT", "HOLD"];
    var _old_font = draw_get_font();
    draw_set_font(-1);

    draw_set_alpha(0.72);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(247, 245, 248));
    draw_roundrect(_left, _top, _right, _bottom, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_dark);
    draw_text(_cx, _bottom - _size * 0.055, _s.practice ? "Match the number the dot reaches"
        : (_s.forced ? "You need to calm down. Press 1-4 to match the number the dot reaches" : "Press 1-4 to match the number the dot reaches   |   ESC: exit"));

    draw_set_color(_line);
    draw_line_width(_x1, _y1, _x2, _y1, 5);
    draw_line_width(_x2, _y1, _x2, _y2, 5);
    draw_line_width(_x2, _y2, _x1, _y2, 5);
    draw_line_width(_x1, _y2, _x1, _y1, 5);

    var _target_beat = max(1, ceil(_s.elapsed - BOX_BREATH_WINDOW));
    var _next = (_target_beat - 1) mod 16;
    var _green = make_color_rgb(73, 151, 111);
    var _hit = _s.last_hit == _target_beat - 1;
    for (var _i = 0; _i < 16; ++_i) {
        var _p = box_breath_perimeter_point(_i + 0.5, _x1, _y1, _x2, _y2);
        draw_set_color(_i == _next ? (_hit ? _green : make_color_rgb(150, 113, 172)) : make_color_rgb(221, 200, 231));
        draw_circle(_p.x, _p.y, _radius, false);
    }
    if (_s.ripple > 0 && _s.ripple_node != -1) {
        var _rp = box_breath_perimeter_point(_s.ripple_node + 0.5, _x1, _y1, _x2, _y2);
        var _prog = 1 - _s.ripple / BOX_BREATH_RIPPLE;
        var _rr = _radius * (1 + _prog * 3.5);
        draw_set_color(_green);
        draw_set_alpha((1 - _prog) * 0.25);
        draw_circle(_rp.x, _rp.y, _rr, false);
        draw_set_alpha((1 - _prog) * 0.9);
        draw_circle(_rp.x, _rp.y, _rr, true);
        draw_circle(_rp.x, _rp.y, _rr - 1, true);
        draw_circle(_rp.x, _rp.y, _rr - 2, true);
        draw_set_alpha(1);
    }
    var _dot = box_breath_perimeter_point(max(0, _s.elapsed - 0.5) mod 16, _x1, _y1, _x2, _y2);
    draw_set_color(c_white);
    draw_circle(_dot.x, _dot.y, _radius * 0.62, false);
    draw_set_color(_s.flash > 0 ? _green : make_color_rgb(110, 70, 140));
    draw_circle(_dot.x, _dot.y, _radius * 0.46, false);
    for (var _i = 0; _i < 16; ++_i) {
        var _p = box_breath_perimeter_point(_i + 0.5, _x1, _y1, _x2, _y2);
        draw_set_color(_i == _next ? c_white : _dark);
        draw_text(_p.x, _p.y, string((_i mod 4) + 1));
    }
    draw_set_color(_dark);
    var _sprite = _phase < 2 ? BreathIn : BreathOut;
    var _sprite_scale = max(1, floor(_size * 0.24 / max(sprite_get_width(_sprite), sprite_get_height(_sprite))));
    var _sprite_x = _cx - sprite_get_width(_sprite) * _sprite_scale * 0.5 + sprite_get_xoffset(_sprite) * _sprite_scale;
    var _sprite_y = _cy - sprite_get_height(_sprite) * _sprite_scale * 0.5 + sprite_get_yoffset(_sprite) * _sprite_scale;
    var _old_filter = gpu_get_texfilter();
    gpu_set_texfilter(false);
    draw_sprite_ext(_sprite, 0, _sprite_x, _sprite_y, _sprite_scale, _sprite_scale, 0, c_white, 1);
    gpu_set_texfilter(_old_filter);
    draw_set_color(_dark);
    draw_text_transformed(_cx, _cy + _size * 0.16, _labels[_phase], 1.4, 1.4, 0);
    draw_set_color(_s.flash > 0 ? make_color_rgb(73, 151, 111) : _dark);
    draw_text(_cx, _cy + _size * 0.27, _s.practice ? "Practice: " + string(_s.practice_hits) + "/" + string(TUTORIAL_BREATH_HITS) : "Stress: " + string(ceil(stress_get())) + (_s.forced ? " / " + string(STRESS_BREAKDOWN_BREATHE_TO) : ""));
    draw_set_font(_old_font);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}
