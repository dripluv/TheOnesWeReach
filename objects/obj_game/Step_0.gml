if (global.toast_time > 0) {
    global.toast_time = max(0, global.toast_time - delta_time / 1000000);
}

global.inventory_input_consumed = false;

// To-do clipboard tab (click / Tab key) and its slide animation.
todo_update(delta_time / 1000000);

// All game audio (music mix follows stress / tension, footsteps, ambience).
audio_update(delta_time / 1000000);
fog_update();

if (!variable_global_exists("intro_done") || !global.intro_done) {
    var _intro_tina = instance_find(obj_tina_blackwell, 0);
    if (_intro_tina != noone && !dialogue_active) {
        global.intro_done = true;
        global.intro_playing = true;
        global.intro_stage = 0;
        global.intro_wait = 2;
        audio_shutdown();
        global.intro_ambulance = audio_play_sound(snd_amb_ambulance, 3, true, 0.5 * global.audio_volume_master * global.audio_volume_ambience);
        _intro_tina.call_dialogue("tina_intro", 0.04, 1.5);
    }
}
if (variable_global_exists("intro_playing") && global.intro_playing && !dialogue_active) {
    var _intro_speaker = instance_find(obj_tina_blackwell, 0);
    if (global.intro_stage == 0 && _intro_speaker != noone) {
        global.intro_stage = 1;
        _intro_speaker.call_dialogue("tina_intro_remember", 0.04, 2.5);
    } else if (global.intro_stage <= 1) {
        global.intro_stage = 2;
        global.intro_wait = 2;
    } else {
        global.intro_wait -= delta_time / 1000000;
        if (global.intro_wait <= 0) {
            global.intro_playing = false;
            audio_init();
            if (global.intro_ambulance != -1) {
                audio_sound_gain(global.intro_ambulance, 0, 1500);
                call_later(1.5, time_source_units_seconds, function() { audio_stop_sound(global.intro_ambulance); });
            }
            todo_add("talk_to_tina", "Talk to Tina to see how to help");
        }
    }
}

if (global.stress_flash_time > 0) {
    global.stress_flash_time = max(0, global.stress_flash_time - delta_time / 1000000);
}

// Idle timer: frozen while dialogue text is typing/holding (player can't act yet),
// but runs while choices are on screen to push the player to decide.
stress_timer_update(delta_time / 1000000,
    (dialogue_active && (dialogue_stage == "TYPING" || dialogue_stage == "HOLD"))
    || tourniquet_minigame_is_active()
    || cpr_minigame_is_active()
    || gauze_minigame_is_active()
    || box_breath_is_active()
    || breakdown_is_active());

// Each rescue clock survives room changes; CPR pauses only its own patient.
patient_treatment_update(delta_time / 1000000);

// Stress maxed out -> breakdown cutscene (cuts off dialogue, freezes the player).
breakdown_update(delta_time / 1000000);
if (breakdown_is_active()) {
    if (box_breath_is_active()) box_breath_close();
    dialogue_input_consumed = true;
    exit;
}

if (tourniquet_minigame_is_active()) {
    dialogue_input_consumed = true;
    tourniquet_minigame_step(delta_time / 1000000);
    exit;
}

if (cpr_minigame_is_active()) {
    dialogue_input_consumed = true;
    cpr_minigame_step(delta_time / 1000000);
    exit;
}

if (gauze_minigame_is_active()) {
    dialogue_input_consumed = true;
    gauze_minigame_step(delta_time / 1000000);
    exit;
}

if (!dialogue_active && keyboard_check_pressed(ord("B")) && !box_breath_is_active()) {
    box_breath_start();
}
if (box_breath_is_active()) {
    dialogue_input_consumed = true;
    box_breath_step(delta_time / 1000000);
    exit;
}

dialogue_input_consumed = false;
if (!dialogue_active) exit;

// Escape is an out-of-band action at every stage, including long responses.
if (keyboard_check_pressed(vk_escape)) {
    dialogue_input_consumed = true;
    audio_play_sfx(snd_ui_click);
    dialogue_close_and_callback(DialogueResult.CANCEL);
    exit;
}

var _seconds = delta_time / 1000000;

