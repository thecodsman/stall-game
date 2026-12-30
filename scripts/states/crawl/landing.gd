extends CrawlCharacterState

func enter(_previous_state : String, data : Dictionary = {}) -> void:
	if not data.get("special_anim"):
		player.anim.play("landing")
	else:
		player.anim.play(data["special_anim"])
	player.jumps = player.MAX_JUMPS
	player.dashes = 1
	player.on_web = false
	player.is_zipping = false
	player.trail.stop()


func physics_update(delta : float) -> void:
	var landing_friction : float = 7
	if player.is_on_floor():
		player.velocity = player.velocity.lerp(Vector2.ZERO, landing_friction*delta)
	if player.anim.current_animation == "":
		finished.emit("Idle")
