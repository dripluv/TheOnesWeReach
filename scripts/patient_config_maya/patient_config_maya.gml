// Planned condition: unconscious and critical. State animations are pending.
function patient_config_maya() {
    return {
        id: "maya",
        deadline: 180,
        report_family: "lily",
        display_name: "Maya Nguyen",
        world_sprite: MayaWorld,
        world_object: obj_maya_nguyen,
        portrait_sprite: MayaWorld,
        looks: { hurt: MayaHurt, lived: MayaWorld, died: MayaDead },
        examination_key: "maya_root",
        saved_dialogue_key: "maya_saved_thanks_placeholder",
        sequence: [PatientTreatment.TOURNIQUET, PatientTreatment.CPR],
        rescue_task: { id: "save_maya", text: "Find and help Maya, Lily's daughter" },
        report_task: { id: "tell_lily", text: "Tell Lily what happened to Maya" },
        // Failure adds stress points and removes extra seconds.
        failure: { tourniquet: { stress: 20, seconds: 10 } },
        misuse: { gauze: { stress: 8, seconds: 10 } }
    };
}
