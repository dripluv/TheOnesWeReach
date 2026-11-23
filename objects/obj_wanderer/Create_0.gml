event_inherited();
display_name = "Resident";
config.display_name = display_name;
var _looks = [person1, person2, person3];
sprite_index = _looks[irandom(array_length(_looks) - 1)];
can_use_tourniquet = false;
cpr_reaction = CprReaction.NONE;

wander_radius = 2;
wander_speed = 1;
wander_wait_min = 1;
wander_wait_max = 4;
wander_home_x = x;
wander_home_y = y;
wander_wait = random_range(wander_wait_min, wander_wait_max);
is_moving = false;
target_x = x;
target_y = y;

dialogue_method = function(_speaker) {
    call_dialogue("wanderer_mess", 0.03, 1.2);
};
config.dialogue_method = dialogue_method;
