/// Dialogue data types and the project's central dialogue dictionary.

enum DialogueResult {
    AUTO_CLOSE = -1,
    CANCEL = -2,
    ACTION_CLOSE = -3,
    TOURNIQUET = -4
}

// The default GameMaker font omits some typographic punctuation. Preserve the
// writer's source text, but render punctuation supported by the default font.
function DialogueDisplayText(_text) {
    var _result = string(_text);
    _result = string_replace_all(_result, "‘", chr(39));
    _result = string_replace_all(_result, "’", chr(39));
    _result = string_replace_all(_result, "“", chr(34));
    _result = string_replace_all(_result, "”", chr(34));
    _result = string_replace_all(_result, "—", "-");
    _result = string_replace_all(_result, "–", "-");
    _result = string_replace_all(_result, "…", "...");
    return _result;
}

// ---- STRESS IN DIALOGUE ----
// Plain string option         -> no stress change.
// new DialogueOption(text, n) -> changes stress by n the FIRST time it's picked
//                                (+ = poor choice / wasted time, - = helpful).
//                                Picking the same question again adds STRESS_REPEAT_QUESTION.
// new DialogueAction(text, closes, n) -> same, for [bracketed] actions (no repeat penalty).
// DialogueStress(new DialogueText(...), n) -> changes stress by n whenever that line is shown.

function DialogueOption(_label, _stress = 0) constructor {
    text = DialogueDisplayText(_label);
    is_action = false;
    closes_conversation = false;
    stress = _stress;
    disabled = false;
    treatment = PatientTreatment.NONE;
    disabled_message = "";
}

function DialogueAction(_label, _closes_conversation = false, _stress = 0) constructor {
    text = DialogueDisplayText(_label);
    is_action = true;
    closes_conversation = _closes_conversation;
    stress = _stress;
    disabled = false;
    treatment = PatientTreatment.NONE;
    disabled_message = "";
}

function DialogueNoTreatments(_entry) {
    _entry.hide_treatments = true;
    return _entry;
}

function DialogueStress(_entry, _amount) {
    _entry.stress = _amount;
    return _entry;
} 

function DialogueText(_body, _option_1 = undefined, _option_2 = undefined, _option_3 = undefined, _option_4 = undefined) constructor {
    body = DialogueDisplayText(_body);
    stress = 0; // applied when this line is shown; set with DialogueStress()
    option_1 = _option_1;
    option_2 = _option_2;
    option_3 = _option_3;
    option_4 = _option_4;
}

