// User Event 0: return to questions, then deliver the outcome once.
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

// Treatment is currently independent from the dialogue outcome system. After
// the minigame, the next interaction should show Lily's original questions
// again until a future treatment-specific branch is implemented.
if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
    var _state = dialogue_story_state();
    _state.lily_return_to_root_after_treatment = true;
    exit;
}

switch (dialogue_result_key) {
    case "lily_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("lily_root_1", 0.025, 1.5); break;
            case 1: call_dialogue("lily_root_2", 0.03, 1.5); break;
            case 2: call_dialogue("lily_root_3", 0.03, 1.5); break;
        }
        break;
    case "lily_root_1":
    case "lily_root_2":
    case "lily_root_3":
        if (dialogue_choice_index == 0) call_dialogue("lily_root", 0.03, 0, false);
        break;
    case "lily_maya_lived":
        if (dialogue_choice_index == 0) call_dialogue("lily_maya_lived_1", 0.03, 1.5);
        break;
    case "lily_maya_lived_1":
        if (dialogue_choice_index == 0) call_dialogue("lily_maya_lived_2", 0.03, 1.5);
        break;
    case "lily_maya_died":
        if (dialogue_choice_index == 0) call_dialogue("lily_maya_died_1", 0.03, 1.5);
        break;
    case "lily_maya_died_1":
        if (dialogue_choice_index == 0) call_dialogue("lily_maya_died_2", 0.03, 1.5);
        break;
    case "lily_maya_lived_2":
    case "lily_maya_died_2":
        if (dialogue_choice_index == DialogueResult.AUTO_CLOSE) {
            var _state = dialogue_story_state();
            _state.lily_outcome_delivered = true;
        }
        break;
}
