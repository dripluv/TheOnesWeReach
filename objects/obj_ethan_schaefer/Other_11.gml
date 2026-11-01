// user Event 1: patient outcome determines the next conversation
var _state = dialogue_story_state();
var _outcome = dialogue_get_patient_outcome("caleb");
if (_outcome == "lived") {
    call_dialogue(_state.ethan_outcome_delivered ? "ethan_caleb_lived_passive" : "ethan_caleb_lived", 0.04, 1.0);
} else if (_outcome == "died") {
    call_dialogue(_state.ethan_outcome_delivered ? "ethan_caleb_died_passive" : "ethan_caleb_died", 0.04, 1.0);
} else if (_state.ethan_return_to_root_after_treatment) {
    _state.ethan_return_to_root_after_treatment = false;
    call_dialogue("ethan_root", 0.05, 1.0);
} else if (_state.ethan_met) {
    call_dialogue("ethan_root_passive", 0.05, 1.0);
} else if (call_dialogue("ethan_root", 0.05, 1.0)) {
    _state.ethan_met = true;
    //  this is how you add a to do to the clipboard (variable, text)
    todo_add("save_caleb", "Help Caleb, Ethan's brother");
    if (!inventory_has(TOURNIQUET_ITEM_ID)) todo_add("find_tourniquet", "Find a tourniquet", false);
}
