class_name CrawlCharacter
extends Player

@export_group("web")
@export var web_manager : WebManager
@export var web_lengthen_speed : float = 45
@export var web_zip_speed : float = 200
@export var web_rebound_force : float = 50
@export var web_zip_force : float = 100
@export var web_distance_force_mult : float = 0.05
@export var web_min_length : float = 3
@export var ball_yank_impulse : float
@export var player_yank_impulse : float
@onready var kick_sfx : AudioStreamPlayer = $kick_sfx
enum Attack {
	NAIR,
	BAIR,
	UPAIR,
	FAIR,
	DAIR,
	UP,
	NEUTRAL,
	SIDE,
	DOWN,
	DASH
	}
var attack : Attack
var side_direction : Vector2
var on_web : bool = false
var is_zipping : bool
var rebound_force : float = web_rebound_force
var web_connection : Vector2
var web_length : float :
	get():
		return web_manager.web_length
	set(length):
		web_manager.web_length = length


func move(delta : float, accel : float = ACCEL, speed : float = RUN_SPEED, flip : bool = true) -> float:
	direction = input.direction.x
	var vel : float
	vel = direction * speed
	var facing_direction : float = sign(vel)
	if vel && flip == true && facing_direction != 0: sprite.scale.x = facing_direction
	if is_on_floor() and not on_web:
		velocity = velocity.lerp(vel * side_direction, accel*delta)
	else:
		velocity.x = lerpf(velocity.x, vel, accel*delta)
	return facing_direction


func apply_gravity(delta : float) -> void:
	if not is_on_floor() or on_web:
		velocity.y += gravity * delta
	elif not on_web:
		velocity += Vector2(0, gravity * delta).rotated(side_direction.angle())


func stick_to_walls() -> void:
	var collision : KinematicCollision2D = get_last_slide_collision()
	if collision:
		up_direction = collision.get_normal()
	else:
		up_direction = Vector2.UP


func check_for_web_zip() -> void:
	if input.is_button_just_pressed(JOY_BUTTON_B):
		if not on_web: await web_manager.connected
		await get_tree().create_timer(0.125).timeout
		if not input.is_joy_button_pressed(JOY_BUTTON_B) or not on_web: return
		is_zipping = true
		trail.start()
	elif on_web and input.is_button_just_released(JOY_BUTTON_B):
		is_zipping = false
		trail.stop()
		web_manager.retract()


func check_for_web_detach() -> void:
	if on_web and input.is_button_just_pressed(JOY_BUTTON_B):
		pass


func _physics_process(delta: float) -> void:
	check_for_web_zip()
	if in_water && abs(angle_difference(input.direction.angle(), PI/2)) < PI/4:
		gravity = WATER_GRAVITY * 6
	elif in_water && abs(angle_difference(input.direction.angle(), PI/2)) > PI/4:
		gravity = WATER_GRAVITY
	anim.speed_scale = time_scale
	var prev_velocity : Vector2 = velocity
	velocity *= time_scale
	move_and_slide()
	stick_to_walls()
	if is_on_floor() and not on_web:
		sprite.rotation = side_direction.angle()
	elif on_web:
		if input.direction.y:
			web_length += web_lengthen_speed * delta * input.direction.y * time_scale
		var distance : Vector2 = (web_connection - global_position)
		var web_length_delta : float = distance.length() - web_length
		if web_length_delta > 0:
			var force : Vector2 = -velocity.project(distance).limit_length(rebound_force)
			force += (Vector2(rebound_force, 0).rotated(distance.angle()) * web_length_delta * web_distance_force_mult)
			if force.angle() == distance.angle():
				velocity += force
	side_direction = up_direction.rotated(PI/2)
	if time_scale:
		velocity /= time_scale
	else:
		velocity = prev_velocity
	if is_zipping:
		velocity = Vector2(web_zip_force, 0).rotated((web_connection - global_position).angle())
		web_length = (web_connection - global_position).length()
	else:
		rebound_force = web_rebound_force
	if on_web and (global_position - web_connection).length() < web_min_length && is_on_floor():
		web_manager.retract()
		on_web = false
	global_position.x = fposmod(global_position.x, stage_size.x)
	global_position.y = fposmod(global_position.y, stage_size.y)


func _on_web_connected(connection_position : Vector2, connected_object : Node2D) -> void:
	#is_zipping = false
	web_connection = connection_position
	web_length = (connection_position - global_position).length() - 5
	if connected_object is Ball or connected_object is HackeySack:
		connected_object = connected_object as Ball
		connected_object.velocity += Vector2(ball_yank_impulse, 0).rotated((global_position - connected_object.global_position).angle())
		web_manager.retract()
	elif connected_object is Player:
		connected_object = connected_object as Player
		if is_on_floor():
			connected_object.velocity += Vector2(player_yank_impulse, 0).rotated((global_position - connected_object.global_position).angle())
		else:
			connected_object.velocity += Vector2(player_yank_impulse, 0).rotated((global_position - connected_object.global_position).angle())
			velocity += Vector2(player_yank_impulse, 0).rotated((connected_object.global_position - global_position).angle())
		web_manager.retract()
	else:
		on_web = true
		if is_on_floor():
			velocity += Vector2(50, 0).rotated((connected_object.global_position - global_position).angle())


func _on_web_disconnected() -> void:
	on_web = false
	is_zipping = false
	sprite.rotation = 0


func _on_water_detector_water_entered() -> void:
	gravity = WATER_GRAVITY
	air_accel = WATER_ACCEL
	air_friction = WATER_FRICTION
	air_speed = WATER_SPEED
	in_water = true


func _on_water_detector_water_exited() -> void:
	gravity = BASE_GRAVITY
	air_accel = AIR_ACCEL
	air_friction = AIR_FRICTION
	air_speed = AIR_SPEED
	in_water = false
