// Resolved patients cannot be treated again.
var _outcome = dialogue_get_patient_outcome("caleb");
if (_outcome != "unknown") {
    ui_show_toast(_outcome == "lived" ? "Caleb is stable" : "Caleb has died", 3.0);
    exit;
}
call_dialogue("caleb_root", 0.06, 1.0);
