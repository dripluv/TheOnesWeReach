#macro TOURNIQUET_ITEM_ID "tourniquet"

enum PatientTreatment {
    NONE = -1,
    TOURNIQUET,
    GAUZE,
    CPR
}

function treatment_minigame_is_active() {
    return tourniquet_minigame_is_active() || cpr_minigame_is_active() || gauze_minigame_is_active();
}

// Array order controls menu order; id identifies the treatment.
function treatment_definitions() {
    static _definitions = [
        {
            id: PatientTreatment.TOURNIQUET,
            key: "tourniquet",
            label: "Use Tourniquet",
            item: TOURNIQUET_ITEM_ID,
            missing_item: "You need a tourniquet first",
            npc_dialogue_result: DialogueResult.TOURNIQUET,
            start: tourniquet_minigame_start
        },
        {
            id: PatientTreatment.GAUZE,
            key: "gauze",
            label: "Use Gauze",
            available_without_requirement: true,
            item: GAUZE_ITEM_ID,
            missing_item: "You need gauze first",
            start: gauze_minigame_start
        },
        {
            id: PatientTreatment.CPR,
            key: "cpr",
            label: "Perform CPR",
            item: "",
            locked_message: "Control bleeding first",
            start: cpr_minigame_start
        }
    ];
    return _definitions;
}

function treatment_definition(_id) {
    var _definitions = treatment_definitions();
    for (var _i = 0; _i < array_length(_definitions); ++_i) {
        if (_definitions[_i].id == _id) return _definitions[_i];
    }
    return undefined;
}

function treatment_npc_cpr_reaction(_owner) {
    return variable_instance_exists(_owner, "cpr_reaction") ? _owner.cpr_reaction : CprReaction.NONE;
}

function treatment_options(_owner) {
    var _options = [];
    var _patient = patient_id_from_npc(_owner);
    var _definitions = treatment_definitions();
    for (var _i = 0; _i < array_length(_definitions); ++_i) {
        var _definition = _definitions[_i];
        var _treatment = _definition.id;
        var _status = PatientTreatmentStatus.READY;
        if (_patient != "") {
            _status = patient_treatment_status(_patient, _treatment);
            if (_status == PatientTreatmentStatus.UNAVAILABLE) continue;
        } else {
            switch (_treatment) {
                case PatientTreatment.TOURNIQUET:
                    if (!variable_instance_exists(_owner, "can_use_tourniquet") || !_owner.can_use_tourniquet) continue;
                    break;
                case PatientTreatment.CPR:
                    if (treatment_npc_cpr_reaction(_owner) == CprReaction.NONE) continue;
                    break;
                default:
                    continue;
            }
        }

        var _option = new DialogueAction(_definition.label, true);
        _option.treatment = _treatment;
        if (_status == PatientTreatmentStatus.COMPLETE) {
            _option.disabled_message = "Already completed";
        } else if (_status == PatientTreatmentStatus.LOCKED) {
            _option.disabled_message = variable_struct_exists(_definition, "locked_message")
                ? _definition.locked_message : "Complete the previous treatment first";
            if (_patient != "" && patient_get_state(_patient).definition.locked_message != "") {
                _option.disabled_message = patient_get_state(_patient).definition.locked_message;
            }
        } else if (_status != PatientTreatmentStatus.REJECT && _definition.item != "" && !inventory_has(_definition.item)) {
            _option.disabled_message = _definition.missing_item;
        }
        _option.disabled = _option.disabled_message != "";
        if (_option.disabled) {
            _option.text += _patient == "" ? " (need one)" : " (" + _option.disabled_message + ")";
        }
        array_push(_options, _option);
    }
    return _options;
}

function treatment_dialogue_result(_owner, _treatment) {
    var _definition = treatment_definition(_treatment);
    if (is_undefined(_definition)) return DialogueResult.ACTION_CLOSE;
    if (patient_id_from_npc(_owner) == "" && variable_struct_exists(_definition, "npc_dialogue_result")) {
        return _definition.npc_dialogue_result;
    }
    return DialogueResult.ACTION_CLOSE;
}

function treatment_start(_owner, _treatment, _reject_cpr) {
    if (!instance_exists(_owner) || is_undefined(treatment_definition(_treatment))) return false;
    var _patient = patient_id_from_npc(_owner);
    if (_patient != "" && patient_treatment_status(_patient, _treatment) == PatientTreatmentStatus.REJECT) {
        ui_show_toast(patient_get_state(_patient).definition.rejection_message, 3);
        return true;
    }
    if (_patient != "" && !patient_can_treat(_patient, _treatment)) return false;
    if (_patient == "" && _treatment == PatientTreatment.CPR) {
        var _reaction = treatment_npc_cpr_reaction(_owner);
        if (_reaction == CprReaction.REJECT) {
            _reject_cpr(_owner);
            return true;
        }
        if (_reaction != CprReaction.NEEDS) return false;
    }
    var _definition = treatment_definition(_treatment);
    if (_definition.item != "" && !inventory_has(_definition.item)) {
        ui_show_toast(_definition.missing_item);
        return false;
    }
    var _start = _definition.start;
    return _start(_owner);
}
