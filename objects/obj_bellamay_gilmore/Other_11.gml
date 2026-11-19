//// User Event 1: patient outcome determines the next conversation.
//var _state = dialogue_story_state();
//var _outcome = dialogue_get_patient_outcome("maya");
//if (_outcome == "lived") {
//    call_dialogue(_state.lily_outcome_delivered ? "lily_maya_lived_passive" : "lily_maya_lived", 0.04, 1.0);
//} else if (_outcome == "died") {
//    call_dialogue(_state.lily_outcome_delivered ? "lily_maya_died_passive" : "lily_maya_died", 0.04, 1.0);
//} else if (_state.lily_return_to_root_after_treatment) {
//    _state.lily_return_to_root_after_treatment = false;
//    call_dialogue("lily_root", 0.03, 1.5);
//} else if (_state.lily_met) {
//    call_dialogue("lily_root_passive", 0.03, 1.0);
//} else if (call_dialogue("lily_root", 0.03, 1.5)) {
//    _state.lily_met = true;
//    patient_assign_rescue_task("maya");
//    patient_start("maya");
//}

call_dialogue("bella_root", 0.05, 1.5);

    // this is how you add a to do to the clipboard (variable, text)
    todo_add("save_charlotte", "Find and help Charlotte, Bella May's mother");
    if (!inventory_has(TOURNIQUET_ITEM_ID)) todo_add("find_tourniquet", "Find a tourniquet", false);

