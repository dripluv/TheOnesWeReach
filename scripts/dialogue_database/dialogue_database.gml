/// Dialogue data types and the project's central dialogue dictionary.

function DialogueText(_body, _option_1 = undefined, _option_2 = undefined, _option_3 = undefined) constructor {
    body = string(_body);
    option_1 = _option_1;
    option_2 = _option_2;
    option_3 = _option_3;
}

function DialogueDatabase_Create() {
    return {
        npc1_root: new DialogueText(
            "Choose a dialogue branch. This is coding demo",
            "Two-choice branch",
            "One-choice branch",
            "Timed ending"
        ),

		visual_npc_root: new DialogueText(
			"Choose a dialogue branch. This is visual demo",
			"Two-choice branch",
			"One-choice branch",
			"Timed ending"
		),

		npc1_branch_two: new DialogueText(
            "This branch tests two choices.",
            "Go to ending one",
            "Go to ending two"
        ),
        npc1_branch_one: new DialogueText(
            "This branch tests one choice.",
            "Go to ending three"
        ),

		npc1_ending_1: new DialogueText("Ending one reached.", "Exit"),
		npc1_ending_2: new DialogueText("Ending two reached.", "Exit"),
		npc1_ending_3: new DialogueText("Ending three reached.", "Exit"),
		npc1_ending_4: new DialogueText("Ending four closes automatically after two seconds.")
    };
}
