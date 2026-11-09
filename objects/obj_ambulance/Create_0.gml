/// Parked ambulance with flashing lights

lights_on     = true;
flash_seconds = 0.35;   // time each color stays on
glow          = true;
flip_x        = false;

sprite_lights_a   = AmbulanceFrame1;   
sprite_lights_b   = AmbulanceFrame2;   
sprite_lights_off = AmbulanceIdle;

image_speed = 0;
flash_clock = random(flash_seconds * 2);   
flash_state = 0;                           
depth = -bbox_bottom;                      
