// User Event 0: branch after the previous dialogue has closed.
switch (dialogue_result_key) {
    case "tina_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_1", 0.04, 2.0); break;
        }
        break;
    case "tina_tutorial_1":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_2", 0.04, 2.0); break;
        }
        break;
	case "tina_tutorial_2":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_3", 0.04, 2.0); break;
        }
        break;
	case "tina_tutorial_3":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_4", 0.04, 2.0); break;
        }
        break;
	case "tina_tutorial_4":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_5", 0.04, 2.0); break;
        }
        break;
	case "tina_tutorial_5":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_6", 0.04, 2.0); break;
        }
        break;
	case "tina_tutorial_6":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("tina_tutorial_7", 0.04, 2.0); break;
        }
        break;
}
 