/// Dialogue data types and the project's central dialogue dictionary.

function DialogueText(_body, _option_1 = undefined, _option_2 = undefined, _option_3 = undefined) constructor {
    body = string(_body);
    option_1 = _option_1;
    option_2 = _option_2;
    option_3 = _option_3;
}

function DialogueDatabase_Create() {
    return {
		#region demo dialogue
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
		npc1_ending_4: new DialogueText("Ending four closes automatically after two seconds."),
		
		#endregion demo dialogue
		
		#region tina dialogue
		tina_root: new DialogueText("Welcome to Riverside Apartments, kid. Or what's left of it. The hurricane really did a number on this place.",
		"Next"),
		
		tina_tutorial_1: new DialogueText("Good thing you're here. I know you're new, but we need all the help we can get.",
		"Next"),
		
		tina_tutorial_2: new DialogueText("I'm Thea Blackwell, your division supervisor for the day. I was a paramedic for twenty years, so if you need anything, come ask me. But it better be important. There's people here who need your help.",
		"Next"),
		
		tina_tutorial_3: new DialogueText("Your job isn't an easy one. Talk to the residents to get an idea of who needs help and where they might be.",
		"Next"),
		
		tina_tutorial_4: new DialogueText("Go find people to treat. Be careful. The building isn't exactly stable.",
		"Next"),
		
		tina_tutorial_5: new DialogueText("Assess the patient's status and get them stabilized. Rinse and repeat.",
		"Next"),
		
		//highlight stress tracker here
		tina_tutorial_6: new DialogueText("Try not to freak out too much. The more stressed you are, the more likely you are to screw up.",
		"Next"),
		
		//highlight timer here
		tina_tutorial_7: new DialogueText("And remember: time doesn't pause just for you. The longer you spend talking to the residents or treating one patient, the longer someone else might be bleeding out. Use your time wisely.",
		"Get to work"),
		
		#endregion tina dialogue
		
		#region jacob dialogue
		
		//implement mechanical tutorial here
		jacob_root: new DialogueText("Are you a doctor? Please, I need your help.",
		"How are you feeling?",
		"Have you seen anyone else who is injured?",
		"Does anyone else out here need me?"),
		
		jacob_tutorial_1: new DialogueText("Ah, a bit better, with you here. My old nerves aren’t built for days like this one. I’ll bet you know just how to handle it, though. I’ll bet you see days like this all the time.",
		"Return"),
		
		jacob_tutorial_2: new DialogueText("I don’t know. I haven’t seen Maya out here, she’s my neighbor’s daughter. Real sweet, you know, I remember when they all moved in... I hope she’s alright.",
		"Return"),
		
		jacob_tutorial_3: new DialogueText("Well, shouldn’t you just assume everyone might need you? I suppose if you’re asking my opinion, I think you should check on Ethan, the youngest Schaefer. I’m certainly glad to see him alive and well, but he’s probably a tad frightened.",
		"Return"),
		
		#endregion jacob dialogue
		
		#region lily dialogue
		
		lily_root: new DialogueText("Oh my goodness are you a doctor? Please, you have to help my daughter, Maya, she’s still in there, she needs help",
		"Do you know where she is?",
		"Do you know what happened to her?",
		"Are you alright?"),
		
		lily_root_1: new DialogueText("I, I don’t know, she just left the apartment to go see Ethan— I don’t know if she made it there. To the Schaefer apartment, I mean. She might still be in the hallway. I don’t even know if she made it to the elevator. Please, I need to know if she’s okay.",
		"Return"),
		
		lily_root_2: new DialogueText("No I don’t know what happened to her, I’m out here and she’s, she’s still in there, please, you have to help her, she’s my only daughter",
		"Return"),
		
		lily_root_3: new DialogueText(" I’m fine! I’m fine, I’m barely hurt, I just need you to help my daughter!",
		"Return"),
		
		lily_root_passive: new DialogueText("Please, you have to help my daughter.",
		"Get back to work"),
		
		lily_maya_lived: new DialogueText("You’re back! Is she okay? Is Maya okay?",
		"She’ll be alright. I got her stabilized."),
		
		lily_maya_lived_1: new DialogueText("Oh, thank you, thank God, thank you so much, where is she? Can I see her?",
		"She’s on a gurney near the ambulance. We’ll take her to the hospital when the roads are clear."),
		
		lily_maya_lived_passive: new DialogueText("Thank you, God bless you, oh, thank you so much!",
		"Get back to work"),
		
		lily_maya_died: new DialogueText("You’re back! Is she okay? Is Maya okay?",
		"I’m so sorry. I wasn’t able to save her."),
		
		lily_maya_died_1: new DialogueText("Oh, no. No, no no no. No, no she’s not... she isn’t...",
		"Her injuries were too severe. By the time I got to her, she had bled out internally. I’m so sorry."),
		
		lily_maya_died_2: new DialogueText("No, no, Maya, no, please, no....",
		"Get back to work"),
		
		lily_maya_died_passive: new DialogueText("Maya...",
		"Get back to work"),
		
		#endregion lily dialogue
		
		#region ethan dialogue
		
		ethan_root: new DialogueText("Why won’t any of you DO SOMETHING?",
		"Are you alright?",
		"Do you know where I can find Maya Nguyen?",
		"Is there anyone you’re looking for?"),
		
		ethan_root_1: new DialogueText("I’m FINE. It’s Caleb who needs help!",
		"Return"),
		
		ethan_root_2: new DialogueText("I don’t know! I don’t. Will someone please just go help Caleb? Or at least let me go in there and get him!",
		"Return"),
		
		ethan_root_3: new DialogueText("My brother, Caleb, he wouldn’t wake up and I couldn’t carry him, just PLEASE HELP HIM",
		"Where is he?"),
		
		ethan_root_3_response: new DialogueText("Our apartment’s on the second floor, we were in the kitchen when it— when the building collapsed, he won’t wake up, will you just go help him already!?",
		"Return"),
		
		ethan_root_passive: new DialogueText("Why aren’t you going to help my brother?",
		"Get back to work"),
		
		ethan_caleb_lived: new DialogueText("Is Caleb ok?",
		"He’s stable. Once we get him to the hospital, we’ll have a better idea of his chances."),
		
		ethan_caleb_lived_1: new DialogueText("You don’t. Don’t you know if he’ll be okay? Why don’t you know if he’ll be okay?",
		"We know he has some level of traumatic brain injury. That’s why he wouldn’t wake up. Once he’s in the hospital, we’ll be able to do more tests to know how bad the injury was."),
		
		ethan_caleb_lived_2: new DialogueText("Where is he?",
		"Near the ambulance."),
		
		ethan_caleb_lived_passive: new DialogueText("Ethan is focused on his brother.",
		"Get back to work"),
		
		ethan_caleb_died: new DialogueText("Is Caleb ok?",
		"I’m so sorry. I wasn’t able to save him."),
		
		ethan_caleb_died_1: new DialogueText("...",
		"His injuries were too severe. By the time I reached him, his heart had stopped. I’m so sorry."),
		
		ethan_caleb_died_2: new DialogueText("You. You didn’t save him. YOU DIDN’T SAVE HIM? WHY COULDN’T YOU SAVE HIM! HE’S MY BROTHER, I CAN’T... WHY COULDN’T YOU SAVE HIM?!",
		"Get back to work"),
		
		ethan_caleb_died_passive: new DialogueText("Ethan won't speak to you.",
		"Get back to work"),
		
		#endregion ethan dialogue
		
    };
}
