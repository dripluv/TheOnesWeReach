global.toast_text = "";
global.toast_time = 0;
global.dialogue_manager = id;
global.dialogue_texts = DialogueDatabase_Create();
dialogue_story_state();

// Stress (see the Stress region in character_core)
if (!variable_global_exists("player_stress")) global.player_stress = STRESS_START;
if (!variable_global_exists("dialogue_asked")) global.dialogue_asked = {}; // questions already asked
global.stress_last_change = 0;
global.stress_flash_time = 0;
stress_hud_visible = true;
stress_timer_init();   // idle timer (top-right); keeps running across rooms
timer_hud_visible = true;
inventory_init();
global.inventory_input_consumed = false;
tourniquet_minigame_init();
cpr_minigame_init();
breakdown_init();
todo_init();
audio_init();          // music stems, infrasound, footsteps, ambience (see scripts/audio_manager)           // story to-do clipboard (see scripts/todo_list)      // stress-maxed breakdown cutscene (see character_core)

dialogue_active = false;
dialogue_stage = "CLOSED";
dialogue_owner = noone;
dialogue_key = "";
dialogue_entry = undefined;
dialogue_options = [];
dialogue_show_body = true;
dialogue_selected_option = 0;
dialogue_reveal_count = 0;
dialogue_character_elapsed = 0;
dialogue_character_seconds = 0.04;
dialogue_hold_elapsed = 0;
dialogue_hold_seconds = 0;
dialogue_input_consumed = false;
// Clickable choices: Draw GUI fills in each option's screen rectangle every frame,
// Step checks the mouse against them. -1 = mouse isn't over any option.
dialogue_option_rects = [];
dialogue_hover_option = -1;

// ---- Dialogue box look (tweak these freely) ----
dialogue_box_alpha        = 0.82;   // text box background opacity
dialogue_box_color        = make_color_rgb(18, 16, 24);
dialogue_box_border_color = make_color_rgb(200, 170, 90);
dialogue_screen_dim       = 0;      // 0 = no dim; try 0.2 for a light dim behind the box
dialogue_portrait_height  = 0.45;   // portrait height as a fraction of screen height
dialogue_portrait_duration = 0.28;  // seconds for the portrait slide/pop-in

// Speaker info cached when a dialogue starts.
dialogue_speaker_name = "";
dialogue_portrait = -1;
dialogue_portrait_anim = 1;   // 0 -> 1 while the portrait pops in
dialogue_chain_owner = noone; // set while a callback runs, so follow-up lines don't re-pop

// Applies a chosen option's stress. Option stress counts once; re-asking the
// same question costs STRESS_REPEAT_QUESTION instead (wasting time).
dialogue_apply_choice_stress = function(_key, _index, _option) {
    var _asked_id = _key + ":" + string(_index);
    var _already = variable_struct_exists(global.dialogue_asked, _asked_id);
    variable_struct_set(global.dialogue_asked, _asked_id, true);

    if (!_already) {
        stress_add(_option.stress, "chose '" + _option.text + "'");
    } else if (!_option.is_action) {
        stress_add(STRESS_REPEAT_QUESTION, "repeated '" + _option.text + "'");
    }
};

dialogue_close_and_callback = function(_choice_index) {
    var _owner = dialogue_owner;
    var _key = dialogue_key;
    var _start_tourniquet = (_choice_index == DialogueResult.TOURNIQUET);
    var _chose_cpr = (_choice_index == DialogueResult.CPR);
    // Only start the minigame if this NPC actually needs CPR; otherwise they refuse.
    var _cpr_reaction = (instance_exists(_owner) && variable_instance_exists(_owner, "cpr_reaction"))
        ? _owner.cpr_reaction : CprReaction.NEEDS;
    var _start_cpr = _chose_cpr && _cpr_reaction == CprReaction.NEEDS;
    var _reject_cpr = _chose_cpr && _cpr_reaction == CprReaction.REJECT;

    dialogue_active = false;
    dialogue_stage = "CLOSED";
    dialogue_owner = noone;
    dialogue_key = "";
    dialogue_entry = undefined;
    dialogue_options = [];
    dialogue_show_body = true;
    dialogue_selected_option = 0;
    dialogue_option_rects = [];
    dialogue_hover_option = -1;
    dialogue_reveal_count = 0;
    dialogue_character_elapsed = 0;
    dialogue_hold_elapsed = 0;

    if (instance_exists(_owner) && is_callable(_owner.dialogue_result)) {
        dialogue_chain_owner = _owner;
        _owner.dialogue_result(_key, _chose_cpr ? DialogueResult.ACTION_CLOSE : _choice_index);
        dialogue_chain_owner = noone;
    }

    if (_start_tourniquet) {
        tourniquet_minigame_start(_owner);
    }
    if (_start_cpr) {
        cpr_minigame_start(_owner);
    }
    if (_reject_cpr && instance_exists(_owner)) {
        cpr_reject(_owner);
    }
};

