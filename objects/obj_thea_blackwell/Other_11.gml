// User Event 1: tutorial once, then a short reminder.
var _state = dialogue_story_state();
call_dialogue(_state.thea_tutorial_complete ? "thea_passive" : "thea_root", 0.04, 1.0);
