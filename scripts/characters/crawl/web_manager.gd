class_name WebManager
extends Node2D

signal connected(connection_position : Vector2)

@export var web_shoot_speed : float = 8
@export var shooting_wave_amplitude : float = 3
@export var pixels_per_point : float = 5
@export var recoil_time : float = 0.1
@onready var raycast : RayCast2D = $RayCast2D
enum State {
	SHOOTING,
	RECOILING,
	CONNECTED,
	RETRACTING
	}
var state : State = State.SHOOTING
var connected_point : Vector2
var web_visual_point : Vector2
var wave : Dictionary[String, float]
var recoil_wave_amplitude : float


func shoot_web() -> void:
	if not raycast.is_colliding(): return
	show()
	raycast.force_raycast_update()
	state = State.SHOOTING
	connected_point = raycast.get_collision_point()
	web_visual_point = global_position
	wave  = {
		"amplitude" : 1,
		"freq1" : randf_range(0.025,0.2),
		"freq2" : randf_range(0.025,0.2),
		"freq3" : randf_range(0.025,0.2),
		}


func _process(delta: float) -> void:
	var local_connected_point : Vector2 = to_local(connected_point)
	var total_line_length : float = local_connected_point.length()
	match state:
		State.SHOOTING:
			web_visual_point = web_visual_point.move_toward(connected_point, total_line_length * web_shoot_speed * delta)
			if (web_visual_point - connected_point).length() < 4:
				state = State.RECOILING
				var timer : Timer = Timer.new()
				add_child(timer)
				timer.one_shot = true
				timer.start(recoil_time)
				timer.timeout.connect(func() -> void:
					state = State.CONNECTED
					connected.emit(connected_point)
					timer.queue_free()
					)
	queue_redraw()


func _draw() -> void:
	@warning_ignore_start("unused_variable")
	var local_web_visual_point : Vector2 = to_local(web_visual_point)
	var local_connected_point : Vector2 = to_local(connected_point)
	var total_line_length : float = local_connected_point.length()
	var point_count : int = int(total_line_length / pixels_per_point)
	var points : PackedVector2Array = []
	recoil_wave_amplitude = randf_range(-2,2)
	match state:
		State.SHOOTING:
			for i : int in point_count:
				var wave_pos : float = (local_web_visual_point.length() / point_count) * (point_count - i)
				var x : float = (local_web_visual_point.length() / point_count) * (i)
				var y : float = (sin(wave_pos * wave.freq1) + sin(wave_pos * wave.freq2) + sin(wave_pos * wave.freq3)) * shooting_wave_amplitude
				if i == 0:
					x = 0
					y = 0
				points.append(Vector2(x, y))
		State.RECOILING:
			for i : int in point_count:
				var x : float = (total_line_length / point_count) * (i)
				var y : float = sin(x / (total_line_length / PI)) * recoil_wave_amplitude
				points.append(Vector2(x, y))
		_:
			points = [
				Vector2(0, 0),
				local_connected_point
				]
	draw_polyline(points, Color.WHITE, -1.0, false)
