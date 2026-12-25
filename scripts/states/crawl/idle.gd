extends CrawlCharacterState

var direction : float

func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.anim.play("RESET")
	player.anim.play("idle")
	player.jump = player.Jump.NORMAL
	if not player.is_on_floor(): finished.emit("Air")
	if player.on_web: finished.emit("OnWeb")


func physics_update(delta : float) -> void:
	direction = player.input.direction.x
	player.velocity = player.velocity.lerp(Vector2.ZERO, player.FRICTION*delta)
	player.apply_gravity(delta)
	var side_input : bool = (
			abs(angle_difference(player.input.direction.angle(), 0)) < PI/4 ||
			abs(angle_difference(player.input.direction.angle(), PI)) < PI/4
		)
	if player.input.just_smashed() && side_input:
		finished.emit("InitialSprint")
	elif direction && side_input:
		finished.emit("Walk")
	if player.on_web: finished.emit("OnWeb")
	if not player.is_on_floor():
		await get_tree().create_timer(player.COYOTE_TIME).timeout
		player.jumps -= 1
		finished.emit("Air")
	else:
		player.dashes = 1
		player.jumps = player.MAX_JUMPS
		player.fast_falling = false
	check_for_cancel_options()
