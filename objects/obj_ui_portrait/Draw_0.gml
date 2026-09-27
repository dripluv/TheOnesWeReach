if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _bounds = UI_InstanceBounds(id);
var _portrait = spr_ui_portrait_placeholder;
if (global.game.dialogue.active) {
    var _speaker = global.game.dialogue.node.speaker;
    if (struct_exists(global.game.definitions.speakers, _speaker)) _portrait = global.game.definitions.speakers[$ _speaker].portrait_sprite;
}
var _scale = min(_bounds.width / sprite_get_width(_portrait), _bounds.height / sprite_get_height(_portrait));
draw_sprite_ext(_portrait, 0,
    x - sprite_get_width(_portrait) * _scale * 0.5 + sprite_get_xoffset(_portrait) * _scale,
    y - sprite_get_height(_portrait) * _scale * 0.5 + sprite_get_yoffset(_portrait) * _scale,
    _scale, _scale, 0, c_white, 1);


