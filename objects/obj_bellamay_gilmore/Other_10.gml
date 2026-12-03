if (dialogue_result_key == "bella_charlotte_lived_2" || dialogue_result_key == "bella_charlotte_died_2") patient_family_finish_report(id, "bella");
// user Event 0: return to questions, then deliver the outcome once
if (dialogue_choice_index == DialogueResult.CANCEL || dialogue_choice_index == DialogueResult.ACTION_CLOSE) exit;

if (dialogue_choice_index == DialogueResult.TOURNIQUET) {
    var _state = patient_family_flags("bella");
    _state.return_to_root = true;
    exit;
}

switch (dialogue_result_key) {
    case "bella_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("bella_root_1", 0.04, 1.5); break;
            case 1: call_dialogue("bella_root_1", 0.04, 1.5); break;
            case 2: call_dialogue("bella_root_2", 0.06, 1.5); break;
        }
        break;
    case "bella_root_1":
	case "bella_root_2_3":
		if (dialogue_choice_index == 0) call_dialogue("bella_root", 0.04, 0, false);
        break;
    case "bella_root_2":
		sprite_index = Bella_MayWorldSprite;
		if (dialogue_choice_index == 0) call_dialogue("bella_root_2_1", 0.07, 1);
        break;
	case "bella_root_2_1":
        if (dialogue_choice_index == 0) call_dialogue("bella_root_2_2", 0.07, 1);
        break;
	case "bella_root_2_2":
        if (dialogue_choice_index == 0) call_dialogue("bella_root_2_3", 0.07, 1);
        break;
    case "bella_charlotte_lived":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_lived_1", 0.07, 1);
        break;
	case "bella_charlotte_lived_1":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_lived_2", 0.07, 1);
        break;
    case "bella_charlotte_died":
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_died_1", 0.07, 1);
        break;
    case "bella_charlotte_died_1":
		sprite_index = BellaMayCryAnim;
        if (dialogue_choice_index == 0) call_dialogue("bella_charlotte_died_2", 0.07, 1);
        break;

}
