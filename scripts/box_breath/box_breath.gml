/// Box breathing practice. Each side takes four seconds.
#macro BOX_BREATH_WINDOW 0.25
#macro BOX_BREATH_REWARD 1

function box_breath_init() {
    if (!variable_global_exists("box_breath")) {
        global.box_breath = {
            active: false, elapsed: 0, last_hit: -1, flash: 0,
            music: -1, paused_audio: []
        };
    }
}

function box_breath_is_active() {
    box_breath_init();
    return global.box_breath.active;
}

function box_breath_start() {
    box_breath_init();
    if (global.box_breath.active || dialogue_is_active() || breakdown_is_active()
        || tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active()) return false;
    if (variable_global_exists("door_transitioning") && global.door_transitioning) return false;

    var _s = global.box_breath;
    _s.active = true;
    _s.elapsed = 0;
    _s.last_hit = -1;
    _s.flash = 0;
    _s.paused_audio = [];
    if (variable_global_exists("audio") && is_struct(global.audio)) {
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
    var _master = variable_global_exists("audio_volume_master") ? global.audio_volume_master : 1;
    var _music = variable_global_exists("audio_volume_music") ? global.audio_volume_music : 1;
    _s.music = audio_play_sound(snd_box_breath, 10, true, 0.55 * _master * _music);
    global.inventory_input_consumed = true;
    stress_timer_reset();
    return true;
}

function box_breath_close() {
    var _s = global.box_breath;
    if (!_s.active) return;
    if (_s.music != -1) audio_stop_sound(_s.music);
    for (var _i = 0; _i < array_length(_s.paused_audio); ++_i) {
        if (audio_is_paused(_s.paused_audio[_i])) audio_resume_sound(_s.paused_audio[_i]);
    }
    if (variable_global_exists("audio") && is_struct(global.audio)) {
        audio_emitter_gain(global.audio.amb_emitter, 1, 0);
    }
    _s.active = false;
    _s.music = -1;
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
    stress_reduce(BOX_BREATH_REWARD, "box breathing");
    stress_timer_reset();
    return true;
}

function box_breath_step(_seconds) {
    var _s = global.box_breath;
    if (!_s.active) return;
    global.inventory_input_consumed = true;
    if (keyboard_check_pressed(vk_escape)) {
        box_breath_close();
        return;
    }
    _s.elapsed += max(0, _seconds);
    _s.flash = max(0, _s.flash - max(0, _seconds));
    for (var _key = 1; _key <= 4; ++_key) {
        if (keyboard_check_pressed(ord("0") + _key)) box_breath_press(_key);
    }
    if (_s.music != -1 && audio_is_playing(_s.music)) {
        var _master = variable_global_exists("audio_volume_master") ? global.audio_volume_master : 1;
        var _music = variable_global_exists("audio_volume_music") ? global.audio_volume_music : 1;
        audio_sound_gain(_s.music, 0.55 * _master * _music, 0);
    }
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
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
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
    var _phase = floor(max(0, _s.elapsed - BOX_BREATH_WINDOW) / 4) mod 4;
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
    draw_text(_cx, _bottom - _size * 0.055, "Press 1-4 as the ring closes   |   ESC: exit");

    draw_set_color(_line);
    draw_line_width(_x1, _y1, _x2, _y1, 5);
    draw_line_width(_x2, _y1, _x2, _y2, 5);
    draw_line_width(_x2, _y2, _x1, _y2, 5);
    draw_line_width(_x1, _y2, _x1, _y1, 5);

    var _target_beat = max(1, ceil(_s.elapsed - BOX_BREATH_WINDOW));
    var _next = (_target_beat - 1) mod 16;
    for (var _i = 0; _i < 16; ++_i) {
        var _side = _i div 4;
        var _pos = ((_i mod 4) + 0.5) / 4;
        var _x = _x1;
        var _y = _y1;
        switch (_side) {
            case 0: _x = lerp(_x1, _x2, _pos); break;
            case 1: _x = _x2; _y = lerp(_y1, _y2, _pos); break;
            case 2: _x = lerp(_x2, _x1, _pos); _y = _y2; break;
            case 3: _y = lerp(_y2, _y1, _pos); break;
        }
        var _current = _i == _next;
        if (_current) {
            var _approach = clamp(_target_beat - _s.elapsed, 0, 1);
            var _ring_radius = _radius * (1.15 + 1.3 * _approach);
            draw_set_alpha(0.8);
            draw_set_color(_s.last_hit == _target_beat - 1 ? make_color_rgb(73, 151, 111) : make_color_rgb(144, 105, 168));
            draw_circle(_x, _y, _ring_radius, true);
            draw_circle(_x, _y, _ring_radius + 1, true);
            draw_set_alpha(1);
        }
        draw_set_color(_current ? (_s.last_hit == _target_beat - 1 ? make_color_rgb(73, 151, 111) : make_color_rgb(150, 113, 172)) : make_color_rgb(221, 200, 231));
        draw_circle(_x, _y, _radius, false);
        draw_set_color(_current ? c_white : _dark);
        draw_text(_x, _y, string((_i mod 4) + 1));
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
    draw_text(_cx, _cy + _size * 0.21, "4 seconds");
    draw_set_color(_s.flash > 0 ? make_color_rgb(73, 151, 111) : _dark);
    draw_text(_cx, _cy + _size * 0.27, "Stress: " + string(ceil(stress_get())));
    draw_set_font(_old_font);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}
