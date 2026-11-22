var _state = patient_get_state(patient_id);
if (is_undefined(_state)) show_error(patient_config_error(patient_id, "id", "must be bound before examination"), true);
if (_state.outcome != "unknown") {
    ui_show_toast(display_name + (_state.outcome == "lived" ? " is stable" : " has died"), 3.0);
    exit;
}
patient_start(patient_id);
var _definition = _state.definition;
call_dialogue(patient_examination_key(_state), _definition.examination_speed, _definition.examination_wait);
