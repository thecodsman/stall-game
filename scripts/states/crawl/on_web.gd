extends CrawlCharacterState

@export var rebound_force : float = 25
@export var distance_force_mult : float = 0.05


func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	# play animation
	pass


func physics_update(delta : float) -> void:
	check_for_special()
	check_for_jump()
	var distance : Vector2 = (player.web_connection - player.global_position)
	if player.input.direction.x: player.move(delta, player.air_accel, player.air_speed, false)
	player.velocity = player.velocity.lerp(Vector2.ZERO, player.AIR_FRICTION * delta)
	player.apply_gravity(delta)
	var web_length_delta : float = distance.length() - player.web_length
	if web_length_delta > 0:
		var force : Vector2 = -player.velocity.project(distance)
		if force.angle() == distance.angle():
			player.velocity += force + (Vector2(rebound_force, 0).rotated(distance.angle()) * web_length_delta * distance_force_mult)
	if player.is_on_floor() && player.velocity.length() >= 0:
		player.spawn_smoke.rpc(Vector2(0,4))
		finished.emit("Landing")
