// User Event 0: return to questions, then deliver the outcome once.
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

//if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
//    var _state = dialogue_story_state();
//    _state.lily_return_to_root_after_treatment = true;
//    exit;
//}

switch (dialogue_result_key) {
    case "tina_root":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_1", 0.03, 1.0);
        break;
    case "tina_tutorial_1":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_2", 0.03, 0.8);
        break;
	case "tina_tutorial_2":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_3", 0.03, 0.8);
        break;
	case "tina_tutorial_3":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_4", 0.03, 1.0);
        break;
	case "tina_tutorial_4":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_5", 0.03, 1.0);
        break;
	case "tina_tutorial_5":
        if (dialogue_choice_index == 0) current_dialogue = "tina_repeat_prompt";
        break;
	
	case "tina_repeat_prompt":
		switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_1", 0.03, 1.0); break;
            
        }
        break;
		

}
