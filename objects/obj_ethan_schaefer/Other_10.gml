// User Event 0: return to questions, then deliver the outcome once.
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

// Treatment is currently independent from the dialogue outcome system. After
// the minigame, the next interaction should show Ethan's original questions
// again until a future treatment-specific branch is implemented.
if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
    var _state = dialogue_story_state();
    _state.ethan_return_to_root_after_treatment = true;
    exit;
}

switch (dialogue_result_key) {
    case "ethan_root":
        switch (dialogue_choice_index) {
			
			// First float is text read speed and second is on screen pause
            case 0: call_dialogue("ethan_root_1", 0.04, 3.0); break;
            case 1: call_dialogue("ethan_root_2", 0.04, 3.0); break;
            case 2: call_dialogue("ethan_root_3", 0.04, 3.0); break;
        }
        break;
    case "ethan_root_1":
    case "ethan_root_2":
    case "ethan_root_3_response":
        if (dialogue_choice_index == 0) call_dialogue("ethan_root", 0.04, 0, false);
        break;
    case "ethan_root_3":
        if (dialogue_choice_index == 0) call_dialogue("ethan_root_3_response", 0.04, 3.0);
        break;
    case "ethan_caleb_lived":
        if (dialogue_choice_index == 0) call_dialogue("ethan_caleb_lived_1", 0.04, 3.0);
        break;
    case "ethan_caleb_lived_1":
        if (dialogue_choice_index == 0) call_dialogue("ethan_caleb_lived_2", 0.04, 3.0);
        break;
    case "ethan_caleb_lived_2":
        if (dialogue_choice_index == 0) call_dialogue("ethan_caleb_lived_3", 0.04, 3.0);
        break;
    case "ethan_caleb_died":
        if (dialogue_choice_index == 0) call_dialogue("ethan_caleb_died_1", 0.04, 3.0);
        break;
    case "ethan_caleb_died_1":
        if (dialogue_choice_index == 0) call_dialogue("ethan_caleb_died_2", 0.04, 3.0);
        break;
    case "ethan_caleb_lived_3":
    case "ethan_caleb_died_2":
        if (dialogue_choice_index == DialogueResult.AUTO_CLOSE) {
            var _state = dialogue_story_state();
            _state.ethan_outcome_delivered = true;
        }
        break;
}
