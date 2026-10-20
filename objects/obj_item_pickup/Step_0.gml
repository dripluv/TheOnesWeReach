depth = -y;

if (dialogue_is_active() || dialogue_input_consumed()) exit;

var _player = instance_find(obj_player, 0);
if (_player == noone || point_distance(x, y, _player.x, _player.y) > pickup_radius) exit;

if (keyboard_check_pressed(ord("E"))) {
    if (inventory_add(item_id, item_label, item_icon_sprite, 1)) {
        stress_timer_reset();
        global.inventory_input_consumed = true;
        ui_show_toast("Picked up " + item_label);
        instance_destroy();
    }
}
