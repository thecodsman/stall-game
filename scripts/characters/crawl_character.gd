class_name CrawlCharacter
extends Player

var side_direction : Vector2


func _physics_process(_delta: float) -> void:
	if in_water && abs(angle_difference(input.direction.angle(), PI/2)) < PI/4:
		gravity = WATER_GRAVITY * 6
	elif in_water && abs(angle_difference(input.direction.angle(), PI/2)) > PI/4:
		gravity = WATER_GRAVITY
	anim.speed_scale = time_scale
	var prev_velocity : Vector2 = velocity
	velocity *= time_scale
	move_and_slide()
	stick_to_walls()
	sprite.rotation = side_direction.angle()
	side_direction = up_direction.rotated(PI/2)
	if time_scale:
		velocity /= time_scale
	else:
		velocity = prev_velocity
	global_position.x = fposmod(global_position.x, stage_size.x)
	global_position.y = fposmod(global_position.y, stage_size.y)


func move(delta : float, accel : float = ACCEL, speed : float = RUN_SPEED, flip : bool = true) -> float:
	direction = input.direction.x
	# velocity to add to relative x velocity
	var vel : float
	vel = direction * speed
	var facing_direction : float = sign(vel)
	if vel && flip == true && facing_direction != 0: sprite.scale.x = facing_direction
	if is_on_floor():
		velocity = velocity.lerp(vel * side_direction, accel*delta)
	else:
		velocity.x = lerpf(velocity.x, vel, accel*delta)
	return facing_direction


func apply_gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity += Vector2(0, gravity * delta).rotated(side_direction.angle())


func stick_to_walls() -> void:
	var collision : KinematicCollision2D = get_last_slide_collision()
	if collision:
		up_direction = collision.get_normal()
	else:
		up_direction = Vector2.UP
