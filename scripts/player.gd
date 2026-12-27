class_name Player extends CharacterBody2D

@export_group("movement")
@export var WALK_SPEED      : float = 65.0
@export var RUN_SPEED       : float = 100.0
@export var SUPER_RUN_SPEED : float = 150.0
@export var DASH_SPEED      : float = 200.0
@export var ACCEL           : float = 20.0
@export var AIR_ACCEL       : float = 8.0
@export var AIR_FRICTION    : float = 2.0
@export var AIR_SPEED       : float = 100.0
@export var BASE_GRAVITY    : float = 325
@export var FRICTION        : float = 20
@export var COYOTE_TIME     : float = 0.05
@export var MAX_JUMPS       : int   = 2
@export var FAST_FALL_SPEED : float = 150
@export_group("water")
@export var WATER_GRAVITY         : float = 20.0
@export var WATER_ACCEL           : float = 10.0
@export var WATER_FRICTION        : float = 7.0
@export var WATER_SPEED           : float = 100.0
@export var WATER_GROUND_FRICTION : float
@export_subgroup("jumps")
@export var FULL_JUMP_VELOCITY  : float
@export var SUPER_JUMP_VELOCITY : float
@export var HYPER_JUMP_VELOCITY : float
@export var ULTRA_JUMP_VELOCITY : float
@export var SHORT_HOP_VELOCITY  : float
@export var SUPER_HOP_VELOCITY  : float
@export var HYPER_HOP_VELOCITY  : float
@export var ULTRA_HOP_VELOCITY  : float
@export var SHORT_FLIP_VELOCITY : float
@export var BACKFLIP_VELOCITY   : float
@export_group("misc")
@export var player_index     : int = 0
@export var controller_index : int = 0
@export var id               : int = 1
@export var player_icon		 : Texture2D
@export_group("dependencies")
@export var input         : PlayerInput        
@export var anim          : AnimationPlayer    
@export var sprite        : Sprite2D           
@export var trail         : TrailFX            
@export var kick_collider : CollisionShape2D   
@export var kick_box      : HitBox            
@export var jump_sfx      : AudioStreamPlayer  
@export var state_machine : PlayerStateMachine
@onready var gravity : float = BASE_GRAVITY
@onready var air_accel : float = AIR_ACCEL
@onready var air_friction : float = AIR_FRICTION
@onready var air_speed : float = AIR_SPEED
enum Jump {
	NORMAL,
	SUPER,
	HYPER,
	ULTRA,
	}
var jump : Jump
var in_water : bool = false
var jumps : int = MAX_JUMPS
var direction : float = 0
var dir_prev_frame : float = 0
var fast_falling : bool = false
var time_scale : float = 1
var stage_size : Vector2 = Vector2(96,96)
var process_state : bool = false
var wall_jump_dir : float = 0
var dashes : int = 1


@rpc("any_peer", "call_local", "reliable") # any peer so the host can set peers settings
func set_location(pos : Vector2) -> void:
	global_position = pos


func _enter_tree() -> void:
	if Globals.is_online:
		var _id : int = int(name)
		set_multiplayer_authority(_id)
		input.set_multiplayer_authority(_id)
	else:
		set_multiplayer_authority(1)
	$server_sync.set_multiplayer_authority(1)


func _ready() -> void:
	sprite.self_modulate = self_modulate
	input.device_index = controller_index
	# Globals.player_characters.resize(Globals.registered_controllers.size())
	# Globals.player_characters[Globals.registered_controllers.find(controller_index)] = self
	# UI.point_displays[player_index].icon.texture = player_icon
	kick_box.hit.connect(_on_hit)


@rpc("authority", "call_local", "unreliable")
func spawn_spark(pos : Vector2) -> void:
	var spark_scene : PackedScene = preload("res://particles/spark.tscn")
	var spark : Node2D = spark_scene.instantiate()
	spark.global_position = global_position + pos
	get_parent().add_child(spark)


@rpc("authority", "call_local", "unreliable")
func spawn_smoke(pos : Vector2 = Vector2(0, 4)) -> void:
	var smoke_scene : PackedScene = preload("res://particles/smoke.tscn")
	var smoke : GPUParticles2D = smoke_scene.instantiate()
	add_child(smoke)
	smoke.emitting = true
	smoke.process_material.direction.x = sign(velocity.x)
	smoke.position = pos
	await smoke.finished
	smoke.queue_free()


@rpc("authority", "call_local", "unreliable")
func spawn_afterimage(time : float = 0.1) -> void:
	var after_image : Sprite2D = Sprite2D.new()
	after_image.texture = sprite.texture
	after_image.hframes = sprite.hframes
	after_image.frame = sprite.frame
	after_image.scale = sprite.scale
	after_image.offset = sprite.offset
	after_image.rotation = sprite.rotation + rotation
	after_image.global_position = global_position
	var tween : Tween = after_image.create_tween()
	get_parent().add_child(after_image)
	after_image.modulate = self_modulate
	tween.tween_property(after_image, "self_modulate", Color(1,1,1, self_modulate.a), time)
	tween.tween_callback(after_image.queue_free)


func check_for_drop_through() -> bool:
	const platform_collision_layer : int = 4
	var threshold : float = 0.85
	if input.direction.y > threshold && not is_on_floor():
		set_collision_mask_value(platform_collision_layer, false)
		return true
	elif input.just_smashed() && (input.direction.angle() > PI*0.25 && input.direction.angle() < PI*0.75) && is_on_floor():
		set_collision_mask_value(platform_collision_layer, false)
		velocity.y = 10
		return true
	else:
		set_collision_mask_value(platform_collision_layer, true)
		return false


func check_for_fastfall() -> bool:
	if input.just_smashed() && abs(angle_difference(input.direction.angle(), PI/2)) < PI/4 && velocity.y > -10 && not fast_falling:
		velocity.y = FAST_FALL_SPEED
		fast_falling = true
		spawn_spark.rpc(Vector2(4,-4))
		return true
	return false


func _on_hit(hurt : HurtBox) -> void:
	var obj : Node2D = hurt.owner
	# kick_sfx.pitch_scale = randf_range(0.8, 1.2)
	# kick_sfx.play()
	dashes = max(1,dashes)
	jumps = max(1,jumps)
	if obj is Ball:
		handle_ball_hit(obj)
	elif obj is Player:
		handle_player_hit(obj)


func handle_ball_hit(_ball : Ball) -> void:
	const freeze_frame_duration_mult : float = 0.005
	time_scale = 0
	_ball.time_scale = 0
	var combo_mult : float = ((_ball.combo * _ball.COMBO_SPEED_MULT) ** 2) + 1
	var duration : float = freeze_frame_duration_mult * kick_box.knockback.length() * combo_mult
	sprite.shake(1, duration, 1)
	_ball.sprite.shake(2, duration, 2)
	await get_tree().create_timer(duration).timeout
	time_scale = 1
	if not _ball: return
	_ball.time_scale = 1


func handle_player_hit(_player : Player) -> void:
	const freeze_frame_duration_mult : float = 0.001
	time_scale = 0
	_player.time_scale = 0
	var duration : float = freeze_frame_duration_mult * kick_box.knockback.length()
	sprite.shake(1, duration, 1)
	_player.sprite.shake(2, duration, 2)
	await get_tree().create_timer(duration).timeout
	time_scale = 1
	if not _player: return
	_player.time_scale = 1


func _on_hurtbox_hurt(hit : HitBox) -> void:
	velocity += hit.knockback
	state_machine.state.finished.emit("HitStun", {"hit_stun_time" : hit.hit_stun})
