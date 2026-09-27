if (!variable_global_exists("game") || !instance_exists(global.game)) exit;
var _stress = global.game.state.stress;
draw_sprite_stretched(spr_ui_face_moods_placeholder, UI_FaceFrame(_stress),
    x - sprite_width * abs(image_xscale) * 0.5, y - sprite_height * abs(image_yscale) * 0.5,
    sprite_width * abs(image_xscale), sprite_height * abs(image_yscale));
