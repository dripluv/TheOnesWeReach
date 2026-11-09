/// Main menu

#macro MENU_PLAY_ROOM  SpriteExampleRoom   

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
    },
    {
        title: "Tourniquet Game",
        lines: [
            "Find a tourniquet, then choose \"Use Tourniquet\" when talking to someone.",
            "1. Position: use W / S to slide the strap onto the green area above the bleeding, then press E to lock it in.",
            "2. Tighten: hold the left mouse button and circle around the rod. Clockwise tightens; counterclockwise loosens. Press E in the green zone.",
            "Higher stress makes the strap drift and the target smaller, so stay calm.",
            "R restarts the attempt, Esc cancels."
        ]
    }
];

// helpers
menu_activate = function(_action) {
    switch (_action) {
        case "play":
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
    tutorial_open = false;
};

tutorial_next = function() {
    if (tutorial_page < array_length(tutorial_pages) - 1) tutorial_page++;
    else tutorial_close();
};

tutorial_back = function() {
    if (tutorial_page > 0) tutorial_page--;
};


menu_point_in = function(_mx, _my, _r) {
    return is_array(_r) && _mx >= _r[0] && _mx <= _r[2] && _my >= _r[1] && _my <= _r[3];
};
