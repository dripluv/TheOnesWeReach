global.toast_text = "";
global.toast_time = 0;
global.dialogue_manager = id;
global.dialogue_texts = DialogueDatabase_Create();

dialogue_active = false;
dialogue_stage = "CLOSED";
dialogue_owner = noone;
dialogue_key = "";
dialogue_entry = undefined;
dialogue_options = [];
dialogue_selected_option = 0;
dialogue_reveal_count = 0;
dialogue_character_elapsed = 0;
dialogue_character_seconds = 0.04;
dialogue_hold_elapsed = 0;
dialogue_hold_seconds = 0;
dialogue_input_consumed = false;

dialogue_close_and_callback = function(_choice_index) {
    var _owner = dialogue_owner;
    var _key = dialogue_key;

    dialogue_active = false;
    dialogue_stage = "CLOSED";
    dialogue_owner = noone;
    dialogue_key = "";
    dialogue_entry = undefined;
    dialogue_options = [];
    dialogue_selected_option = 0;
    dialogue_reveal_count = 0;
    dialogue_character_elapsed = 0;
    dialogue_hold_elapsed = 0;

    if (instance_exists(_owner) && is_callable(_owner.dialogue_result)) {
        _owner.dialogue_result(_key, _choice_index);
    }
};

start_dialogue = function(_owner, _key, _popup_speed, _waiting_time) {
    if (dialogue_active) {
        show_debug_message("DIALOGUE ERROR: another dialogue is already active.");
        return false;
    }
    if (!instance_exists(_owner)) {
        show_debug_message("DIALOGUE ERROR: dialogue owner does not exist.");
        return false;
    }
    if (!is_string(_key) || !variable_struct_exists(global.dialogue_texts, _key)) {
        show_debug_message("DIALOGUE ERROR: unknown dialogue key '" + string(_key) + "'.");
        return false;
    }

    var _entry = variable_struct_get(global.dialogue_texts, _key);
    var _raw_options = [_entry.option_1, _entry.option_2, _entry.option_3];
    var _options = [];
    var _found_empty = false;
    for (var _i = 0; _i < 3; ++_i) {
        var _option = _raw_options[_i];
        if (is_undefined(_option)) {
            _found_empty = true;
        } else {
            if (_found_empty) {
                show_debug_message("DIALOGUE ERROR: options must be filled in order for '" + _key + "'.");
                return false;
            }
            array_push(_options, string(_option));
        }
    }

    dialogue_owner = _owner;
    dialogue_key = _key;
    dialogue_entry = _entry;
    dialogue_options = _options;
    dialogue_selected_option = 0;
    dialogue_reveal_count = 0;
    dialogue_character_elapsed = 0;
    dialogue_character_seconds = max(0, real(_popup_speed));
    dialogue_hold_elapsed = 0;
    dialogue_hold_seconds = max(0, real(_waiting_time));
    dialogue_active = true;
    dialogue_stage = "TYPING";
    return true;
};
