// Noncritical: waiting causes one fainting episode, never an automatic death.
function patient_config_nia() {
    return {
        id: "nia",
        display_name: "Nia Pearson",
        world_sprite: NiaWorldSprite,
        world_object: obj_nia,
        looks: { stages: [NiaHurt2, NiaHurt], lived: NiaWorldSprite, died: NiaDead },
        examination_key: "nia_root",
        saved_dialogue_key: "nia_saved_thanks_placeholder",
        sequence: [PatientTreatment.GAUZE],
        has_deadline: false, faint_after: 90, wake_after: 30,
        initialize: nia_initialize, update: nia_update,
        treatment_status: nia_treatment_status, treatment_result: nia_treatment_result,
        examination: nia_examination, outcome_changed: patient_family_update,
        locked_message: "Wait for Nia to wake up",
        failure: { gauze: { stress: 20, seconds: 0 } },
        misuse: { cpr: { stress: 20, seconds: 0 }, tourniquet: { stress: 20, seconds: 0 } }
    };
}

function nia_initialize(_state) {
    _state.untreated_time = 0;
    _state.conscious = true;
    _state.has_pulse = true;
    _state.has_fainted = false;
    _state.harmed = false;
}

function nia_update(_state, _seconds) {
    _state.untreated_time += _seconds;
    if (!_state.has_fainted && _state.untreated_time >= _state.definition.faint_after) {
        _state.has_fainted = true;
        _state.conscious = false;
        // A faint interrupts gauze without consuming it; the player can retry on waking.
        if (gauze_minigame_is_active() && global.gauze_minigame.patient_id == "nia") gauze_minigame_close();
        ui_show_toast("Nia fainted. She still has a pulse; wait for her to wake up", 4);
        patient_refresh_examination(_state);
    }
    if (_state.has_fainted && !_state.conscious
        && _state.untreated_time >= _state.definition.faint_after + _state.definition.wake_after) {
        _state.conscious = true;
        ui_show_toast("Nia is awake. Her cuts still need gauze", 3);
        patient_refresh_examination(_state);
    }
}

function nia_treatment_status(_state, _treatment) {
    if (_treatment == PatientTreatment.GAUZE && !_state.conscious) return PatientTreatmentStatus.LOCKED;
    return undefined;
}

function nia_treatment_result(_state, _treatment, _result, _status) {
    if (_status != PatientTreatmentStatus.MISUSE) return false;
    _state.harmed = true;
    var _key = treatment_definition(_treatment).key;
    stress_increase(variable_struct_get(_state.definition.misuse, _key).stress, "incorrect treatment");
    // Use the existing minigame result, rather than a new random death roll.
    if (!_result.success) {
        patient_set_outcome("nia", "died");
        ui_show_toast("The incorrect treatment killed Nia", 4);
    } else {
        ui_show_toast("The incorrect treatment worsened Nia's injuries. She needs gauze", 4);
    }
    return true;
}

function nia_examination(_state) {
    if (!_state.conscious) return "nia_fainted";
    return _state.harmed ? "nia_harmed" : "nia_root";
}
