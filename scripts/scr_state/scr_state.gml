function GameState_Create(_config, _definitions) {
    return {
        elapsed_time: 0,
        stress: 20,
        inventory: [],
        selected_item: "",
        flags: {},
        events: {},
        player: { x: 520, y: 440, facing: "down" },
        npcs: {},
        placements_initialized: false,
        dialogue_history: {},
        ending_requested: false,
        ending_reason: ""
    };
}

function State_ModifyStress(_state, _config, _amount) {
    _state.stress = clamp(_state.stress + _amount, _config.stress_min, _config.stress_max);
    return _state.stress;
}

function State_SetFlag(_state, _id, _value) {
    struct_set(_state.flags, _id, _value);
}

function State_GetFlag(_state, _id) {
    return struct_exists(_state.flags, _id) ? struct_get(_state.flags, _id) : false;
}

function State_TriggerEvent(_state, _id) {
    struct_set(_state.events, _id, true);
}

function State_GetEvent(_state, _id) {
    return struct_exists(_state.events, _id) ? struct_get(_state.events, _id) : false;
}

function Inventory_Has(_state, _id) {
    for (var i = 0; i < array_length(_state.inventory); ++i) {
        if (_state.inventory[i] == _id) return true;
    }
    return false;
}

function Inventory_Add(_state, _definitions, _id) {
    if (!struct_exists(_definitions.items, _id)) return false;
    if (Inventory_Has(_state, _id)) return true;
    array_push(_state.inventory, _id);
    if (_state.selected_item == "") _state.selected_item = _id;
    return true;
}

function Inventory_Remove(_state, _id) {
    for (var i = 0; i < array_length(_state.inventory); ++i) {
        if (_state.inventory[i] == _id) {
            array_delete(_state.inventory, i, 1);
            if (_state.selected_item == _id) {
                _state.selected_item = array_length(_state.inventory) > 0 ? _state.inventory[0] : "";
            }
            return true;
        }
    }
    return false;
}

function Inventory_Select(_state, _id) {
    if (!Inventory_Has(_state, _id)) return false;
    _state.selected_item = _id;
    return true;
}

function GameState_Clone(_state) {
    return variable_clone(_state, 100);
}
