if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _game = global.game;
draw_self();
var _remaining = max(0, _game.config.game_duration - _game.state.elapsed_time);
var _minutes = floor(_remaining / 60);
var _seconds = floor(_remaining) mod 60;
var _text = string(_minutes) + ":" + (_seconds < 10 ? "0" : "") + string(_seconds);
draw_set_colour(_game.state.ending_requested ? make_colour_rgb(240, 141, 116) : make_colour_rgb(236, 230, 211));
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(x, y, _text);
draw_set_halign(fa_left);
draw_set_valign(fa_top);


