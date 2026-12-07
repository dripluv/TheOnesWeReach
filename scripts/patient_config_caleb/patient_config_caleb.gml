// Planned condition: unconscious and critical. State animations are pending.
function patient_config_caleb() {
    return {
        id: "caleb",
        deadline: 240,
        report_family: "ethan",
        display_name: "Caleb Schaefer",
        world_sprite: CalebWorld,
        world_object: obj_caleb_schaefer,
        portrait_sprite: CalebWorld,
        looks: { hurt: CalebHurt, lived: CalebWorld, died: CalebDead },
        examination_key: "caleb_root",
        saved_dialogue_key: "caleb_saved_thanks_placeholder",
        sequence: [PatientTreatment.CPR, PatientTreatment.GAUZE],
        rescue_task: { id: "save_caleb", text: "Help Caleb, Ethan's brother" },
        report_task: { id: "tell_ethan", text: "Tell Ethan what happened to Caleb" },
        // Misuse applies regardless of the minigame score.
        misuse: { tourniquet: { stress: 20, seconds: 20 } },
        failure: { gauze: { stress: 20, seconds: 10 } }
    };
}
