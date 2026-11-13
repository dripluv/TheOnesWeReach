// user Event 0: return to questions, then deliver the outcome once
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

switch (dialogue_result_key) {
    case "nia_root":
		if (dialogue_choice_index == 0) call_dialogue("nia_root_1", 0.06, 1);
        break;
	case "nia_root_1":
		break;
		
}
