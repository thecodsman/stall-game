class_name WebManager
extends Node2D

signal connected(connection_position : Vector2, connected_object : Node2D)
signal disconnected()

@export var web_shoot_speed : float = 8
@export var shooting_wave_amplitude : float = 3
@export var pixels_per_point : float = 5
@export var recoil_time : float = 0.1
@onready var raycast : RayCast2D = $RayCast2D
enum State {
	SHOOTING,
	RECOILING,
	CONNECTED,
	RETRACTING,
	RETRACTED
	}
var state : State = State.RETRACTED
var connected_object : Node2D
var connected_point : Vector2
var obj_connection_point : Vector2
var web_visual_point : Vector2
var web_length : float
var wave : Dictionary[String, float]
var recoil_wave_amplitude : float


func shoot_web() -> void:
	if not raycast.is_colliding(): return
	show()
	raycast.force_raycast_update()
	state = State.SHOOTING
	connected_object = raycast.get_collider()
	obj_connection_point = connected_object.to_local(raycast.get_collision_point())
	connected_point = connected_object.to_global(obj_connection_point)
	web_visual_point = global_position
	wave  = {
		"amplitude" : 1,
		"freq1" : randf_range(0.025,0.25),
		"offset1": randf_range(-PI,PI),
		"freq2" : randf_range(0.025,0.25),
		"offset2": randf_range(-PI,PI),
		"freq3" : randf_range(0.025,0.25),
		"offset3": randf_range(-PI,PI),
		}


func retract() -> void:
	disconnected.emit()
	state = State.RETRACTING
	connected_object = null
	wave  = {
		"amplitude" : 1,
		"freq1" : randf_range(-0.5,0.5),
		"offset1": randf_range(-PI,PI),
		"freq2" : randf_range(-0.5,0.5),
		"offset2": randf_range(-PI,PI),
		"freq3" : randf_range(-0.5,0.5),
		"offset3": randf_range(-PI,PI),
		}


func _ready() -> void:
	raycast.add_exception(owner)


func _process(delta: float) -> void:
	var local_connected_point : Vector2 = to_local(connected_point)
	var total_line_length : float = local_connected_point.length()
	if connected_object: connected_point = connected_object.to_global(obj_connection_point)
	match state:
		State.SHOOTING:
			web_visual_point = web_visual_point.move_toward(connected_point, total_line_length * web_shoot_speed * delta)
			if (web_visual_point - connected_point).length() < 1:
				state = State.RECOILING
				var timer : Timer = Timer.new()
				add_child(timer)
				timer.one_shot = true
				timer.start(recoil_time)
				timer.timeout.connect(func() -> void:
					state = State.CONNECTED
					connected.emit(connected_point, connected_object)
					timer.queue_free()
					)
		State.RETRACTING:
			web_visual_point = web_visual_point.move_toward(global_position, total_line_length * web_shoot_speed * delta)
			if (web_visual_point - global_position).length() < 1:
				state = State.RETRACTED
				hide()
	queue_redraw()


func _draw() -> void:
	@warning_ignore_start("unused_variable")
	var local_web_visual_point : Vector2 = to_local(web_visual_point)
	var local_connected_point : Vector2 = to_local(connected_point)
	var total_line_length : float = local_connected_point.length()
	var point_count : int = int(total_line_length / pixels_per_point)
	var points : PackedVector2Array = []
	recoil_wave_amplitude = randf_range(-4,4)
	match state:
		State.SHOOTING:
			for i : int in point_count:
				var wave_pos : float = (local_web_visual_point.length() / point_count) * (point_count - i)
				var pos : Vector2 = (local_web_visual_point / point_count) * i
				#var x : float = (local_web_visual_point.length() / point_count) * (i)
				var sine_offset : float = (
					(sin(wave_pos * wave.freq1 + wave.offset1) +
					sin(wave_pos * wave.freq2 + wave.offset2) +
					sin(wave_pos * wave.freq3 + wave.offset3)
					) * shooting_wave_amplitude)
				pos += Vector2(0, sine_offset).rotated(local_web_visual_point.angle())
				if i == 0:
					pos = Vector2.ZERO
				points.append(pos)
		State.RECOILING:
			for i : int in point_count:
				var pos : Vector2 = (local_connected_point / point_count) * i
				var sine_offset : float = sin(pos.length() / (total_line_length / PI)) * recoil_wave_amplitude
				pos += Vector2(0, sine_offset).rotated(local_web_visual_point.angle())
				points.append(pos)
		State.CONNECTED:
			var slack : float = maxf(0, web_length - total_line_length)
			point_count += int(slack / pixels_per_point)
			for i : int in point_count:
				var pos : Vector2 = (local_connected_point / point_count) * i
				var sine_offset : float = sin(pos.length() / (total_line_length / PI)) * slack
				if i != 0 and i != point_count - 1:
					pos += to_local(global_position + Vector2(0, abs(sine_offset)))
				points.append(pos)
		State.RETRACTING:
			for i : int in point_count:
				var pos : Vector2 = (local_web_visual_point / point_count) * i
				var sine_amp : float = 1 - (local_web_visual_point.length() / local_connected_point.length())
				var progress : float = 1 - (pos.length() / local_web_visual_point.length())
				var wave_pos : float = pos.length()
				var sine_offset : float = (
					sin(wave_pos * wave.freq1) +
					sin(wave_pos * wave.freq2) +
					sin(wave_pos * wave.freq3)
					) * (sine_amp * progress * 12)
				pos += Vector2(0, sine_offset).rotated(local_web_visual_point.angle())
				if i == 0:
					pos = Vector2.ZERO
				points.append(pos)
	if not points: return
	draw_polyline(points, Color.WHITE, -1.0, false)
