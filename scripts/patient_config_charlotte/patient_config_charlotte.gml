// Tourniquet normally resolves the rescue; failure makes CPR necessary.
function patient_config_charlotte() {
    return {
        id: "charlotte",
        deadline: 300,
        display_name: "Charlotte Gilmore",
        world_sprite: CharlotteWorldSprite,
        world_object: obj_charlotte,
        looks: { hurt: CharlotteHurt, lived: CharlotteWorldSprite, died: CharlotteDead },
        examination_key: "charlotte_root",
        saved_dialogue_key: "charlotte_saved_thanks_placeholder",
        sequence: [PatientTreatment.TOURNIQUET],
        initialize: charlotte_initialize, treatment_status: charlotte_treatment_status,
        treatment_result: charlotte_treatment_result, examination: charlotte_examination,
        outcome_changed: patient_family_update,
        failure: { tourniquet: { stress: 20, seconds: 10 } },
        misuse: { gauze: { stress: 8, seconds: 10 } }
    };
}

function charlotte_initialize(_state) {
    _state.needs_cpr = false;
    _state.has_pulse = true;
}

function charlotte_treatment_status(_state, _treatment) {
    if (_treatment == PatientTreatment.CPR) return _state.needs_cpr ? PatientTreatmentStatus.READY : PatientTreatmentStatus.LOCKED;
    if (_state.needs_cpr && _treatment == PatientTreatment.TOURNIQUET) return PatientTreatmentStatus.UNAVAILABLE;
    return undefined;
}

function charlotte_treatment_result(_state, _treatment, _result, _status) {
    if (_treatment == PatientTreatment.TOURNIQUET && !_result.success) {
        _state.needs_cpr = true;
        _state.has_pulse = false;
        ui_show_toast("Charlotte has no pulse. She needs CPR now", 4);
        return false; // Existing failure rule applies the stress/time penalty.
    }
    if (_treatment == PatientTreatment.CPR && _state.needs_cpr) {
        _state.has_pulse = _result.success;
        patient_set_outcome("charlotte", _result.success ? "lived" : "died");
        return true;
    }
    return false;
}

function charlotte_examination(_state) {
    return _state.needs_cpr ? "charlotte_needs_cpr" : "charlotte_root";
}
