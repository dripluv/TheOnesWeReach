/// Walk-over door

target_room  = noone; 
spawn_x      = -1;
spawn_y      = -1;
spawn_facing = -1;

fade_seconds = 0.35;   

depth = -y;
is_transitioning = false;
fade = 0;          
armed = false;     
                   
warned = false;   

dead_end_text = "The door is blocked by debris";


door_label = "";
outline_sprite = pulldoorOUTLINE;  

get_door_label = function() {
    if (door_label != "") return door_label;
    return room_display_name(target_room);
};


get_trigger_rect = function() {
    return [bbox_left, bbox_top, bbox_right, bbox_bottom];
};
