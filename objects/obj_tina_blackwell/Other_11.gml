// User Event 1: patient outcome determines the next conversation.


if (todo_complete("talk_to_tina")) intro_followup_tasks();
call_dialogue(current_dialogue, 0.04, 1.6);
current_dialogue = "tina_tutorial_1";

