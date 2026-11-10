// Resolved patients cannot be treated again.
var _outcome = dialogue_get_patient_outcome("maya");
if (_outcome != "unknown") {
    ui_show_toast(_outcome == "lived" ? "Maya is stable" : "Maya has died", 3.0);
    exit;
}
call_dialogue("maya_root", 0.06, 1.0);
