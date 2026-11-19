// user Event 0: return to questions, then deliver the outcome once
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
    var _state = dialogue_story_state();
    _state.lily_return_to_root_after_treatment = true;
    exit;
}

switch (dialogue_result_key) {
    case "eli_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("eli_root_1", 0.04, 1.5); break;
            case 1: call_dialogue("eli_root_2", 0.04, 1.5); break;
            case 2: call_dialogue("eli_root_3", 0.04, 1.5); break;
        }
        break;
    case "eli_root_1":
    case "eli_root_2":
    case "eli_root_3":
        if (dialogue_choice_index == 0) call_dialogue("eli_root", 0.05, 0, false);
        break;
    case "eli_nia_lived":
        if (dialogue_choice_index == 0) call_dialogue("eli_nia_lived_1", 0.03, 1.5);
        break;
    case "eli_nia_died":
        if (dialogue_choice_index == 0) call_dialogue("eli_nia_died_1", 0.04, 1.5);
        break;
    case "eli_nia_died_1":
        if (dialogue_choice_index == 0) call_dialogue("eli_nia_died_2", 0.05, 1.5);
        break;
    case "eli_nia_lived_1":
    case "eli_nia_died_2":
        if (dialogue_choice_index == DialogueResult.AUTO_CLOSE) {
            //var _state = dialogue_story_state();
            //_state.lily_outcome_delivered = true;
            //todo_complete("tell_lily");
        }
        break;
}

