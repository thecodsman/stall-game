@icon("res://sprites/ui/tiny-crawl-player-portrait.png")
extends PlayerState
class_name CrawlCharacterState


func check_for_jump(is_normal : bool = true) -> bool:
	if player.input.is_button_just_pressed(JOY_BUTTON_A):
		if player.jumps <= 0: return false
		if is_normal: player.jump = player.Jump.NORMAL
		finished.emit("Jump")
		return true
	return false


func check_for_attack() -> bool:
	if player.input.is_button_just_pressed(JOY_BUTTON_X):
		finished.emit("Attack")
		return true
	return false


func check_for_block() -> bool:
	var should_block : bool = player.input.is_joy_button_pressed(JOY_BUTTON_LEFT_SHOULDER)
	if should_block: finished.emit("Block")
	return should_block


func check_for_special() -> bool:
	var special : bool = player.input.is_button_just_pressed(JOY_BUTTON_B)
	if not special: return special
	if not player.on_web: finished.emit("WebShoot")
	elif player.input.neutral:
		player.web_manager.retract()
		return false
	return special


func check_for_dash() -> bool:
	if player.input.is_button_just_pressed(JOY_BUTTON_RIGHT_SHOULDER, -1, true) && player.dashes > 0 && player.input.neutral == false:
		player.dashes -= 1
		finished.emit("Dash")
		return true
	elif player.input.is_button_just_pressed(JOY_BUTTON_RIGHT_SHOULDER, -1, true) && player.dashes > 0 && player.input.neutral == true && Globals.ball:
		player.dashes -= 1
		finished.emit("HomingDash")
		return true
	return false
