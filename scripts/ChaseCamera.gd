extends Camera3D

var target: Node3D
@export var height: float = 4.5
@export var distance: float = 9.0
@export var follow_speed: float = 5.0

func _physics_process(delta: float) -> void:
	if target == null:
		return
	var forward: Vector3 = -target.global_transform.basis.z
	var desired_pos: Vector3 = target.global_position - forward * distance + Vector3.UP * height
	global_position = global_position.lerp(desired_pos, clamp(follow_speed * delta, 0.0, 1.0))
	var look_target: Vector3 = target.global_position + Vector3.UP * 1.0 + forward * 3.0
	look_at(look_target, Vector3.UP)
