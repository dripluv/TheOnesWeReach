// User Event 0: return to questions, then deliver the outcome once.
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

switch (dialogue_result_key) {
    case "tina_root":
        switch(dialogue_choice_index) {
		case 0: call_dialogue("tina_tutorial_1", 0.03, 1.6); break;
		case 1: call_dialogue("tina_box_breathing_1", 0.03, 1.6); break;
        case 2: call_dialogue("tina_tourniquet_1", 0.03, 1.6); break;
        case 3: call_dialogue("tina_gauze_1", 0.03, 1.6); break;
        case 4: call_dialogue("tina_cpr_1", 0.03, 1.6); break;
		}
        break;
    case "tina_tutorial_1":
         if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_2", 0.03, 1.4);
        break;
    case "tina_box_breathing_1": call_dialogue("tina_box_breathing_2", 0.03, 1.6); break;
    case "tina_box_breathing_2": call_dialogue("tina_box_breathing_3", 0.03, 1.6); break;
    case "tina_tourniquet_1": call_dialogue("tina_tourniquet_2", 0.03, 1.6); break;
    case "tina_tourniquet_2": call_dialogue("tina_tourniquet_3", 0.03, 1.6); break;
    case "tina_gauze_1": call_dialogue("tina_gauze_2", 0.03, 1.6); break;
    case "tina_gauze_2": call_dialogue("tina_gauze_3", 0.03, 1.6); break;
    case "tina_cpr_1": call_dialogue("tina_cpr_2", 0.03, 1.6); break;
    case "tina_cpr_2": call_dialogue("tina_cpr_3", 0.03, 1.6); break;
    case "tina_box_breathing_3":
    case "tina_tourniquet_3":
    case "tina_gauze_3":
    case "tina_cpr_3":
        call_dialogue("tina_root", 0.03, 1.6);
        break;
	case "tina_tutorial_2":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_3", 0.03, 1.4);
        break;
	case "tina_tutorial_3":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_4", 0.03, 1.6);
        break;
	case "tina_tutorial_4":
        if (dialogue_choice_index == 0) call_dialogue("tina_tutorial_5", 0.03, 1.6);
        break;
	case "tina_tutorial_5":
        if (dialogue_choice_index == 0) current_dialogue = "tina_tutorial_1";
        break;
	
	case "tina_repeat_prompt":
		switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_1", 0.03, 1.6); break;
            
        }
        break;
		

}
