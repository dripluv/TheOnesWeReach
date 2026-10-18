// User Event 1: the opening line plays once; later visits open the question list.
var _state = dialogue_story_state();
if (call_dialogue("jacob_root", 0.04, 1.0, !_state.jacob_met)) {
    _state.jacob_met = true;
}
