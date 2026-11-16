// Planned condition: conscious and noncritical. Examination and state changes are pending.
function patient_config_vivian() {
    return {
        id: "vivian",
        display_name: "Vivian",
        world_sprite: VivianWorldSprite,
        examination_key: "",
        sequence: [PatientTreatment.GAUZE],
        enabled: false,
        pending_rules: "Rejects CPR and tourniquet; cannot die"
    };
}
