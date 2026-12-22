extends CrawlCharacterState

@export var run_speed_mult : float = 0.5
var run_dash_timer : Timer = Timer.new()

func _ready() -> void:
	add_child(run_dash_timer)


func enter(_previous_state : String, _data : Dictionary = {}) -> void:
	player.anim.play("run_dash")
	player.spawn_smoke(Vector2(0,4))
	player.velocity += Vector2(sign(player.direction) * player.RUN_SPEED * run_speed_mult, 0).rotated(player.side_direction.angle())
	if sign(player.velocity.x) == 0: return
	player.sprite.scale.x = sign(player.velocity.rotated(-player.side_direction.angle()).x)


func physics_update(delta : float) -> void:
	player.direction = player.input.direction.x
	var _accel : float = player.ACCEL * 0.66
	player.move(delta, _accel, player.RUN_SPEED * abs(player.input.direction.x), false)
	if player.in_water: player.velocity = player.velocity.lerp(Vector2.ZERO, player.WATER_GROUND_FRICTION * delta)
	#if player.direction: player.move(delta, _accel, player.RUN_SPEED, false)
	else: player.velocity = player.velocity.lerp(Vector2.ZERO, 1*delta)
	if player.anim.current_animation != "run_dash" && sign(player.input.direction.x) == player.sprite.scale.x:
		finished.emit("Run")
		return
	elif player.anim.current_animation != "run_dash" && (sign(player.input.direction.x) == -player.sprite.scale.x || player.input.direction.x == 0):
		finished.emit("Idle")
		return
	if not player.is_on_floor(): finished.emit("Air")
	if abs(angle_difference(player.input.direction.angle(), PI/2)) < PI/4:
		if check_for_jump(false): player.jump = player.Jump.HYPER
	else:
		check_for_jump()
	if check_for_attack(): player.attack = player.Attack.DASH
	check_for_block()
	if not player.input.just_smashed(): return
	player.sprite.scale.x = sign(player.direction)
	player.anim.play("RESET")
	player.anim.play("run_dash")
	player.spawn_smoke(Vector2(0,4))
	player.velocity = Vector2(sign(player.direction) * player.RUN_SPEED * run_speed_mult, 0).rotated(player.side_direction.angle())
