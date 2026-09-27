if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
draw_self();
var _bounds = UI_InstanceBounds(id);
var _ratio = clamp((_game.state.stress - _game.config.stress_min) / max(1, _game.config.stress_max - _game.config.stress_min), 0, 1);
var _left = _bounds.left + 18;
var _right = _bounds.right - 18;
var _top = y + 10;
draw_sprite_stretched(spr_ui_stress_track_placeholder, 0, _left, _top, _right - _left, 16);
draw_sprite_stretched(spr_ui_stress_fill_placeholder, 0, _left + 2, _top + 2, max(0, (_right - _left - 4) * _ratio), 12);
draw_set_colour(make_colour_rgb(236, 230, 211));
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(x, y - 15, "STRESS  " + string(_game.state.stress) + "/" + string(_game.config.stress_max));
draw_set_halign(fa_left);
draw_set_valign(fa_top);

