config = new CharacterConfig("Character", undefined);
display_name = config.display_name;
dialogue_method = config.dialogue_method;
tile_size = config.tile_size;
move_speed = config.move_speed;
interaction_range = config.interaction_range;
highlight_near = config.highlight_near;
highlight_far = config.highlight_far;
highlight_scale = config.highlight_scale;
can_interact = config.can_interact;

// Character origins represent their feet and must stay at tile centers.
// Room instances are also centered, but this keeps duplicated/new characters safe.
x = floor(x / tile_size) * tile_size + tile_size * 0.5;
y = floor(y / tile_size) * tile_size + tile_size * 0.5;

idle_sprites = [noone, noone, noone, noone];
walk_sprites = [noone, noone, noone, noone];
facing = FaceDirection.DOWN;
walk_frame = 0;
is_moving = false;

apply_character_config = function(_config) {
    config = _config;
    display_name = config.display_name;
    dialogue_method = config.dialogue_method;
    tile_size = config.tile_size;
    move_speed = config.move_speed;
    interaction_range = config.interaction_range;
    highlight_near = config.highlight_near;
    highlight_far = config.highlight_far;
    highlight_scale = config.highlight_scale;
    can_interact = config.can_interact;
};

interact = function() {
    if (is_callable(dialogue_method)) {
        dialogue_method(id);
    } else {
        ui_show_toast(display_name + ": dialogue_method is not set");
    }
};
