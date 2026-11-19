// Planned condition: unconscious and critical. Examination and state changes are pending.
function patient_config_charlotte() {
    return {
        id: "charlotte",
        display_name: "Charlotte Gilmore",
        world_sprite: CharlotteWorldSprite,
        examination_key: "charlotte_root",
        sequence: [PatientTreatment.TOURNIQUET],
        enabled: false,
        pending_rules: "CPR required after failed tourniquet; gauze wastes time"
    };
}
