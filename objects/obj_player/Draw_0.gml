draw_self();
if (global.game.config.debug_mode && global.game.debug_show) {
    draw_set_halign(fa_center);
    draw_text(x, y + 12, "Player");
    draw_set_halign(fa_left);
}