function DialogueDatabase_Create() {
    return {
		
		#region tina dialogue
		tina_intro: DialogueNoTreatments(new DialogueText("Alright kid, I know you don't have any field experience, but the people need us. This hurricane really did a number on the apartment. If you have questions talk to me outside.",
		new DialogueAction("Got it", true))),
		
		tina_root: new DialogueText("Welcome to what's left of Riverside Apartments, kid. Do you want some instructions, or are you good on your own?",
		new DialogueOption("Where do I start?"), 
		new DialogueAction("Get to work", true)),
		
		tina_tutorial_1: new DialogueText("Talk to the residents to get an idea of who needs help and where they might be.",
		new DialogueOption("Keep talking."), 
		new DialogueAction("Get to work", true)),
		
		tina_tutorial_2: new DialogueText("Go find people to treat.",
		new DialogueOption("Keep talking."), 
		new DialogueAction("Get to work", true)),
		
		tina_tutorial_3: new DialogueText("Assess the patient's status and get them stabilized. Rinse and repeat.",
		new DialogueOption("Keep talking."), 
		new DialogueAction("Get to work", true)),
		
		//highlight stress tracker here
		tina_tutorial_4: new DialogueText("Try not to freak out too much. The more stressed you are, the more likely you are to screw up.",
		new DialogueOption("Keep talking."), 
		new DialogueAction("Get to work", true)),
		
		//highlight timer here
		tina_tutorial_5: new DialogueText("Remember: the longer you spend talking to the residents or treating one patient, the longer someone else might be bleeding out. Use your time wisely.",
		new DialogueAction("Get to work")),
		
		tina_repeat_prompt: new DialogueText("Do you want me to repeat your instructions?", "Yes", new DialogueAction("Get back to work", true)),
		
		#endregion tina dialogue
		
		#region jacob dialogue
		
		//implement mechanical tutorial here
		jacob_root: new DialogueText("Are you a doctor? Please, I need your help.",
		new DialogueOption("How are you feeling?", 2), // wasted time
		new DialogueOption("Have you seen anyone else who is injured?", 2), // wasted time
		new DialogueOption("Does anyone else out here need me?", 3), // wasted time and he implied you aren't doing enough
		new DialogueAction("Get back to work", true)),
		
		jacob_tutorial_1: new DialogueText("Ah, a bit better, with you here. My old nerves aren’t built for days like this one. I’ll bet you know just how to handle it, though. I’ll bet you see days like this all the time.",
		new DialogueAction("Back to questions")),
		
		jacob_tutorial_2: new DialogueText("I don’t know. I haven’t seen Maya out here, she’s my neighbor’s daughter. Real sweet, you know, I remember when they all moved in... I hope she’s alright.",
		new DialogueAction("Back to questions")),
		
		jacob_tutorial_3: new DialogueText("Well, shouldn’t you just assume everyone might need you? I suppose if you’re asking my opinion, I think you should check on Ethan, the youngest Schaefer. I’m certainly glad to see him alive and well, but he’s probably a tad frightened.",
		new DialogueAction("Back to questions")),
		
		#endregion jacob dialogue
		
		#region lily dialogue
		// lily conversation 1
		lily_root: new DialogueText("Oh my goodness are you a doctor? Please, you have to help my daughter, Maya, she’s still in there, she needs help",
		new DialogueOption("Do you know where she is?", -3),          // useful lead
		new DialogueOption("Do you know what happened to her?", 3),   // she doesn't know - wasted time
		new DialogueOption("Are you alright?", 2),                    // she's fine, wants you to go
		new DialogueAction("Get back to work", true)),
		
		lily_root_1: new DialogueText("I, I don’t know, she just left the apartment to go see Ethan— I don’t know if she made it there. To the Schaefer apartment, I mean. She might still be in the hallway. I don’t even know if she made it to the elevator. Please, I need to know if she’s okay.",
		new DialogueAction("Back to questions")),
		
		lily_root_2: new DialogueText("No I don’t know what happened to her, I’m out here and she’s—she’s still in there, please, you have to help her, she’s my only daughter",
		new DialogueAction("Back to questions")),
		
		lily_root_3: new DialogueText("I’m fine! I’m fine, I’m barely hurt, I just need you to help my daughter!",
		new DialogueAction("Back to questions")),
		
		lily_root_passive: new DialogueText("Please, you have to help my daughter."),
		
		//lily conversation 2
		lily_maya_lived: new DialogueText("You’re back! Is she okay? Is Maya okay?",
		new DialogueOption("She’ll be alright. I got her stabilized.", -5)),
		
		lily_maya_lived_1: new DialogueText("Oh, thank you, thank God, thank you so much, where is she? Can I see her?",
		"She’s on a gurney near the ambulance. We’ll take her to the hospital when the roads are clear."),

		lily_maya_lived_2: DialogueStress(new DialogueText("Oh, bless you, thank you so much!"), -5),
		
		lily_maya_lived_passive: new DialogueText("Thank you, oh, thank you so much!"),
		
		lily_maya_died: new DialogueText("You’re back! Is she okay? Is Maya okay?",
		"I’m so sorry. I wasn’t able to save her."),
		
		lily_maya_died_1: new DialogueText("Oh, no. No, no no no. No, no she’s not— she isn’t—",
		"Her injuries were too severe. By the time I got to her, she had bled out internally. I’m so sorry."),
		
		lily_maya_died_2: DialogueStress(new DialogueText("No, no, Maya, no, please, no...."), 5),
		
		lily_maya_died_passive: new DialogueText("Maya..."),
		
		#endregion lily dialogue
		
		#region ethan dialogue
		
		//ethan conversation 1
		ethan_root: new DialogueText("Why won’t any of you DO SOMETHING?",
		new DialogueOption("Are you alright?", 2),                          // he's fine - wasted time
		new DialogueOption("Do you know where I can find Maya Nguyen?", 3), // he doesn't know
		new DialogueOption("Is there anyone you’re looking for?", -2),      // gets you to Caleb
		new DialogueAction("Get back to work", true)),
		
		ethan_root_1: new DialogueText("I’m FINE. It’s Caleb who needs help!",
		new DialogueAction("Back to questions")),
		
		ethan_root_2: new DialogueText("I don’t know! I don’t— will someone please just go help Caleb? Or at least let me go in there and get him!",
		new DialogueAction("Back to questions")),
		
		ethan_root_3: new DialogueText("My brother, Caleb, he wouldn’t wake up and I couldn’t carry him, just PLEASE HELP HIM",
		new DialogueOption("Where is he?", -5)),                            // solves where to go
		
		ethan_root_3_response: new DialogueText("Our apartment’s on the second floor, we were in the kitchen when it— when the building collapsed, he won’t wake up, will you just go help him already!?",
		new DialogueAction("Back to questions")),
		
		ethan_root_passive: new DialogueText("Why aren’t you going to help my brother?"),
		
		//ethan conversation 2
		ethan_caleb_lived: new DialogueText("Is Caleb ok?",
		"He’s stable. Once we get him to the hospital, we’ll have a better idea of his chances."),
		
		ethan_caleb_lived_1: new DialogueText("You don’t— don’t you know if he’ll be okay? Why don’t you know if he’ll be okay?",
		"Once he’s in the hospital, we’ll be able to do more tests to know how bad the injury was."),
		
		ethan_caleb_lived_2: new DialogueText("Where is he?",
		"Near the ambulance."),

		ethan_caleb_lived_3: DialogueStress(new DialogueText("Ethan goes to Caleb."), -5),
		
		ethan_caleb_lived_passive: new DialogueText("Ethan is focused on his brother."),
		
		ethan_caleb_died: new DialogueText("Is Caleb ok?",
		"I’m so sorry. I wasn’t able to save him."),
		
		ethan_caleb_died_1: new DialogueText("...",
		"His injuries were too severe. By the time I reached him, his heart had stopped. I’m so sorry."),
		
		ethan_caleb_died_2: DialogueStress(new DialogueText("You. You didn’t save him. YOU DIDN’T SAVE HIM? WHY COULDN’T YOU SAVE HIM! HE’S MY BROTHER, I CAN’T... WHY COULDN’T YOU SAVE HIM?!"), 10),
		
		ethan_caleb_died_passive: new DialogueText("Ethan won't speak to you."),
		
		#endregion ethan dialogue
		
		#region eli dialogue
		
		eli_root: new DialogueText("NIA! VIVI! CAN YOU HEAR ME? PLEASE, ARE YOU OKAY?",
		new DialogueOption("Are you alright?", 3),                          // he's fine - wasted time
		new DialogueOption("Who are you calling for?", 2),                  // names don't matter much
		new DialogueOption("Where are they?", -2),							// gets you to the girls
		new DialogueAction("Get back to work", true)),
		
		eli_root_1: new DialogueText("I'm fine, I'm fine, I'm okay, it's my daughters, NIA!! VIVI!!",
		new DialogueAction("Back to questions")),
		
		eli_root_2: new DialogueText("My daughters! It’s my daughters, I left them in there to get some supplies and and and the building just, just collapsed",
		new DialogueAction("Back to questions")),
		
		eli_root_3: new DialogueText("I think they’re in the apartment, still, apartment 301, they have to be okay, I can see our kitchen window right up there and it’s not even broken or anything, please get them out for me",
		new DialogueAction("Back to questions")),
		
		eli_root_passive: new DialogueText("NIA! VIVI! ANSWER ME!"),
		
		//eli second conversation
		eli_nia_lived: new DialogueText("You’re back! Did you find them? Are they okay?",
		new DialogueOption("They’re both going to be okay. Some minor injuries, but they’re mostly just scared.")),
		
		eli_nia_lived_1: new DialogueText("Oh, thank you, thank you, NIA!! VIVI!! I’M OVER HERE, SWEEHEARTS, IT’S OKAY",
		new DialogueAction("Get back to work", true)),
		
		eli_nia_lived_passive: new DialogueText("Oh, god, I’m never letting either of you out of my sight ever, ever again..."),
		
		eli_nia_died: new DialogueText("You’re back! Did you find them? Are they okay?",
		new DialogueOption("I’m so sorry. There was a mistake, and Nia’s vitals dropped. We weren’t able to save her.", 5)),
		
		eli_nia_died_1: new DialogueText("You… she… no… no, no, what mistake, what do you mean there was a mistake",
		new DialogueOption("I’m so sorry.", 5)),
		
		eli_nia_died_2: new DialogueText("No, no, Nia, Nia, baby, no, you— what have you done?",
		new DialogueAction("Get back to work", true)),
		
		eli_nia_died_passive: new DialogueText("You killed my daughter. You're a murderer.",
		new DialogueAction("Get back to work", true)),
		
		#endregion eli dialogue
		
		#region bella dialogue
		
		bella_root: new DialogueText("Bella May is crying too hard to speak.",
		new DialogueOption("Are you alright?", 5),                          // still crying
		new DialogueOption("Who are you looking for?", 5),                  // still crying
		new DialogueOption("Shh, it's okay. You're safe.", -2),				// gets you to her mom
		new DialogueAction("Get back to work", true)),
		
		bella_root_1: new DialogueText("Bella May is still crying.",
		new DialogueAction("Back to questions")),
		
		bella_root_2: new DialogueText("Bella May stops crying.",
		new DialogueOption("Who are you looking for?", -2)),
		
		bella_root_2_1: new DialogueText("... my mommy",
		new DialogueOption("Where is she?", -2)),
		
		bella_root_2_2: new DialogueText("She, she's still at home",
		new DialogueOption("Which apartment?", -2)),
		
		bella_root_2_3: new DialogueText("Um, it, it's three-oh-two.",
		new DialogueAction("Back to questions")),
		
		bella_root_passive: new DialogueText("Bella May is still crying."),
		
		// bella second conversation
		bella_charlotte_lived: new DialogueText("Is my mommy okay?",
		new DialogueOption("She's going to be okay.", -3)),
		
		bella_charlotte_lived_1: new DialogueText("Oh.",
		new DialogueOption("She’s on a bed near the ambulance. We’ll take her to the hospital when the roads are clear.", -3)),
		
		bella_charlotte_lived_2: new DialogueText("Okay...",
		new DialogueAction("Get back to work", true)),
		
		bella_charlotte_lived_passive: new DialogueText("Mommy..."),
		
		bella_charlotte_died: new DialogueText("Is my mommy okay?",
		new DialogueOption("I’m so sorry. I wasn’t able to save her.", 5)),
		
		bella_charlotte_died_1: new DialogueText("Oh.",
		new DialogueOption("She was really, really hurt. By the time I got to her, she had bled out. I’m so sorry.", 5)),
		
		bella_charlotte_died_2: new DialogueText("Bella May begins to cry.",
		new DialogueAction("Get back to work", true)),
		
		bella_charlotte_died_passive: new DialogueText("Bella May is crying too hard to speak."),
		
		#endregion bella dialogue	
		
		#region patient dialogue
		
		maya_root: new DialogueText("Maya's pulse is weak and she's bleeding out."),
		
		caleb_root: new DialogueText("Caleb's pulse is weak and he's bleeding heavily."),
		
		nia_root: new DialogueText("I'm bleeding...", 
		new DialogueOption("Where are you hurt?")),
		
		nia_root_1: new DialogueText("It, it's all over, look.",
		new DialogueAction("Leave her be", true)),
		
		vivian_root: new DialogueText("Everything hurts...",
		new DialogueAction("Leave her be", true)),
		
		charlotte_root: new DialogueText("Charlotte is bleeding out."),

		#endregion patient dialogue
		
		
		#region cpr rejections
		// Shown when the player tries CPR on someone whose cpr_reaction is CprReaction.REJECT.
		// No options = the line closes by itself. The stress is added every time it's shown.
		cpr_reject_generic: DialogueStress(new DialogueText("Whoa, what are you doing?! I'm breathing, I'm talking to you! Get off me and go help someone who actually needs it."), STRESS_CPR_REJECTED),
		
		tina_cpr_reject: DialogueStress(new DialogueText("Hey! Hands off, kid. Do I look like I'm in cardiac arrest? Pushing on a chest that doesn't need it can crack ribs. Think before you act."), STRESS_CPR_REJECTED),
		
		lily_cpr_reject: DialogueStress(new DialogueText("Stop! What are you doing?! I'm fine, I'm talking to you! Please... just go help someone who actually needs it."), STRESS_CPR_REJECTED),
		
		ethan_cpr_reject: DialogueStress(new DialogueText("Back OFF! I'm awake and breathing, man. You could've hurt me. Use your freaking head before you start pushing on people."), STRESS_CPR_REJECTED),
		
		jacob_cpr_reject: DialogueStress(new DialogueText("Whoa, whoa, get off me! I'm conscious! I'm literally talking to you. Are you even paying attention?"), STRESS_CPR_REJECTED),
		
		eli_cpr_reject:  DialogueStress(new DialogueText("Woah, hey, get off me! It's my kids that need you, not me!"), STRESS_CPR_REJECTED),
		
		bella_cpr_reject:  DialogueStress(new DialogueText("Ow, stop it! That hurts!"), STRESS_CPR_REJECTED),
		
		#endregion cpr rejections
		
    };
}
