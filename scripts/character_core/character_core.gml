/// Shared character configuration and small prototype helpers.

enum FaceDirection {
    DOWN  = 0,
    LEFT  = 1,
    RIGHT = 2,
    UP    = 3
}

function CharacterConfig(_name, _dialogue_method) constructor {
    display_name = argument_count > 0 ? _name : "Character";
    dialogue_method = argument_count > 1 ? _dialogue_method : undefined;
    tile_size = 32;
    move_speed = 4;
    interaction_range = 52;
    highlight_near = 96;
    highlight_far = 240;
    highlight_scale = 1.20;
    can_interact = false;
}

function character_cell_blocked(_moving_character, _target_x, _target_y) {
    var _wall_map = layer_tilemap_get_id("WorldWalls");

    if (_wall_map != -1
    && tilemap_get_at_pixel(
        _wall_map,
        _target_x,
        _target_y - ((_target_y > _moving_character.y) ? 17 : 0)
    ) != 0) {
        return true;
    }

    if (collision_rectangle(_target_x - 11, _target_y - 20, _target_x + 11, _target_y - 6, obj_character, false, true) != noone) return true;
    if (collision_rectangle(_target_x - 11, _target_y - 20, _target_x + 11, _target_y - 6, obj_debris, false, true) != noone) return true;
    if (collision_rectangle(_target_x - 11, _target_y - 20, _target_x + 11, _target_y - 6, obj_trashcan, false, true) != noone) return true;
    if (collision_rectangle(_target_x - 11, _target_y - 20, _target_x + 11, _target_y - 6, obj_grosstrashcan, false, true) != noone) return true;
    return false;
}

function character_find_interactable(_x, _y, _radius, _ignore) {
    var _list = ds_list_create();
    var _count = collision_circle_list(_x, _y, _radius, obj_character, false, true, _list, false);
    var _best = noone;
    var _best_distance = _radius + 1;

    for (var _i = 0; _i < _count; _i++) {
        var _candidate = _list[| _i];
        if (_candidate != _ignore && _candidate.can_interact) {
            var _distance = point_distance(_x, _y, _candidate.x, _candidate.y);
            if (_distance < _best_distance) {
                _best_distance = _distance;
                _best = _candidate;
            }
        }
    }

    ds_list_destroy(_list);
    return _best;
}

function ui_show_toast(_text, _seconds = 2.0) {
    global.toast_text = string(_text);
    global.toast_time = _seconds;
}

function dialogue_is_active() {
    return variable_global_exists("dialogue_manager")
        && instance_exists(global.dialogue_manager)
        && global.dialogue_manager.dialogue_active;
}

function dialogue_input_consumed() {
    return variable_global_exists("dialogue_manager")
        && instance_exists(global.dialogue_manager)
        && global.dialogue_manager.dialogue_input_consumed;
}
