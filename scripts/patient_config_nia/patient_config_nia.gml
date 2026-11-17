// Planned condition: conscious and noncritical. Examination and state changes are pending.
function patient_config_nia() {
    return {
        id: "nia",
        display_name: "Nia",
        world_sprite: NiaWorldSprite,
        examination_key: "",
        sequence: [PatientTreatment.GAUZE],
        enabled: false,
        pending_rules: "Fainting with pulse, waking, harmful CPR or tourniquet"
    };
}
