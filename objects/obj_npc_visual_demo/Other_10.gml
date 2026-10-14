/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 234BCD6A
/// @DnDArgument : "expr" "dialogue_result_key == opening_key  && dialogue_choice_index == 0"
if(dialogue_result_key == opening_key  && dialogue_choice_index == 0){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 543720E6
	/// @DnDInput : 3
	/// @DnDParent : 234BCD6A
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_branch_two""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_branch_two", popup_speed, waiting_time);}

/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 69AE77D7
/// @DnDArgument : "expr" "dialogue_result_key == opening_key && dialogue_choice_index == 1"
if(dialogue_result_key == opening_key && dialogue_choice_index == 1){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 3549A252
	/// @DnDInput : 3
	/// @DnDParent : 69AE77D7
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_branch_one""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_branch_one", popup_speed, waiting_time);}

/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 25AE11C5
/// @DnDArgument : "expr" "dialogue_result_key == opening_key && dialogue_choice_index == 2"
if(dialogue_result_key == opening_key && dialogue_choice_index == 2){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 631A492E
	/// @DnDInput : 3
	/// @DnDParent : 25AE11C5
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_ending_4""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_ending_4", popup_speed, waiting_time);}

/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 22A5FB08
/// @DnDArgument : "expr" "dialogue_result_key == "npc1_branch_two" && dialogue_choice_index == 0"
if(dialogue_result_key == "npc1_branch_two" && dialogue_choice_index == 0){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 19A17E71
	/// @DnDInput : 3
	/// @DnDParent : 22A5FB08
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_ending_1""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_ending_1", popup_speed, waiting_time);}

/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 6F64270B
/// @DnDArgument : "expr" "dialogue_result_key == "npc1_branch_two" && dialogue_choice_index == 1"
if(dialogue_result_key == "npc1_branch_two" && dialogue_choice_index == 1){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 489253BA
	/// @DnDInput : 3
	/// @DnDParent : 6F64270B
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_ending_2""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_ending_2", popup_speed, waiting_time);}

/// @DnDAction : YoYo Games.Common.If_Expression
/// @DnDVersion : 1
/// @DnDHash : 6F645D01
/// @DnDArgument : "expr" "dialogue_result_key == "npc1_branch_one" && dialogue_choice_index == 0"
if(dialogue_result_key == "npc1_branch_one" && dialogue_choice_index == 0){	/// @DnDAction : YoYo Games.Common.Function_Call
	/// @DnDVersion : 1
	/// @DnDHash : 03142C0C
	/// @DnDInput : 3
	/// @DnDParent : 6F645D01
	/// @DnDArgument : "function" "call_dialogue"
	/// @DnDArgument : "arg" ""npc1_ending_3""
	/// @DnDArgument : "arg_1" "popup_speed"
	/// @DnDArgument : "arg_2" "waiting_time"
	call_dialogue("npc1_ending_3", popup_speed, waiting_time);}