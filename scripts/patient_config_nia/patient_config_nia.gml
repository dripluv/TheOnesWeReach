// Planned condition: conscious and noncritical. Examination and state changes are pending.
function patient_config_nia() {
    return {
        id: "nia",
        display_name: "Nia Pearson",
        world_sprite: NiaWorldSprite,
        examination_key: "nia_root",
        sequence: [PatientTreatment.GAUZE],
        enabled: false,
        pending_rules: "Fainting with pulse, waking, harmful CPR or tourniquet"
    };
}
