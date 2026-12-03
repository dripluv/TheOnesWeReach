// Conscious and noncritical; refuses unnecessary procedures and cannot die.
function patient_config_vivian() {
    return {
        id: "vivian",
        display_name: "Vivian Pearson",
        world_sprite: VivianWorldSprite,
        world_object: obj_vivian,
        looks: { hurt: VivianHurt, lived: VivianWorldSprite },
        examination_key: "vivian_root",
        saved_dialogue_key: "vivian_saved_thanks_placeholder",
        sequence: [PatientTreatment.GAUZE],
        has_deadline: false, can_die: false,
        treatment_status: vivian_treatment_status,
        rejection_message: "Vivian refuses. Her cuts need gauze, not CPR or a tourniquet",
        outcome_changed: patient_family_update,
        failure: { gauze: { stress: 20, seconds: 0 } }
    };
}

function vivian_treatment_status(_state, _treatment) {
    if (_treatment == PatientTreatment.CPR || _treatment == PatientTreatment.TOURNIQUET) return PatientTreatmentStatus.REJECT;
    return undefined;
}
