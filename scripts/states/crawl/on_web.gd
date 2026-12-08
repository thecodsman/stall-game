extends CrawlCharacterState

@export var rebound_force : float = 25
@export var distance_force_mult : float = 0.05
var is_zipping : bool = false


func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.jumps = 1
	player.dashes = 1
	player.anim.play("on_web")
	await get_tree().physics_frame
	player.anim.pause()


func physics_update(delta : float) -> void:
	if not player.on_web:
		finished.emit("Air") ## needs to be first or else overrides other crud
	if check_for_jump():
		player.web_manager.retract()
	check_for_dash()
	var distance : Vector2 = (player.web_connection - player.global_position)
	player.sprite.rotation = distance.angle() + (PI / 2)
	if is_zipping:
		player.web_length = maxf(0, player.web_length - (player.web_zip_speed * delta))
	if player.input.direction.x:
		player.move(delta, player.air_accel, player.air_speed, false)
	if player.input.direction.y:
		player.web_length += player.web_lengthen_speed * delta * player.input.direction.y
		if not player.anim.is_playing():
			player.anim.play()
	elif player.anim.is_playing():
		player.anim.pause()
	player.velocity = player.velocity.lerp(Vector2.ZERO, player.AIR_FRICTION * delta)
	player.apply_gravity(delta)
	var web_length_delta : float = distance.length() - player.web_length
	if web_length_delta > 0:
		var force : Vector2 = -player.velocity.project(distance)
		force += (Vector2(rebound_force, 0).rotated(distance.angle()) * web_length_delta * distance_force_mult)
		if force.angle() == distance.angle():
			player.velocity += force
	if player.is_on_floor() && player.velocity.length() >= 0:
		player.spawn_smoke.rpc(Vector2(0,4))
		finished.emit("Landing")

