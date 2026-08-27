extends Node

# drives an AI kart by chasing waypoints along the track path with a
# simple pure-pursuit style steer: turn toward the target, throttle down
# when the target is more behind than ahead (sharp corners).

@onready var kart: Kart = get_parent()
var path: PackedVector3Array = []
var target_index: int = 0
const ARRIVE_DISTANCE := 5.0

func _physics_process(_delta: float) -> void:
	if path.is_empty():
		return

	var target: Vector3 = path[target_index]
	var to_target: Vector3 = target - kart.global_position
	to_target.y = 0.0

	if to_target.length() < ARRIVE_DISTANCE:
		target_index = (target_index + 1) % path.size()
		target = path[target_index]
		to_target = target - kart.global_position
		to_target.y = 0.0

	if to_target.length() < 0.01:
		return

	var forward: Vector3 = -kart.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var to_target_norm: Vector3 = to_target.normalized()

	var cross_y: float = forward.cross(to_target_norm).y
	var dot: float = forward.dot(to_target_norm)

	kart.steer_input = clamp(cross_y * 3.5, -1.0, 1.0)
	kart.forward_input = 1.0 if dot > -0.3 else 0.4
