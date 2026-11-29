extends CrawlCharacterState

func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.anim.play("landing")
	player.jumps = player.MAX_JUMPS
	player.dashes = 1

func physics_update(delta : float) -> void:
	var landing_friction : float = 7
	if player.is_on_floor():
		player.velocity = player.velocity.lerp(Vector2.ZERO, landing_friction*delta)
	if player.anim.current_animation == "":
		finished.emit("Idle")
