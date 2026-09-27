if (hovered) {
    draw_sprite_stretched_ext(spr_interaction_highlight_placeholder, 0,
        x - hover_width * 0.5, y - hover_height * 0.5,
        hover_width, hover_height,
        in_range ? c_white : make_colour_rgb(190, 198, 202), in_range ? 0.9 : 0.5);
}

if (sprite_index != -1) draw_self();
else draw_sprite(spr_ui_world_missing_placeholder, 0, x, y);

draw_set_colour(c_white);
draw_set_halign(fa_center);
if (global.game.config.debug_mode && global.game.debug_show) draw_text(x, y + 18, display_name);
if (hovered) {
    draw_set_colour(in_range ? make_colour_rgb(255, 236, 158) : make_colour_rgb(195, 204, 208));
    draw_text(x, y + 40, in_range ? "Click to interact" : "Too far away");
}
draw_set_halign(fa_left);
draw_set_colour(c_white);
