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
    case "jacob_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_tutorial_1", 0.04, 2.0); break;
            case 1: call_dialogue("jacob_tutorial_2", 0.04, 2.0); break;
            case 2: call_dialogue("jacob_tutorial_3", 0.04, 2.0); break;
        }
        break;
		
    case "jacob_tutorial_1":
	case "jacob_tutorial_2":
	case "jacob_tutorial_3":
	if (dialogue_choice_index == 0) call_dialogue("jacob_root", 0.04, 0, false);
        break;
}
