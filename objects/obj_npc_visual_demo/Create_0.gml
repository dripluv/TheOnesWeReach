/// @DnDAction : YoYo Games.Instances.Inherit_Event
/// @DnDVersion : 1
/// @DnDHash : 295C8C46
event_inherited();

/// @DnDAction : YoYo Games.Common.Variable
/// @DnDVersion : 1
/// @DnDHash : 316FC09D
/// @DnDArgument : "expr" "npc_display_name"
/// @DnDArgument : "var" "display_name"
display_name = npc_display_name;

/// @DnDAction : YoYo Games.Common.Variable
/// @DnDVersion : 1
/// @DnDHash : 6C961CB9
/// @DnDArgument : "expr" "npc_display_name"
/// @DnDArgument : "var" "config.display_name"
config.display_name = npc_display_name;

/// @DnDAction : YoYo Games.Common.Variable
/// @DnDVersion : 1
/// @DnDHash : 6A6A125B
/// @DnDArgument : "expr" "npc_sprite"
/// @DnDArgument : "var" "sprite_index"
sprite_index = npc_sprite;