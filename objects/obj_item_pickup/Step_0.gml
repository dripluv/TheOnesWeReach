depth = -y;
// Keep in sync in case pickup_radius is changed in instance creation code.
interaction_range = pickup_radius;
// Picking up is handled by obj_player's left-click (see interact() in Create).

// Respawn: while hidden, wait until the player has used the item
// (their count dropped below what it was right after picking this one up).
if (waiting_for_use && inventory_count(item_id) < held_count_after_pickup) {
    pickup_respawn();
}
