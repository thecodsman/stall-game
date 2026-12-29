extends CrawlCharacterState

@export var di_power : float
@export var dtilt_speed : float
var prev_state : String
var direction : Vector2
var power : float

func enter(previous_state : String, _data : Dictionary = {}) -> void:
	var input_dir : float = (player.input.direction * Vector2(player.sprite.scale.x, 1)).angle()
	player.kick_box.can_cancel = false
	player.kick_box.rotation = 0
	prev_state = previous_state
	player.kick_box.ownership_damage = 0.25
	if prev_state == "Run" || prev_state == "InitialSprint" || prev_state == "SuperRun":
		player.attack = player.Attack.DASH
		player.anim.play("attacks/dash_attack")

	elif player.is_on_floor() and not player.on_web:
		if player.input.direction.length() <= player.input.NeutralZone:
			player.attack = player.Attack.NEUTRAL
			player.anim.play("attacks/ntilt")

		elif input_dir > PI * 0.25 && input_dir < PI * 0.75: # slide kick
			player.attack = player.Attack.DOWN
			player.anim.play("attacks/dtilt")
			var vel : Vector2 = Vector2(dtilt_speed, 0)
			player.velocity = (vel * player.sprite.scale.x).rotated(player.side_direction.angle()) 

		elif input_dir < -PI * 0.25 && input_dir > -PI * 0.75:
			player.attack = player.Attack.UP
			player.anim.play("attacks/uptilt")

		else:
			player.attack = player.Attack.SIDE
			player.anim.play("attacks/ftilt")

	elif not player.is_on_floor() or player.on_web: ## aerial attacks
		if player.input.direction.length() <= player.input.NeutralZone:
			player.attack = player.Attack.NAIR
			player.anim.play("attacks/nair")

		elif input_dir > PI * 0.25 && input_dir < PI * 0.75:
			player.attack = player.Attack.DAIR
			player.anim.play("attacks/dair")

		elif input_dir < PI * -0.25 && input_dir > PI * -0.75:
			player.attack = player.Attack.UPAIR
			player.anim.play("attacks/upair")

		elif input_dir >= PI * -0.25 && input_dir <= PI * 0.25:
			player.attack = player.Attack.FAIR
			player.anim.play("attacks/fair")

		elif input_dir >= PI * 0.75 || input_dir <= PI * -0.75:
			player.attack = player.Attack.BAIR
			player.anim.play("attacks/bair")


func physics_update(delta : float) -> void:
	var relative_direction : Vector2 = Vector2(direction.x * player.sprite.scale.x, direction.y)
	player.kick_box.knockback = (relative_direction * power) + (power * di_power * player.input.direction)
	match player.attack:
		player.Attack.UP:
			check_for_jump()
			player.velocity.x = lerpf(player.velocity.x, 0, 7*delta)
			if not player.is_on_floor(): finished.emit("Air")
		player.Attack.NEUTRAL:
			check_for_jump()
			player.velocity.x = lerpf(player.velocity.x, 0, 7*delta)
			if not player.is_on_floor(): finished.emit("Air")
		player.Attack.DOWN:
			check_for_jump()
			#player.velocity.x = lerpf(player.velocity.x, 0, 2*delta)
			#if player.in_water: player.velocity.x = lerpf(player.velocity.x, 0, 5*delta)
			if player.velocity.length() < 20: finished.emit("Idle")
			if not player.is_on_floor(): finished.emit("Air")
		player.Attack.SIDE:
			check_for_jump()
			player.velocity.x = lerpf(player.velocity.x, 0, 7*delta)
			if not player.is_on_floor(): finished.emit("Air")
		player.Attack.DASH:
			player.velocity.x = lerpf(player.velocity.x, 0, delta)
			if player.in_water: player.velocity.x = lerpf(player.velocity.x, 0, 5*delta)
			if player.anim.current_animation == "": finished.emit("Idle")
			if not player.is_on_floor(): finished.emit("Air")
		player.Attack.UPAIR:
			player.move(delta, player.air_accel, player.air_speed, false)
			player.velocity = player.velocity.lerp(Vector2.ZERO, player.air_friction*delta)
			player.apply_gravity(delta)
			if player.is_on_floor() and not player.on_web: finished.emit("Landing")
		player.Attack.NAIR:
			player.move(delta, player.air_accel, player.air_speed, false)
			player.velocity = player.velocity.lerp(Vector2.ZERO, player.air_friction*delta)
			player.apply_gravity(delta)
			player.sprite.rotation += PI * delta * 4
			player.kick_box.rotation = -player.sprite.rotation
			if player.is_on_floor() and not player.on_web: finished.emit("Landing")
		player.Attack.DAIR:
			player.move(delta, player.air_accel, player.air_speed, false)
			player.velocity = player.velocity.lerp(Vector2.ZERO, player.air_friction*delta)
			player.apply_gravity(delta)
			if player.is_on_floor() and not player.on_web: finished.emit("Landing")
		player.Attack.BAIR:
			player.move(delta, player.air_accel, player.air_speed, false)
			player.velocity = player.velocity.lerp(Vector2.ZERO, player.air_friction*delta)
			player.apply_gravity(delta)
			if player.is_on_floor() and not player.on_web: finished.emit("Landing")
		player.Attack.FAIR:
			player.move(delta, player.air_accel, player.air_speed, false)
			player.velocity = player.velocity.lerp(Vector2.ZERO, player.air_friction*delta)
			player.apply_gravity(delta)
			if player.is_on_floor() and not player.on_web: finished.emit("Landing")
	if player.anim.current_animation == "":
		finished.emit("Idle")
	player.check_for_fastfall()
	if player.kick_box.can_cancel:
		check_for_dash()
		check_for_jump()
		check_for_special()


func exit() -> void:
	player.sprite.scale.y = 1
	player.sprite.rotation = 0
	player.sprite.base_offset = Vector2(0, -4)
	player.kick_box.rotation = 0
	player.kick_collider.set_deferred("disabled", true)


func bair_velocity_impulse(impulse : Vector2) -> void:
	player.velocity += impulse * player.sprite.scale


func dair_velocity_impulse(impulse : Vector2) -> void:
	player.velocity += impulse
