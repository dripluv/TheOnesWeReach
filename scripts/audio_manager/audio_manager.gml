/// Russel's audio manager please dont touch cus my he

#region SETTINGS

// BMG
#macro AUDIO_BASS_CALM        1.5   // bass at 0 stress
#macro AUDIO_BASS_STRESSED    2.40   // bass at max stress
#macro AUDIO_PULSE_NORMAL     1.4   // ticking while exploring
#macro AUDIO_PULSE_TENSE      2.70   // ticking in the minigame
#macro AUDIO_PULSE_STRESS_BOOST 3.0
#macro AUDIO_PULSE_STRESS_CURVE 1.6
#macro AUDIO_SFX_LAYER        1.7   
#macro AUDIO_MUSIC_FADE       2.5    

// infrasound
#macro AUDIO_INFRA_START      1.70   // 40% stress
#macro AUDIO_INFRA_MAX        2.00   // 100% stress
#macro AUDIO_INFRA_FADE       4.0    

// cutscene
#macro AUDIO_BREAKDOWN_MUSIC  1.25   
#macro AUDIO_BREAKDOWN_INFRA  2.00  

// footsteps
#macro AUDIO_FOOTSTEP_VOLUME  1.8
#macro AUDIO_FOOTSTEP_PITCH   2.15   
#macro AUDIO_FOOTSTEP_GRACE   0.1

// ---- Random ambience ----
#macro AUDIO_AMBIENCE_MIN_GAP 10   
#macro AUDIO_AMBIENCE_MAX_GAP 30   
#macro AUDIO_AMBIENCE_FIRST   3     
#macro AUDIO_AMBIENCE_PAN     0.8    


function audio_ambience_pool() {
    return [
        { sound: snd_amb_treefall,   volume: 1.60, weight: 2 },
        { sound: snd_amb_rocksfall,  volume: 0.85, weight: 2 },
        { sound: snd_amb_ambulance,  volume: 0.60, weight: 1 },
        { sound: snd_amb_water_drip, volume: 1.50, weight: 2 },
        { sound: snd_amb_electric,   volume: 0.85, weight: 3 }
    ];
}
#endregion

#region Setup
function audio_init() {
    if (!variable_global_exists("audio_volume_master"))   global.audio_volume_master = 1;
    if (!variable_global_exists("audio_volume_music"))    global.audio_volume_music = 1;
    if (!variable_global_exists("audio_volume_ambience")) global.audio_volume_ambience = 1;
    if (!variable_global_exists("audio_volume_sfx"))      global.audio_volume_sfx = 1;

    // obj_game is recreated on room change sounds keep playing, so only start once
    if (variable_global_exists("audio") && is_struct(global.audio)) return;

    global.audio = {
        stems: [
            { name: "bass",  sound: snd_bgm_bass,  inst: -1, gain: 0 },
            { name: "pulse", sound: snd_bgm_pulse, inst: -1, gain: 0 },
            { name: "sfx",   sound: snd_bgm_sfx,   inst: -1, gain: 0 }
        ],
        infra_inst: -1,
        infra_gain: 0,
        step_inst: -1,
        step_idle: 0,
        amb_timer: AUDIO_AMBIENCE_FIRST,
        amb_last: -1,
        amb_emitter: audio_emitter_create(),
        sync_timer: 0
    };

   
    var _stems = global.audio.stems;
    for (var _i = 0; _i < array_length(_stems); ++_i) {
        _stems[_i].inst = audio_play_sound(_stems[_i].sound, 10, true, 0);
    }
    global.audio.infra_inst = audio_play_sound(snd_infrasound, 9, true, 0);
}
#endregion

#region Per-step update
function audio_update(_seconds) {
    if (!variable_global_exists("audio") || !is_struct(global.audio)) return;
    var _a = global.audio;
    var _master = global.audio_volume_master;
    var _breakdown = breakdown_is_active();
    var _stress = clamp(stress_get_percent(), 0, 1);

    // tense
    var _tense = tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active()
        || (dialogue_is_active() && global.dialogue_manager.dialogue_stage == "CHOICES");

    // stems
    var _music_mult = _master * global.audio_volume_music * (_breakdown ? AUDIO_BREAKDOWN_MUSIC : 1);
    var _music_step = _seconds / max(0.01, AUDIO_MUSIC_FADE);
    for (var _i = 0; _i < array_length(_a.stems); ++_i) {
        var _stem = _a.stems[_i];
        var _target = 0;
        switch (_stem.name) {
            case "bass":  _target = lerp(AUDIO_BASS_CALM, AUDIO_BASS_STRESSED, _stress); break;
            case "pulse": _target = (_tense ? AUDIO_PULSE_TENSE : AUDIO_PULSE_NORMAL)
                * lerp(1, AUDIO_PULSE_STRESS_BOOST, power(stress_effect_amount(0), AUDIO_PULSE_STRESS_CURVE)); break;
            case "sfx":   _target = AUDIO_SFX_LAYER; break;
        }
        _stem.gain = audio_approach(_stem.gain, _target, _music_step);
        if (audio_is_playing(_stem.inst)) audio_sound_gain(_stem.inst, _stem.gain * _music_mult, 0);
    }
    audio_keep_stems_synced(_seconds);

    // infrasound
    var _infra_target = _breakdown ? AUDIO_BREAKDOWN_INFRA : stress_effect_amount(AUDIO_INFRA_START) * AUDIO_INFRA_MAX;
    _a.infra_gain = audio_approach(_a.infra_gain, _infra_target, _seconds / max(0.01, AUDIO_INFRA_FADE));
    if (audio_is_playing(_a.infra_inst)) {
        audio_sound_gain(_a.infra_inst, _a.infra_gain * _master * global.audio_volume_music, 0);
    }

    audio_update_footsteps(_seconds, _breakdown);
    audio_update_ambience(_seconds);
}

