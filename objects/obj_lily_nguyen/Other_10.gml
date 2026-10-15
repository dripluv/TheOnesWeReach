// User Event 0: branch after the previous dialogue has closed.
switch (dialogue_result_key) {
    case "lily_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("lily_root_1", 0.04, 2.0); break;
            case 1: call_dialogue("lily_root_2", 0.04, 2.0); break;
            case 2: call_dialogue("lily_root_3", 0.04, 2.0); break;
        }
        break;
    case "lily_root_1":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("lily_root", 0.04, 2.0); break;
        }
        break;
	case "lily_root_2":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("lily_root", 0.04, 2.0); break;
        }
        break;
	case "lily_root_3":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("lily_root", 0.04, 2.0); break;
        }
        break;
	case "lily_root_passive":
        switch (dialogue_choice_index) {
            case 0: break;
        }
        break;
		
}
