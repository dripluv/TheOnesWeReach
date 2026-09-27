if (room != rm_gameplay) exit;
var _game = global.game;
var _movement_allowed = !_game.state.ending_requested
    && (_game.ui_popup == UiPopup.NONE
        || (_game.ui_popup == UiPopup.SETTINGS && _game.config.movement_in_settings));

var _moving = false;
if (_movement_allowed) {
    var _dx = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _dy = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    if (_dx != 0 || _dy != 0) {
        _moving = true;
        var _length = point_distance(0, 0, _dx, _dy);
        var _seconds = delta_time / 1000000;
        _dx = (_dx / _length) * _game.config.player_speed * _seconds;
        _dy = (_dy / _length) * _game.config.player_speed * _seconds;
        x = clamp(x + _dx, 24, _game.config.world_width - 24);
        y = clamp(y + _dy, 32, _game.config.world_height - 16);
        if (abs(_dx) > abs(_dy)) facing = _dx > 0 ? "right" : "left";
        else facing = _dy > 0 ? "down" : "up";
    }
}

_game.state.player.x = x;
_game.state.player.y = y;
_game.state.player.facing = facing;
var _map = _moving ? _game.player_sprites.walk : _game.player_sprites.idle;
var _sprite = struct_get(_map, facing);
if (sprite_index != _sprite) { sprite_index = _sprite; image_index = 0; }
image_speed = 0;
if (_moving) image_index = (image_index + delta_time / 1000000 * 8) mod sprite_get_number(_sprite);
else image_index = 0;
