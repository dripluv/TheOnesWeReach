if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
if (role == "dim") {
    var _bounds = UI_InstanceBounds(id);
    draw_sprite_stretched(spr_ui_dimmer_placeholder, 0, _bounds.left, _bounds.top, _bounds.width, _bounds.height);
} else if (role == "title_backdrop" || role == "ending_backdrop") {
    var _bounds = UI_InstanceBounds(id);
    draw_sprite_stretched(role == "title_backdrop" ? spr_ui_title_backdrop_placeholder : spr_ui_ending_backdrop_placeholder,
        0, _bounds.left, _bounds.top, _bounds.width, _bounds.height);
} else {
    draw_self();
}

