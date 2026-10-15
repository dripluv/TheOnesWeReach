// User Event 0: branch after the previous dialogue has closed.
switch (dialogue_result_key) {
    case "jacob_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_tutorial_1", 0.04, 2.0); break;
            case 1: call_dialogue("jacob_tutorial_2", 0.04, 2.0); break;
            case 2: call_dialogue("jacob_tutorial_3", 0.04, 2.0); break;
        }
        break;
		
    case "jacob_tutorial_1":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_root", 0.04, 2.0); break;
        }
        break;
		
	case "jacob_tutorial_2":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_root", 0.04, 2.0); break;
        }
        break;
	case "jacob_tutorial_3":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_root", 0.04, 2.0); break;
        }
        break;
		
	case "jacob_root_exit":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("jacob_tutorial_1", 0.04, 2.0); break;
            case 1: call_dialogue("jacob_tutorial_2", 0.04, 2.0); break;
            case 2: call_dialogue("jacob_tutorial_3", 0.04, 2.0); break;
        }
        break;

}
