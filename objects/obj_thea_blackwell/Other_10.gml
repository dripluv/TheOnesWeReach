// User Event 0: branch after the previous dialogue has closed.
if (dialogue_choice_index == DialogueResult.CANCEL) exit;

switch (dialogue_result_key) {
    case "thea_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_1", 0.04, 2.0); break;
        }
        break;
    case "thea_tutorial_1":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_2", 0.04, 2.0); break;
        }
        break;
	case "thea_tutorial_2":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_3", 0.04, 2.0); break;
        }
        break;
	case "thea_tutorial_3":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_4", 0.04, 2.0); break;
        }
        break;
	case "thea_tutorial_4":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_5", 0.04, 2.0); break;
        }
        break;
	case "thea_tutorial_5":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_6", 0.04, 2.0); break;
        }
        break;
	case "thea_tutorial_6":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("thea_tutorial_7", 0.04, 2.0); break;
        }
        break;
    case "thea_tutorial_7":
        if (dialogue_choice_index == DialogueResult.ACTION_CLOSE) {
            var _state = dialogue_story_state();
            _state.thea_tutorial_complete = true;
        }
        break;
}
