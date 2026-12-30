extends CrawlCharacterState

@export var rebound_force : float = 25
@export var distance_force_mult : float = 0.05
#var is_zipping : bool = false


func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.jumps = 1
	player.dashes = 1
	player.anim.play("on_web")
	await get_tree().physics_frame
	player.anim.pause()


func physics_update(delta : float) -> void:
	var distance : Vector2 = (player.web_connection - player.global_position)
	player.sprite.rotation = distance.angle() + (PI / 2)
	if not player.on_web:
		finished.emit("Air") ## needs to be first or else overrides other crud
	if player.input.direction.x:
		player.move(delta, player.air_accel, player.air_speed, false)
	if player.input.direction.y:
		if not player.anim.current_animation == "on_web":
			player.anim.play("on_web")
	elif player.anim.is_playing():
		player.anim.pause()
	player.velocity = player.velocity.lerp(Vector2.ZERO, player.AIR_FRICTION * delta)
	player.apply_gravity(delta)
	check_for_dash()
	check_for_attack()
	check_for_jump()


func _on_web_disconnected() -> void:
	if state_machine.state != self: return
	finished.emit("Air")
		