// The NPC refuses CPR: show their berating line (which carries the stress).
cpr_reject = function(_owner) {
    var _key = variable_instance_exists(_owner, "cpr_reject_dialogue") ? _owner.cpr_reject_dialogue : "cpr_reject_generic";
    if (!variable_struct_exists(global.dialogue_texts, _key)) _key = "cpr_reject_generic";
    dialogue_chain_owner = _owner;   // keep the portrait steady, it's the same conversation
    var _ok = start_dialogue(_owner, _key, 0.03, 2.5);
    dialogue_chain_owner = noone;
    if (!_ok) {
        // couldn't show the line for some reason - still apply the consequence
        stress_add(STRESS_CPR_REJECTED, "CPR refused");
        ui_show_toast("They pushed you away - they don't need CPR");
    }
};

start_dialogue = function(_owner, _key, _popup_speed, _waiting_time, _show_body = true) {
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
    var _raw_options = [_entry.option_1, _entry.option_2, _entry.option_3, _entry.option_4];
    var _options = [];
    var _found_empty = false;
    for (var _i = 0; _i < 4; ++_i) {
        var _option = _raw_options[_i];
        if (is_undefined(_option)) {
            _found_empty = true;
        } else {
            if (_found_empty) {
                show_debug_message("DIALOGUE ERROR: options must be filled in order for '" + _key + "'.");
                return false;
            }
            if (is_struct(_option)) {
                if (!variable_struct_exists(_option, "stress")) _option.stress = 0;
                array_push(_options, _option);
            } else {
                array_push(_options, {
                    text: DialogueDisplayText(_option),
                    is_action: false,
                    closes_conversation: false,
                    stress: 0,
                    disabled: false,
                    treatment_action: false,
                    cpr_action: false
                });
            }
        }
    }

    // Add the temporary treatment action to NPC interaction choices. Outcome
    // lines that carry a line-level Stress value intentionally remain automatic
    // so their existing "outcome delivered" callbacks still run.
    var _is_auto_outcome_line = array_length(_options) == 0
        && variable_struct_exists(_entry, "stress")
        && _entry.stress != 0;
    var _patient = patient_id_from_npc(_owner);
    var _patient_unresolved = _patient == "" || dialogue_get_patient_outcome(_patient) == "unknown";
    if (!_is_auto_outcome_line
    && variable_instance_exists(_owner, "can_use_tourniquet")
    && _owner.can_use_tourniquet) {
        var _treatment = new DialogueAction(
            inventory_has(TOURNIQUET_ITEM_ID) ? "Use Tourniquet" : "Use Tourniquet (need one)",
            true
        );
        _treatment.disabled = !inventory_has(TOURNIQUET_ITEM_ID);
        _treatment.treatment_action = true;
        array_push(_options, _treatment);
    }
    // CPR option for NPCs, unless their cpr_reaction is CprReaction.NONE.
    // Whether it works or gets refused is decided in dialogue_close_and_callback.
    if (!_is_auto_outcome_line
    && _patient_unresolved
    && variable_instance_exists(_owner, "cpr_reaction")
    && _owner.cpr_reaction != CprReaction.NONE) {
        var _cpr = new DialogueAction("Perform CPR", true);
        _cpr.cpr_action = true;
        array_push(_options, _cpr);
    }

    dialogue_owner = _owner;
    dialogue_key = _key;
    dialogue_entry = _entry;
    dialogue_options = _options;
    dialogue_show_body = _show_body;
    dialogue_selected_option = 0;
    dialogue_option_rects = [];
    dialogue_hover_option = -1;
    dialogue_reveal_count = _show_body ? 0 : string_length(_entry.body);
    dialogue_character_elapsed = 0;
    dialogue_character_seconds = max(0, real(_popup_speed));
    dialogue_hold_elapsed = 0;
    dialogue_hold_seconds = max(0, real(_waiting_time));
    // Speaker portrait: use the NPC's portrait_sprite, fall back to its world sprite.
    dialogue_speaker_name = variable_instance_exists(_owner, "display_name") ? _owner.display_name : "";
    dialogue_portrait = -1;
    if (variable_instance_exists(_owner, "portrait_sprite") && sprite_exists(_owner.portrait_sprite)) {
        dialogue_portrait = _owner.portrait_sprite;
    } else if (sprite_exists(_owner.sprite_index)) {
        dialogue_portrait = _owner.sprite_index;
    }
    // Only pop in when a conversation starts, not on each follow-up line.
    dialogue_portrait_anim = (_owner == dialogue_chain_owner) ? 1 : 0;

    dialogue_active = true;
    dialogue_stage = _show_body ? "TYPING" : "CHOICES";

    stress_timer_reset(); // talking to someone counts as an action

    // Line-level stress (DialogueStress) applies whenever the line is shown.
    if (_show_body && variable_struct_exists(_entry, "stress") && _entry.stress != 0) {
        stress_add(_entry.stress, "line " + _key);
    }
    return true;
};
