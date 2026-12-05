resident_line = irandom(2);
	switch(resident_line) {
		case 0: call_dialogue("resident_help", 0.04, 1.2); break;
		case 1: call_dialogue("resident_save", 0.04, 1.2); break;
		case 2: call_dialogue("resident_death", 0.05, 1.2); break;
	}
