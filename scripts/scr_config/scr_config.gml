#macro DIALOGUE_CHOICE_LIMIT 3

enum GamePhase {
    TITLE,
    GAMEPLAY,
    ENDING
}

enum UiPopup {
    NONE,
    DIALOGUE,
    SETTINGS
}

function Config_Create() {
    return {
        base_width: 1366,
        base_height: 768,
        world_width: 2732,
        world_height: 1536,
        game_duration: 300,
        player_speed: 240,
        interaction_range: 96,
        stress_min: 0,
        stress_max: 100,
        dialogue_chars_per_second: 30,
        dialogue_choice_limit: DIALOGUE_CHOICE_LIMIT,
        debug_mode: true,
        movement_in_settings: false
    };
}

function Definitions_Create() {
    var _definitions = {
        items: { field_kit: { id: "field_kit", display_name: "Field Kit", icon_sprite: spr_item_field_kit_placeholder } },
        speakers: {}, npcs: {}, content_errors: []
    };
    Character_LoadAll(_definitions);
    return _definitions;
}

function Point_In_Rect(_x, _y, _left, _top, _right, _bottom) {
    return _x >= _left && _x <= _right && _y >= _top && _y <= _bottom;
}

