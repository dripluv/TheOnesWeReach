if (!instance_exists(target)) target = instance_find(obj_player, 0);

if (instance_exists(target)) {
    var _camera = view_camera[0];
    var _view_w = camera_get_view_width(_camera);
    var _view_h = camera_get_view_height(_camera);
    var _wanted_x = target.x - _view_w * 0.5;
    var _wanted_y = target.y - _view_h * 0.5;
    var _next_x = lerp(camera_get_view_x(_camera) - shake_x, _wanted_x, follow_lerp);
    var _next_y = lerp(camera_get_view_y(_camera) - shake_y, _wanted_y, follow_lerp);
    if (pixel_snap) {
        _next_x = round(_next_x);
        _next_y = round(_next_y);
    }
    _next_x = clamp(_next_x, 0, max(0, room_width - _view_w));
    _next_y = clamp(_next_y, 0, max(0, room_height - _view_h));
    var _shake = stress_shake_amount();
    shake_x = random_range(-_shake, _shake);
    shake_y = random_range(-_shake, _shake);
    if (pixel_snap) {
        shake_x = round(shake_x);
        shake_y = round(shake_y);
    }
    camera_set_view_pos(_camera, _next_x + shake_x, _next_y + shake_y);
}
