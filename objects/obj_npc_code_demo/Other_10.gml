// User Event 0: branch after the previous dialogue has closed.
switch (dialogue_result_key) {
    case "npc1_root":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("npc1_branch_two", 0.04, 2.0); break;
            case 1: call_dialogue("npc1_branch_one", 0.04, 2.0); break;
            case 2: call_dialogue("npc1_ending_4", 0.04, 2.0); break;
        }
        break;
    case "npc1_branch_two":
        switch (dialogue_choice_index) {
            case 0: call_dialogue("npc1_ending_1", 0.04, 2.0); break;
            case 1: call_dialogue("npc1_ending_2", 0.04, 2.0); break;
        }
        break;
    case "npc1_branch_one":
        if (dialogue_choice_index == 0) {
            call_dialogue("npc1_ending_3", 0.04, 2.0);
        }
        break;
}
