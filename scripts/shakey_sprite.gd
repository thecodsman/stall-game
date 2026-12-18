extends Sprite2D

@export var base_offset : Vector2
var shaking : bool = false
var shaking_intensity : float
var shaking_interval : int

func _physics_process(_delta : float) -> void:
	if shaking && not Engine.get_physics_frames() % shaking_interval:
		offset = Vector2(randf_range(-shaking_intensity, shaking_intensity), randf_range(-shaking_intensity, shaking_intensity)) + base_offset
	elif not shaking:
		offset = base_offset


func shake(intensity : float, time : float, interval : int) -> void:
	shaking = true
	shaking_intensity = intensity
	shaking_interval = interval
	await get_tree().create_timer(time).timeout
	shaking = false
