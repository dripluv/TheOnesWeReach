resident_line = irandom(2);
	switch(resident_line) {
		case 0: call_dialogue("resident_no_help", 0.06, 1.2); break;
		case 1: call_dialogue("resident_touch", 0.04, 1.2); break;
		case 2: call_dialogue("resident_hurts", 0.03, 1.2); break;
	}