// fading
function audio_approach(_value, _target, _amount) {
    if (_value < _target) return min(_target, _value + _amount);
    return max(_target, _value - _amount);
}

// failsafe that i only kind of understand
function audio_keep_stems_synced(_seconds) {
    var _a = global.audio;
    _a.sync_timer += _seconds;
    if (_a.sync_timer < 1) return;
    _a.sync_timer = 0;
    var _lead = _a.stems[0].inst;
    if (!audio_is_playing(_lead)) return;
    var _pos = audio_sound_get_track_position(_lead);
    for (var _i = 1; _i < array_length(_a.stems); ++_i) {
        var _inst = _a.stems[_i].inst;
        if (audio_is_playing(_inst) && abs(audio_sound_get_track_position(_inst) - _pos) > 0.04) {
            audio_sound_set_track_position(_inst, _pos);
        }
    }
}

function audio_update_footsteps(_seconds, _breakdown) {
    var _a = global.audio;
    var _player = instance_find(obj_player, 0);
    var _walking = _player != noone && _player.is_moving && !_breakdown;

    if (_walking) {
        _a.step_idle = 0;
        if (_a.step_inst == -1 || !audio_exists(_a.step_inst)) {
            _a.step_inst = audio_play_sound(snd_footsteps, 5, true, 0);
        } else if (audio_is_paused(_a.step_inst)) {
            audio_resume_sound(_a.step_inst);
        }
        // walk speed adjustment for stress
        audio_sound_pitch(_a.step_inst, AUDIO_FOOTSTEP_PITCH * stress_move_multiplier());
        audio_sound_gain(_a.step_inst, AUDIO_FOOTSTEP_VOLUME * global.audio_volume_master * global.audio_volume_sfx, 0);
    } else if (_a.step_inst != -1 && audio_exists(_a.step_inst) && !audio_is_paused(_a.step_inst)) {
        _a.step_idle += _seconds;
        if (_a.step_idle >= AUDIO_FOOTSTEP_GRACE) {
            audio_pause_sound(_a.step_inst);
            audio_sound_set_track_position(_a.step_inst, 0);
        }
    }
}

function audio_update_ambience(_seconds) {
    var _a = global.audio;
    _a.amb_timer -= _seconds;
    if (_a.amb_timer > 0) return;
    _a.amb_timer = random_range(AUDIO_AMBIENCE_MIN_GAP, AUDIO_AMBIENCE_MAX_GAP);

    var _pool = audio_ambience_pool();
    var _count = array_length(_pool);
    if (_count == 0) return;

    // weighted random pick
    var _total = 0;
    for (var _i = 0; _i < _count; ++_i) {
        if (_i != _a.amb_last || _count == 1) _total += _pool[_i].weight;
    }
    var _roll = random(_total);
    var _pick = 0;
    for (var _j = 0; _j < _count; ++_j) {
        if (_j == _a.amb_last && _count > 1) continue;
        _roll -= _pool[_j].weight;
        if (_roll <= 0) {
            _pick = _j;
            break;
        }
    }
    _a.amb_last = _pick;

    // aujdio placement shift
    audio_emitter_position(_a.amb_emitter, random_range(-AUDIO_AMBIENCE_PAN, AUDIO_AMBIENCE_PAN), 0, 1);
    var _vol = _pool[_pick].volume * random_range(0.85, 1.0)
        * global.audio_volume_master * global.audio_volume_ambience;
    audio_play_sound_on(_a.amb_emitter, _pool[_pick].sound, false, 3, _vol, 0, random_range(0.94, 1.06));
}
#endregion

#region Helpers for the rest of the game
// one-shot effect at the SFX volume
function audio_play_sfx(_sound, _volume = 1, _pitch = 1) {
    var _gain = _volume
        * (variable_global_exists("audio_volume_master") ? global.audio_volume_master : 1)
        * (variable_global_exists("audio_volume_sfx") ? global.audio_volume_sfx : 1);
    return audio_play_sound(_sound, 4, false, _gain, 0, _pitch);
}

// pick one ambient sound to play
function audio_play_ambience_now(_sound, _volume = 0.6) {
    if (!variable_global_exists("audio") || !is_struct(global.audio)) return -1;
    return audio_play_sound(_sound, 3, false, _volume * global.audio_volume_master * global.audio_volume_ambience);
}

// stop all
function audio_shutdown() {
    if (!variable_global_exists("audio") || !is_struct(global.audio)) return;
    var _a = global.audio;
    for (var _i = 0; _i < array_length(_a.stems); ++_i) audio_stop_sound(_a.stems[_i].inst);
    audio_stop_sound(_a.infra_inst);
    if (_a.step_inst != -1) audio_stop_sound(_a.step_inst);
    audio_emitter_free(_a.amb_emitter);
    global.audio = undefined;
}
#endregion
