// Default tourniquet pickup; room creation code can configure other item types.
item_id = "tourniquet";
item_label = "Tourniquet";
item_icon_sprite = TourniquetItem;
pickup_radius = 44;
interaction_range = pickup_radius; 
can_interact = true;
depth = -y;

// --- Respawn after use ---------------------------------------------------
respawn_on_use = true;
waiting_for_use = false;   // true while hidden, waiting for the item to be used
held_count_after_pickup = 0;


pickup_hide_until_used = function() {
    waiting_for_use = true;
    held_count_after_pickup = inventory_count(item_id);
    can_interact = false;
    visible = false;
};


pickup_respawn = function() {
    waiting_for_use = false;
    held_count_after_pickup = 0;
    can_interact = true;
    visible = true;
};


get_hover_bounds = function() {
    if (item_icon_sprite != -1 && item_icon_sprite != noone && sprite_exists(item_icon_sprite)) {
        var _left = x - sprite_get_xoffset(item_icon_sprite);
        var _top = y - sprite_get_yoffset(item_icon_sprite);
        return [_left, _top, _left + sprite_get_width(item_icon_sprite), _top + sprite_get_height(item_icon_sprite)];
    }
    return [x - 14, y - 10, x + 14, y + 10]; 
};


interact = function() {
    if (inventory_add(item_id, item_label, item_icon_sprite, 1)) {
        audio_play_sfx(snd_pickup);
        stress_timer_reset();
        global.inventory_input_consumed = true;
        ui_show_toast("Picked up " + item_label);
        if (item_id == TOURNIQUET_ITEM_ID) todo_complete("find_tourniquet", false);
        var _respawn = is_undefined(respawn_on_use) ? (item_id == TOURNIQUET_ITEM_ID) : respawn_on_use;
        if (_respawn) {
            pickup_hide_until_used();
        } else {
            instance_destroy();
        }
    }
};
