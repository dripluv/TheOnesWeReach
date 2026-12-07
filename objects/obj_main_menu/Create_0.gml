/// Main menu

#macro MENU_PLAY_ROOM  rm_apartment_base

menu_time = 0;


menu_title = "The Ones We Reach";
menu_team = "Team Charisma";
menu_left_characters  = [MayaWorld, JacobWorld, LilyWorld];   // outer -> inner
menu_right_characters = [EthanWorld, TinaWorld, CalebWorld];  // inner -> outer
menu_ambulance_sprite = AmbulanceAnimation;  // 2 frames: lights flash
menu_player_sprite = PlayerWorldDownIdle;
menu_character_scale = 4;
menu_ambulance_scale = 4;
menu_player_scale = 5;

// buttons
menu_buttons = [
    { label: "Play",     action: "play" },
    { label: "Tutorial", action: "tutorial" },
    { label: "Quit",     action: "quit" }
];
menu_button_rects = []; 
menu_selected = 0;        
menu_last_mouse_x = -1;
menu_last_mouse_y = -1;
menu_leaving = false;    
menu_secret_code = "SKIP";
menu_secret_progress = 0;
menu_fade = 1;           

// temporary tutorial
tutorial_open = false;
tutorial_page = 0;
tutorial_button_rects = {};   
tutorial_pages = [
    {
        title: "Stress",
        lines: [
            "The bar in the top-left corner is your stress (0 - 100).",
            "It goes UP when you stand around doing nothing, repeat questions you already asked, or lose a patient.",
            "It goes DOWN when you treat someone well and when patients survive.",
            "The higher it gets, the harder everything becomes: your walk slows, people's words blur and scramble, and your hands get shakier.",
            "If it hits 100 you have a breakdown."
        ]
    },
    {
        title: "Things to look out for",
        lines: [
            "Don't stand around: after about 15 seconds without doing anything, stress starts creeping up.",
            "Open your clipboard (to-do list) to see what you still need to do.",
            "Hover over people and items to highlight them, then left-click to talk or pick up. Get close first.",
            "Pay attention to what people tell you. Your choices in conversation decide who you can help.",
        ]
    }
];

// helpers
menu_activate = function(_action) {
    audio_play_sfx(snd_ui_click);
    switch (_action) {
        case "play":
        case "skip":
            global.patient_runtime_state = undefined;
            dialogue_story_reset();
            todo_clear();
            todo_set_open(false);
            global.todo_anim = 0;
            global.intro_done = false;
            global.intro_playing = false;
            global.game_time = 0;
            global.stress_timer_paused = false;
            stress_timer_reset();
            global.player_stress = STRESS_START;
            global.dialogue_asked = {};
            global.inventory = [];
            shift_reset();
            opening_tutorial_reset();
            if (_action == "skip") {
                global.intro_done = true;
                global.opening_tutorial.completed = true;
                todo_add("talk_to_tina", "Talk to Tina to see how to help", false, TodoPriority.URGENT);
                global.todo_unseen = true;
            }
            menu_leaving = true;
            break;
        case "tutorial":
            tutorial_open = true;
            tutorial_page = 0;
            break;
        case "quit":
            game_end();
            break;
    }
};

tutorial_close = function() {
    audio_play_sfx(snd_ui_click);
    tutorial_open = false;
};

tutorial_next = function() {
    if (tutorial_page < array_length(tutorial_pages) - 1) {
        audio_play_sfx(snd_ui_click);
        tutorial_page++;
    }
    else tutorial_close();
};

tutorial_back = function() {
    if (tutorial_page > 0) {
        audio_play_sfx(snd_ui_click);
        tutorial_page--;
    }
};


menu_point_in = function(_mx, _my, _r) {
    return is_array(_r) && _mx >= _r[0] && _mx <= _r[2] && _my >= _r[1] && _my <= _r[3];
};
