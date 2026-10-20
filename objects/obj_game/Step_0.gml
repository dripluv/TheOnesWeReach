if (global.toast_time > 0) {
    global.toast_time = max(0, global.toast_time - delta_time / 1000000);
}

global.inventory_input_consumed = false;

if (global.stress_flash_time > 0) {
    global.stress_flash_time = max(0, global.stress_flash_time - delta_time / 1000000);
}

// Idle timer: frozen while dialogue text is typing/holding (player can't act yet),
// but runs while choices are on screen to push the player to decide.
stress_timer_update(delta_time / 1000000,
    (dialogue_active && (dialogue_stage == "TYPING" || dialogue_stage == "HOLD"))
    || tourniquet_minigame_is_active());

if (tourniquet_minigame_is_active()) {
    dialogue_input_consumed = true;
    tourniquet_minigame_step(delta_time / 1000000);
    exit;
}

dialogue_input_consumed = false;
if (!dialogue_active) exit;

// Escape is an out-of-band action at every stage, including long responses.
if (keyboard_check_pressed(vk_escape)) {
    dialogue_input_consumed = true;
    dialogue_close_and_callback(DialogueResult.CANCEL);
    exit;
}

var _seconds = delta_time / 1000000;

if (dialogue_portrait_anim < 1) {
    dialogue_portrait_anim = min(1, dialogue_portrait_anim + _seconds / max(0.01, dialogue_portrait_duration));
}

switch (dialogue_stage) {
    case "TYPING":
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
        if (keyboard_check_pressed(ord("E")) || keyboard_check_pressed(vk_enter)) {
            var _choice = dialogue_options[dialogue_selected_option];
            if (_choice.disabled) {
                dialogue_input_consumed = true;
                ui_show_toast("You need a tourniquet first");
                exit;
            }
            var _result = _choice.closes_conversation
                ? DialogueResult.ACTION_CLOSE
                : dialogue_selected_option;
            if (_choice.treatment_action) _result = DialogueResult.TOURNIQUET;
            dialogue_input_consumed = true;
            stress_timer_reset(); // making a choice counts as an action
            dialogue_apply_choice_stress(dialogue_key, dialogue_selected_option, _choice);
            dialogue_close_and_callback(_result);
            exit;
        }
        break;
}