if (dialogue_portrait_anim < 1) {
    dialogue_portrait_anim = min(1, dialogue_portrait_anim + _seconds / max(0.01, dialogue_portrait_duration));
}

switch (dialogue_stage) {
    case "TYPING":
        if (dialogue_typing_sound == -1 || !audio_is_playing(dialogue_typing_sound)) {
            dialogue_typing_sound = audio_play_sound(snd_typing, 3, true, 0.5 * global.audio_volume_master * global.audio_volume_sfx);
            audio_sound_set_track_position(dialogue_typing_sound, random(6));
        }
        var _length = string_length(dialogue_entry.body);
        if (dialogue_character_seconds <= 0) {
            dialogue_reveal_count = _length;
        } else {
            dialogue_character_elapsed += _seconds;
            while (dialogue_character_elapsed >= dialogue_character_seconds && dialogue_reveal_count < _length) {
                dialogue_character_elapsed -= dialogue_character_seconds;
                ++dialogue_reveal_count;
            }
        }

        if (dialogue_reveal_count >= _length) {
            dialogue_reveal_count = _length;
            dialogue_hold_elapsed = 0;
            dialogue_stage = "HOLD";
            if (dialogue_typing_sound != -1) audio_stop_sound(dialogue_typing_sound);
        }
        break;

    case "HOLD":
        dialogue_hold_elapsed += _seconds;
        if (dialogue_hold_elapsed >= dialogue_hold_seconds) {
            if (array_length(dialogue_options) > 0) {
                dialogue_selected_option = 0;
                dialogue_stage = "CHOICES";
            } else {
                dialogue_close_and_callback(DialogueResult.AUTO_CLOSE);
                exit;
            }
        }
        break;

    case "CHOICES":
        var _count = array_length(dialogue_options);
        if (_count <= 0) {
            dialogue_close_and_callback(DialogueResult.AUTO_CLOSE);
            exit;
        }

        var _move = 0;
        if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) _move = -1;
        if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) _move = 1;
        if (_move != 0) {
            var _candidate = dialogue_selected_option;
            for (var _skip = 0; _skip < _count; ++_skip) {
                _candidate = (_candidate + _move + _count) mod _count;
                if (!dialogue_options[_candidate].disabled) {
                    dialogue_selected_option = _candidate;
                    break;
                }
            }
        }
        // Mouse: hovering an option selects it, left click chooses it.
        // (Rects are filled in by Draw GUI, so they're empty on the first frame.)
        var _gui_mx = device_mouse_x_to_gui(0);
        var _gui_my = device_mouse_y_to_gui(0);
        dialogue_hover_option = -1;
        // Ignore the mouse while it's over the to-do tab/clipboard.
        if (!todo_mouse_over_ui()) for (var _r = 0; _r < min(_count, array_length(dialogue_option_rects)); ++_r) {
            var _rect = dialogue_option_rects[_r];
            if (_gui_mx >= _rect[0] && _gui_mx <= _rect[2] && _gui_my >= _rect[1] && _gui_my <= _rect[3]) {
                dialogue_hover_option = _r;
                break;
            }
        }
        if (dialogue_hover_option != -1 && !dialogue_options[dialogue_hover_option].disabled) {
            dialogue_selected_option = dialogue_hover_option;
        }

        var _confirm = keyboard_check_pressed(ord("E")) || keyboard_check_pressed(vk_enter);
        if (mouse_check_button_pressed(mb_left) && dialogue_hover_option != -1) {
            dialogue_selected_option = dialogue_hover_option;
            _confirm = true;
        }

        if (_confirm) {
            var _choice = dialogue_options[dialogue_selected_option];
            if (_choice.disabled) {
                dialogue_input_consumed = true;
                ui_show_toast(_choice.disabled_message);
                exit;
            }
            var _result = _choice.closes_conversation
                ? DialogueResult.ACTION_CLOSE
                : dialogue_selected_option;
            dialogue_input_consumed = true;
            audio_play_sfx(snd_ui_click);
            stress_timer_reset(); // making a choice counts as an action
            dialogue_apply_choice_stress(dialogue_key, dialogue_selected_option, _choice);
            dialogue_close_and_callback(_result, _choice.treatment);
            exit;
        }
        break;
}
