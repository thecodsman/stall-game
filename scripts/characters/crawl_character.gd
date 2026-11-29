class_name CrawlCharacter
extends Player


func _physics_process(_delta: float) -> void:
	if in_water && abs(angle_difference(input.direction.angle(), PI/2)) < PI/4:
		gravity = WATER_GRAVITY * 6
	elif in_water && abs(angle_difference(input.direction.angle(), PI/2)) > PI/4:
		gravity = WATER_GRAVITY
	anim.speed_scale = time_scale
	var prev_velocity : Vector2 = velocity
	velocity *= time_scale
	move_and_slide()
	if time_scale:
		velocity /= time_scale
	else:
		velocity = prev_velocity
	global_position.x = fposmod(global_position.x, stage_size.x)
	global_position.y = fposmod(global_position.y, stage_size.y)


func move(delta : float, accel : float = ACCEL, speed : float = RUN_SPEED, flip : bool = true) -> float:
	direction = input.direction.x
	velocity.x = lerpf(velocity.x, direction * speed, accel*delta)
	var facing_direction : float = sign(velocity.x)
	if velocity.x && flip == true && facing_direction != 0: sprite.scale.x = facing_direction
	return facing_direction


func apply_gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
