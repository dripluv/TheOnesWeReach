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

function DialogueImage(_entry, _sprite) {
    _entry.image = _sprite;
    return _entry;
}

function DialogueStress(_entry, _amount) {
    _entry.stress = _amount;
    return _entry;
} 

function DialogueText(_body, _option_1 = undefined, _option_2 = undefined, _option_3 = undefined, _option_4 = undefined, _option_5 = undefined, _option_6 = undefined) constructor {
    body = DialogueDisplayText(_body);
    stress = 0; // applied when this line is shown; set with DialogueStress()
    option_1 = _option_1;
    option_2 = _option_2;
    option_3 = _option_3;
    option_4 = _option_4;
    option_5 = _option_5;
    option_6 = _option_6;
}

function DialogueDatabase_Create() {
    return {
		caleb_saved_thanks_placeholder: DialogueNoTreatments(new DialogueText("Caleb is unconscious, but stable. He'll live, thanks to you.")),
		charlotte_saved_thanks_placeholder: DialogueNoTreatments(new DialogueText("Thank you for your help... I don't know what Bella May would do without me.")),
		maya_saved_thanks_placeholder: DialogueNoTreatments(new DialogueText("Thank you... for saving me.")),
		nia_saved_thanks_placeholder: DialogueNoTreatments(new DialogueText("It doesn't hurt anymore! Thank you")),
		vivian_saved_thanks_placeholder: DialogueNoTreatments(new DialogueText("Thank you for fixing everything!")),
		
		#region tina dialogue
		tina_intro: DialogueNoTreatments(new DialogueText("Welcome to what's left of Riverside Apartments, kid. I know you don't have any field experience, but the people need us.",
		new DialogueAction("I'm nervous.", true))),
		
        tina_practice_breath: DialogueNoTreatments(new DialogueText("Steady your breathing. Try it now: press 1, 2, 3, 4 as the dot reaches each number. Land 16 beats to continue. During the rescue, press B to breathe.")),
        tina_practice_gauze: DialogueNoTreatments(new DialogueText("To pack a wound, drag gauze from the bag onto a wound, then click repeatedly to pack. Pack all three wounds to continue. Take your time.")),
        tina_practice_cpr: DialogueNoTreatments(new DialogueText("To do CPR, press E or click as a peak reaches PRESS HERE. Fill the bar to continue.")),
        tina_practice_tourniquet: DialogueNoTreatments(new DialogueText("To apply a tourniquet, use W/S to position the strap in green, then E to lock. Hold left mouse and circle the rod clockwise. Press E when tightness is in green. Press R to retry if needed.")),

		tina_intro_remember: DialogueNoTreatments(new DialogueText("It's a real mess out there, so try to stay calm. Talk to me outside if you have any questions.")),

		
		tina_root: new DialogueText("Do you want some instructions, or are you good on your own?",
		new DialogueOption("Where do I start?"), 
		new DialogueAction("Explain Box Breathing"),
		new DialogueAction("Explain Tourniquets"),
		new DialogueAction("Explain Packing Gauze"),
		new DialogueAction("Explain CPR"),
		new DialogueAction("Get to work", true)),
		
		tina_tutorial_1: new DialogueText("Talk to the residents to get an idea of who needs help and where they might be.",
		new DialogueOption("Keep talking."),
		new DialogueAction("Get to work", true)),
		
		tina_box_breathing_1: DialogueImage(new DialogueText("Press B whenever you can move to breathe deep and calm down. In for four seconds, hold for four, out for four, hold for four.",
		new DialogueAction("Go on")), [BreathIn, BreathOut]),
		
		tina_box_breathing_2: DialogueImage(new DialogueText("A dot travels around the box. Each time it reaches a numbered marker, press that number on your keyboard: 1, 2, 3, 4, then around again. Hit it on time to reduce your stress. Press ESC to stop.",
		new DialogueAction("Go on")), [BreathIn, BreathOut]),
		
		tina_box_breathing_3: new DialogueText("Stress slows you down and screws you up, and box breathing will reduce those mistakes. However, the clock keeps running while you breathe, and someone else is always waiting.",
		new DialogueAction("Back to questions")),
		
		tina_tourniquet_1: DialogueImage(new DialogueText("A tourniquet is a strap that squeezes a limb to stop heavy bleeding. Make sure to pick one up from the ambulance and restock when you run out.",
		new DialogueAction("Go on")), TourniquetItem),
		
		tina_tourniquet_2: new DialogueText("Use W and S to move the strap onto the green area above the wound, then press E to lock it in. Hold the left mouse button and circle the rod clockwise to tighten. Keep the tightness bar inside the green window, then press E to submit",
		new DialogueAction("Go on")),
		
		tina_tourniquet_3: new DialogueText("Use it only for heavy bleeding that won't stop. You need to use them fast to save a life. However, if you use it on someone who doesn't need it, you might hurt them even worse.",
		new DialogueAction("Back to questions")),
		
		tina_gauze_1: DialogueImage(new DialogueText("Gauze packs a wound so the bleeding stops. Mild bleeding, not the kind that needs a tourniquet. Pick some up here first, always keep some on hand.",
		new DialogueAction("Go on")), GauzeItem),
		
		tina_gauze_2: new DialogueText("Drag a roll of gauze from the bag onto each of the three wounds, then click each wound to pack it. ESC to cancel.",
		new DialogueAction("Go on")),
		
		tina_gauze_3: new DialogueText("Packed wounds stabilize a patient, but use it on a patient who needs CPR or a tourniquet first, and they could die.",
		new DialogueAction("Back to questions")),
		
		tina_cpr_1: new DialogueText("CPR keeps a failing heart going. It isn't the first thing you do. Control the bleeding first, and only do it on someone who really needs it.",
		new DialogueAction("Go on")),
		
		tina_cpr_2: new DialogueText("Watch the heartbeat line. When a beat reaches the marker that says PRESS HERE, press E or click the left mouse button. Match the rhythm until the time runs out. ESC to cancel.",
		new DialogueAction("Go on")),
		
		tina_cpr_3: new DialogueText("It's often the last chance someone gets. If it fails, the patient doesn't make it, and if they don't need it, you could seriously injure them. Be sure before you start.",
		new DialogueAction("Back to questions")),
		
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
		
		#region wanderer dialogue
		
		wanderer_mess: DialogueNoTreatments(new DialogueText("This is a mess.")),
		
		wanderer_dying: DialogueNoTreatments(new DialogueText("No time, there's people dying.")),
		
		wanderer_work: DialogueNoTreatments(new DialogueText("Don't just stand there, get to work.")),
		
		#endregion wanderer dialogue
		
		#region resident dialogue
		
		resident_help: DialogueNoTreatments(new DialogueText("Why aren't you helping them?")),
		
		resident_save: DialogueNoTreatments(new DialogueText("You have to save them!")),
		
		resident_death: DialogueNoTreatments(new DialogueText("So much death and destruction...")),
		
		resident_touch: DialogueStress(new DialogueText("DON'T TOUCH ME DON'T TOUCH ME DON'T TOUCH ME"), 15),
		
		resident_hurts: DialogueStress(new DialogueText("IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HURTS IT HUR TS I T  HUR T S  I T  H U R T S  I T  H U R T S  I T  H U R T S  I T  H U R T S  I T  H U R T S  I T  H U R T S  I T  H U R T S  I T  H U R T S"), 15),
		
		resident_no_help: DialogueStress(new DialogueText("I DON'T WANT YOUR HELP!"), 15),
		
		#endregion resident dialogue
		
		#region jacob dialogue
		
		//implement mechanical tutorial here
		jacob_root: new DialogueText("Are you a doctor? Please, I need your help.",
		new DialogueOption("Are you hurt?", 8), // wasted time
		new DialogueOption("Have you seen anyone else who is injured?", 7), // wasted time
		new DialogueOption("Does anyone else out here need me?", 9), // wasted time and he implied you aren't doing enough
		new DialogueAction("Get back to work", true)),
		
		jacob_tutorial_1: new DialogueText("Ah, no, I think I... This is all so stressful, you know? I feel a bit better, with you here. My old nerves aren’t built for days like this one. I’ll bet you know just how to handle it, though. I’ll bet you see days like this all the time.",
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
		new DialogueOption("Do you know what happened to her?", 8),   // she doesn't know - wasted time
		new DialogueOption("Are you alright?", 7),                    // she's fine, wants you to go
		new DialogueAction("Get back to work", true)),
		
		lily_root_1: new DialogueText("I, I don’t know, she just left the apartment to go see Ethan— I don’t know if she made it there. To the Schaefer apartment, I mean. She might still be in the hallway. I don’t even know if she made it to the elevator. Please, I need to know if she’s okay.",
		new DialogueAction("Back to questions")),
		
		lily_root_2: new DialogueText("No I don’t know what happened to her, I’m out here and she’s—she’s still in there, please, you have to help her, she’s my only daughter",
		new DialogueAction("Back to questions")),
		
		lily_root_3: new DialogueText("I’m fine! I’m fine, I’m barely hurt, I just need you to help my daughter!",
		new DialogueAction("Back to questions")),
		
		lily_root_passive: new DialogueText("Please, you have to help my daughter."),
		
		//lily conversation 2
		lily_maya_lived: new DialogueText("Is she okay? Is Maya okay?",
		new DialogueOption("She’ll be alright. I got her stabilized.", -2)),
		
		lily_maya_lived_1: new DialogueText("Oh, thank you, thank God, thank you so much, where is she? Can I see her?",
		"She’s over by the ambulance. We’ll take her to the hospital for a proper examination when the roads are clear."),

		lily_maya_lived_2: DialogueStress(new DialogueText("Oh, bless you, thank you so much!"), -5),
		
		lily_maya_lived_passive: new DialogueText("Thank you, oh, thank you so much!"),
		
		lily_maya_died: DialogueStress(new DialogueText("Is she okay? Is Maya okay?",
		"I’m so sorry. I wasn’t able to save her."), 10),
		
		lily_maya_died_1: DialogueStress(new DialogueText("Oh, no. No, no no no. No, no she’s not— she isn’t—",
		"Her injuries were too severe. By the time I got to her, she had bled out. I’m so sorry."), 10),
		
		lily_maya_died_2: DialogueStress(new DialogueText("No, no, Maya, no, please, no...."), 10),
		
		lily_maya_died_passive: new DialogueText("Maya..."),
		
		#endregion lily dialogue
		
		#region ethan dialogue
		
		//ethan conversation 1
		ethan_root: new DialogueText("Why won’t any of you DO SOMETHING?",
		new DialogueOption("Are you alright?", 8),                          // he's fine - wasted time
		new DialogueOption("Do you know where I can find Maya Nguyen?", 8), // he doesn't know
		new DialogueOption("Is there anyone you’re looking for?", -2),      // gets you to Caleb
		new DialogueAction("Get back to work", true)),
		
		ethan_root_1: new DialogueText("I’m FINE. It’s Caleb who needs help!",
		new DialogueAction("Back to questions")),
		
		ethan_root_2: new DialogueText("I don’t know! I don’t— will someone please just go help Caleb? Or at least let me go in there and get him!",
		new DialogueAction("Back to questions")),
		
		ethan_root_3: new DialogueText("My brother, Caleb, he wouldn’t wake up and I couldn’t carry him, just PLEASE HELP HIM",
		new DialogueOption("Where is he?", -2)),                            // solves where to go
		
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
		
		ethan_caleb_died: DialogueStress(new DialogueText("Is Caleb ok?",
		"I’m so sorry. I wasn’t able to save him."), 10),
		
		ethan_caleb_died_1: DialogueStress(new DialogueText("...",
		"His injuries were too severe. By the time I reached him, his heart had stopped. I’m so sorry."), 10),
		
		ethan_caleb_died_2: DialogueStress(new DialogueText("You. You didn’t save him. YOU DIDN’T SAVE HIM? WHY COULDN’T YOU SAVE HIM! HE’S MY BROTHER, I CAN’T... WHY COULDN’T YOU SAVE HIM?!"), 25),
		
		ethan_caleb_died_passive: new DialogueText("Ethan won't speak to you."),
		
		#endregion ethan dialogue
		
		#region eli dialogue
		
		eli_root: new DialogueText("NIA! VIVI! CAN YOU HEAR ME? PLEASE, ARE YOU OKAY?",
		new DialogueOption("Are you alright?", 8),                          // he's fine - wasted time
		new DialogueOption("Who are you calling for?", 5),                  // names don't matter much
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
		eli_nia_lived: DialogueStress(new DialogueText("You’re back! Did you find them? Are they okay?",
		new DialogueOption("They’re both going to be okay. Some minor injuries, but they’re mostly just scared.")), -5),
		
		eli_nia_lived_1: new DialogueText("Oh, thank you, thank you, NIA!! VIVI!! I’M OVER HERE, SWEEHEARTS, IT’S OKAY",
		new DialogueAction("Get back to work", true)),
		
		eli_nia_lived_passive: new DialogueText("Oh, god, I’m never letting either of you out of my sight ever, ever again..."),
		
		eli_nia_died: new DialogueText("You’re back! Did you find them? Are they okay?",
		new DialogueOption("I’m so sorry. There was a mistake, and Nia’s vitals dropped. We weren’t able to save her.", 10)),
		
		eli_nia_died_1: new DialogueText("You… she… no… no, no, what mistake, what do you mean there was a mistake",
		new DialogueOption("I’m so sorry.", 10)),
		
		eli_nia_died_2: DialogueStress(new DialogueText("No, no, Nia, Nia, baby, no, you— what have you done?",
		new DialogueAction("Get back to work", true)), 15),
		
		eli_nia_died_passive: DialogueStress(new DialogueText("You killed my daughter. You're a murderer.",
		new DialogueAction("Get back to work", true)), 10),
		
		#endregion eli dialogue
		
		#region bella dialogue
		
		bella_root: new DialogueText("Bella May is crying too hard to speak.",
		new DialogueOption("Are you alright?", 8),                          // still crying
		new DialogueOption("Who are you looking for?", 8),                  // still crying
		new DialogueOption("Shh, it's okay. You're safe.", -1),				// gets you to her mom
		new DialogueAction("Get back to work", true)),
		
		bella_root_1: new DialogueText("Bella May is still crying.",
		new DialogueAction("Back to questions")),
		
		bella_root_2: new DialogueText("Bella May stops crying.",
		new DialogueOption("Who are you looking for?", -1)),
		
		bella_root_2_1: new DialogueText("... my mommy",
		new DialogueOption("Where is she?", -1)),
		
		bella_root_2_2: new DialogueText("She, she's still at home",
		new DialogueOption("Which apartment?", -1)),
		
		bella_root_2_3: new DialogueText("Um, it, it's three-oh-two.",
		new DialogueAction("Back to questions")),
		
		bella_root_passive: new DialogueText("Bella May is still crying."),
		
		// bella second conversation
		bella_charlotte_lived: new DialogueText("Is my mommy okay?",
		new DialogueOption("She's going to be okay.", -3)),
		
		bella_charlotte_lived_1: new DialogueText("She's okay????",
		new DialogueOption("She’s by the ambulance. You can go talk to her, if you want.", -3)),
		
		bella_charlotte_lived_2: new DialogueText("She's okay! She's okay!.",
		new DialogueAction("Get back to work", true)),
		
		bella_charlotte_lived_passive: new DialogueText("Mommy..."),
		
		bella_charlotte_died: new DialogueText("Is my mommy okay?",
		new DialogueOption("I’m so sorry. I wasn’t able to save her.", 10)),
		
		bella_charlotte_died_1: new DialogueText("Oh.",
		new DialogueOption("She was really, really hurt. By the time I got to her, she had bled out. I’m so sorry.", 10)),
		
		bella_charlotte_died_2: DialogueStress(new DialogueText("Bella May begins to cry.",
		new DialogueAction("Get back to work", true)), 20),
		
		bella_charlotte_died_passive: new DialogueText("Bella May is crying too hard to speak."),
		
		#endregion bella dialogue

		#region patient dialogue
		
		maya_root: new DialogueText("Maya is bleeding out and her pulse has stopped. Control the bleeding and restart her heart."),
		
		caleb_root: new DialogueText("Caleb has mild bleeding and his pulse has stopped. Restart his heart and stop the bleeding."),
		
		nia_root: new DialogueText("Nia has mild bleeding from several places."),
		nia_fainted: new DialogueText("Nia has fainted, but she still has a pulse. Wait for her to wake up."),
		nia_harmed: new DialogueText("The unnecessary treatment worsened Nia's injuries. Her cuts need gauze."),
		
		vivian_root: new DialogueText("Vivian has mild bleeding from several places."),
		
		charlotte_root: new DialogueText("Charlotte is bleeding out. Control the bleeding."),
		charlotte_needs_cpr: new DialogueText("Charlotte has no pulse after the failed tourniquet. She needs CPR now."),
		
		patient_dead_default: DialogueStress(new DialogueText("You're too late for them."), 20),
		
		#endregion patient dialogue
		
		#region cpr rejections
		// Shown when the player tries CPR on someone whose cpr_reaction is CprReaction.REJECT.
		// No options = the line closes by itself. The stress is added every time it's shown.
		cpr_reject_generic: DialogueStress(new DialogueText("Whoa, what are you doing?! I'm breathing, I'm talking to you! Get off me and go help someone who actually needs it."), STRESS_CPR_REJECTED),
		
		tina_cpr_reject: DialogueStress(new DialogueText("HEY! Hands off, kid. Do I LOOK like I'm in cardiac arrest? CPR can crack ribs! Think before you act."), STRESS_CPR_REJECTED),
		
		lily_cpr_reject: DialogueStress(new DialogueText("Stop! Stop it! I'm fine, I'm talking to you! Please... just go help someone who actually needs it."), STRESS_CPR_REJECTED),
		
		ethan_cpr_reject: DialogueStress(new DialogueText("Back off! Are you freaking stupid? I'm literally alive, man. You could've hurt me!"), STRESS_CPR_REJECTED),
		
		jacob_cpr_reject: DialogueStress(new DialogueText("Whoa, whoa, get off me! I'm conscious! I'm right here talking to you. Are you even paying attention?"), STRESS_CPR_REJECTED),
		
		eli_cpr_reject:  DialogueStress(new DialogueText("Woah, hey, get off me! It's my kids that need you, not me!"), STRESS_CPR_REJECTED),
		
		bella_cpr_reject:  DialogueStress(new DialogueText("Ow, stop it! That hurts!"), STRESS_CPR_REJECTED),
		
		patient_cpr_reject: DialogueStress(new DialogueText("They're gone. You can't save them."), STRESS_CPR_REJECTED),
		
		npc_cpr_reject: DialogueStress(new DialogueText("What the hell is wrong with you?"), STRESS_CPR_REJECTED),

		
		#endregion cpr rejections
		
		#region shift debrief
		tina_ending_intro: new DialogueText("That's the end of our shift, kid."),
		tina_ending_lived: new DialogueText("{name}, {state}. Be proud of what you did."),
		tina_ending_died: new DialogueText("{name}, {state}. You did everything you could."),
		tina_ending_unknown: new DialogueText("{name}, {state}. There's always more you could have done."),
		tina_ending_goodbye: new DialogueText("That's all. Go home, get some rest. Tomorrow is another day.", new DialogueAction("Back to Title", true)),

		// Family reactions use ending_<patient>_<state>_<letter> and play in letter order.

		ending_maya_lived_a: new DialogueText("Thank you, thank you so much!"),
		ending_maya_lived_b: new DialogueText("I don't know how I can ever repay you."),
		ending_maya_died_a: new DialogueText("Maya, my baby, Maya..."),
		ending_maya_died_b: new DialogueText("Oh, Maya, no......"),
		ending_maya_unknown_a: new DialogueText("Is she okay? Is my daughter okay?"),
		ending_maya_unknown_b: new DialogueText("Please, why won't you answer?"),

		ending_caleb_lived_a: new DialogueText("..."),
		ending_caleb_lived_b: new DialogueText("Thanks. For everything."),
		ending_caleb_died_a: new DialogueText("Screw you."),
		ending_caleb_died_b: new DialogueText("Why couldn't you save him?"),
		ending_caleb_unknown_a: new DialogueText("Did you help him?"),
		ending_caleb_unknown_b: new DialogueText("Why didn't you help him?"),

		ending_nia_lived_a: new DialogueText("Oh, thank God, thank God she's okay."),
		ending_nia_lived_b: new DialogueText("Thank you for all your help."),
		ending_nia_died_a: new DialogueText("How could you?"),
		ending_nia_died_b: new DialogueText("My daughter is dead, because of you."),
		ending_nia_unknown_a: new DialogueText("Where is she? Where are my daughters?"),
		ending_nia_unknown_b: new DialogueText("Why don't you know?"),

		ending_vivian_lived_a: new DialogueText("Thank God, she's safe."),
		ending_vivian_lived_b: new DialogueText("Thank you for finding her."),
		ending_vivian_died_a: new DialogueText("How could you?"),
		ending_vivian_died_b: new DialogueText("You killed her."),
		ending_vivian_unknown_a: new DialogueText("My daughters, please."),
		ending_vivian_unknown_b: new DialogueText("Why couldn't you help?"),

		ending_charlotte_lived_a: new DialogueText("Mommy!"),
		ending_charlotte_lived_b: new DialogueText("She's okay!"),
		ending_charlotte_died_a: new DialogueText(".... Mommy..."),
		ending_charlotte_died_b: new DialogueText("Bella May begins to cry."),
		ending_charlotte_unknown_a: new DialogueText("My mommy... "),
		ending_charlotte_unknown_b: new DialogueText("Did you find her?"),

		#endregion shift debrief

    };
}
