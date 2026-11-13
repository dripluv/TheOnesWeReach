// user Event 0: return to questions, then deliver the outcome once
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
    var _state = dialogue_story_state();
    _state.lily_return_to_root_after_treatment = true;
    exit;
}

switch (dialogue_result_key) {
    case "bella_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("bella_root_1", 0.04, 1.5); break;
            case 1: call_dialogue("bella_root_1", 0.04, 1.5); break;
            case 2: call_dialogue("bella_root_2", 0.06, 1.5); break;
        }
        break;
    case "bella_root_1":
	case "bella_root_2_3":
		if (dialogue_choice_index == 0) call_dialogue("bella_root", 0.04, 0, false);
        break;
    case "bella_root_2":
        if (dialogue_choice_index == 0) call_dialogue("bella_root_2_1", 0.07, 1);
        break;
	case "bella_root_2_1":
        if (dialogue_choice_index == 0) call_dialogue("bella_root_2_2", 0.07, 1);
        break;
	case "bella_root_2_2":
        if (dialogue_choice_index == 0) call_dialogue("bella_root_2_3", 0.07, 1);
        break;
    case "bella_charlotte_lived":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_lived_1", 0.07, 1);
        break;
	case "bella_charlotte_lived_1":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_lived_2", 0.07, 1);
        break;
    case "bella_charlotte_died":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_died_1", 0.07, 1);
        break;
    case "bella_charlotte_died_1":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_died_2", 0.07, 1);
        break;
    case "bella_charlotte_lived_2":
    case "bella_charlotte_died_2":
        if (dialogue_choice_index == DialogueResult.AUTO_CLOSE) {
            //var _state = dialogue_story_state();
            //_state.lily_outcome_delivered = true;
            //todo_complete("tell_lily");
        }
        break;
}
