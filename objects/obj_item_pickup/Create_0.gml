// Temporary floor pickup. Replace item_icon_sprite when a real item sprite is ready.
item_id = "tourniquet";
item_label = "Tourniquet";
item_icon_sprite = -1;
pickup_radius = 44;
interaction_range = pickup_radius; // synced from pickup_radius every step
can_interact = true;
depth = -y;

// Room-space rectangle used for mouse hover (matches Draw_0).
get_hover_bounds = function() {
    if (item_icon_sprite != -1 && item_icon_sprite != noone && sprite_exists(item_icon_sprite)) {
        var _left = x - sprite_get_xoffset(item_icon_sprite);
        var _top = y - sprite_get_yoffset(item_icon_sprite);
        return [_left, _top, _left + sprite_get_width(item_icon_sprite), _top + sprite_get_height(item_icon_sprite)];
    }
    return [x - 14, y - 10, x + 14, y + 10]; // placeholder box
};

// Called by obj_player when this is clicked while in range.
interact = function() {
    if (inventory_add(item_id, item_label, item_icon_sprite, 1)) {
        stress_timer_reset();
        global.inventory_input_consumed = true;
        ui_show_toast("Picked up " + item_label);
        if (item_id == TOURNIQUET_ITEM_ID) todo_complete("find_tourniquet", false);
        instance_destroy();
    }
};
