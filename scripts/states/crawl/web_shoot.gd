extends CrawlCharacterState


func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.anim.play("web_shoot")
	player.web_manager.global_rotation = player.input.direction.angle()
	player.web_manager.shoot_web()


func physics_update(delta : float) -> void:
	if player.is_on_floor():
		player.velocity = player.velocity.lerp(Vector2.ZERO, player.FRICTION * delta)
	else:
		player.velocity = player.velocity.lerp(Vector2.ZERO, player.AIR_FRICTION * delta)
		player.apply_gravity(delta)
	if player.anim.current_animation == "":
		finished.emit("Idle")


func _on_web_connected(_connection_position : Vector2, connection_object : Node2D) -> void:
	if connection_object is Ball or connection_object is Player: return
	if state_machine.state.name == "HitStun": return
	finished.emit("OnWeb")
