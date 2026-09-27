if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
var _bounds = UI_InstanceBounds(id);
var _value = setting_id == "bgm" ? _game.settings.bgm : _game.settings.sfx;
draw_sprite_stretched(spr_ui_slider_track_placeholder, 0, _bounds.left, y - 6, _bounds.width, 12);
if (_value > 0) draw_sprite_stretched(spr_ui_slider_fill_placeholder, 0, _bounds.left + 4, y - 3, (_bounds.width - 8) * _value, 6);
var _handle_x = _bounds.left + 12 + (_bounds.width - 24) * _value;
draw_sprite(spr_ui_slider_knob_placeholder, 0, _handle_x, y);

