config = new CharacterConfig("Character", undefined);
display_name = config.display_name;
dialogue_method = config.dialogue_method;
tile_size = config.tile_size;
interaction_range = config.interaction_range;
highlight_near = config.highlight_near;
highlight_far = config.highlight_far;
highlight_scale = config.highlight_scale;
can_interact = config.can_interact;
portrait_sprite = config.portrait_sprite;

// Character origins represent their feet and must stay at tile centers.
// Room instances are also centered, but this keeps duplicated/new characters safe.
x = floor(x / tile_size) * tile_size + tile_size * 0.5;
y = floor(y / tile_size) * tile_size + tile_size * 0.5;

// Room-space rectangle the character is drawn in (matches Draw_0), used for mouse hover.
get_hover_bounds = function() {
    if (sprite_index == -1 || sprite_index == noone) return [x, y, x, y];
    var _scale = variable_instance_exists(id, "npc_visual_scale") ? npc_visual_scale : 1;
    var _w = sprite_get_width(sprite_index) * _scale;
    var _h = sprite_get_height(sprite_index) * _scale;
    var _left = x - _w * 0.5;
    var _top = y + 6 - _h;
    return [_left, _top, _left + _w, _top + _h];
};

interact = function() {
    if (is_callable(dialogue_method)) {
        dialogue_method(id);
    } else {
        ui_show_toast(display_name + ": dialogue_method is not set");
    }
};

dialogue = function(_key, _popup_speed = 0.04, _waiting_time = 2.0, _show_body = true) {
    if (!variable_global_exists("dialogue_manager") || !instance_exists(global.dialogue_manager)) {
        ui_show_toast("Dialogue manager is not available");
        return false;
    }
    return global.dialogue_manager.start_dialogue(id, _key, _popup_speed, _waiting_time, _show_body);
};

call_dialogue = function(_key, _popup_speed = 0.04, _waiting_time = 2.0, _show_body = true) {
    return dialogue(_key, _popup_speed, _waiting_time, _show_body);
};

dialogue_result = function(_key, _choice_index) {
    // Characters override this callback to implement their own branches.
};
