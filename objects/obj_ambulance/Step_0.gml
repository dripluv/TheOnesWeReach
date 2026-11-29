depth = -bbox_bottom;
patient_evacuation_sync();

if (lights_on) {
    flash_clock += delta_time / 1000000;
    var _period = max(0.02, flash_seconds);
    flash_state = floor(flash_clock / _period) mod 2;
    sprite_index = (flash_state == 0) ? sprite_lights_a : sprite_lights_b;
} else {
    sprite_index = sprite_lights_off;
}
