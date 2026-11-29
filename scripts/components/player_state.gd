class_name PlayerState extends StateComponent

## functions to call when looking for cancel options eg. `check_for_jump` MAKE SURE THE FUNCTIONS ARE SPELLED CORRECTLY
@export var cancel_options : Array[StringName]
var player : Player

func check_for_cancel_options() -> void:
	for option : StringName in cancel_options :
		call(option)
