// User Event 0: return to questions, then deliver the outcome once.
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

// Treatment is currently independent from the dialogue outcome system. After
// the minigame, the next interaction should show Lily's original questions
// again until a future treatment-specific branch is implemented.
//if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
//    var _state = dialogue_story_state();
//    _state.lily_return_to_root_after_treatment = true;
//    exit;
//}

switch (dialogue_result_key) {
    case "tina_root":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_1", 0.04, 2.0);
        break;
    case "tina_tutorial_1":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_2", 0.04, 2.0);
        break;
	case "tina_tutorial_2":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_3", 0.04, 2.0);
        break;
	case "tina_tutorial_3":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_4", 0.04, 2.0);
        break;
	case "tina_tutorial_4":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_5", 0.04, 2.0);
        break;
	case "tina_tutorial_5":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_6", 0.04, 2.0);
        break;
	case "tina_tutorial_6":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_7", 0.04, 2.0);
        break;
	
	case "tina_repeat_prompt":
		switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_root", 0.04, 1.0); break;
            
        }
        break;
		

}
