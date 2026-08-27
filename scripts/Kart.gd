extends CharacterBody3D
class_name Kart

# arcade kart movement, not real vehicle physics. accelerate along facing
# direction, turn rate scales with speed so it doesn't feel twitchy at a
# standstill, gravity keeps it glued to the track.

@export var max_speed: float = 16.0
@export var reverse_max_speed: float = 6.0
@export var acceleration: float = 14.0
@export var braking: float = 26.0
@export var friction: float = 8.0
@export var turn_speed: float = 2.6
@export var gravity: float = 28.0

var forward_input: float = 0.0
var steer_input: float = 0.0
var speed: float = 0.0
var vertical_velocity: float = 0.0

var kart_name: String = "Kart"
var lap: int = 1
var next_checkpoint_index: int = 0
var finished: bool = false
var race_time: float = 0.0

func _physics_process(delta: float) -> void:
	if not finished:
		race_time += delta
		_integrate_movement(delta)
	else:
		speed = move_toward(speed, 0.0, friction * delta)
		_apply_velocity(delta)

func _integrate_movement(delta: float) -> void:
	if forward_input > 0.0:
		speed = move_toward(speed, max_speed * forward_input, acceleration * delta)
	elif forward_input < 0.0:
		speed = move_toward(speed, reverse_max_speed * forward_input, braking * delta)
	else:
		speed = move_toward(speed, 0.0, friction * delta)

	# turning needs some speed to bite, like a real kart, and reverses
	# steering feel when backing up
	var speed_factor: float = clamp(abs(speed) / max_speed, 0.15, 1.0)
	var turn_dir: float = sign(speed) if speed != 0.0 else 1.0
	rotate_y(-steer_input * turn_speed * speed_factor * turn_dir * delta)

	_apply_velocity(delta)

func _apply_velocity(delta: float) -> void:
	if is_on_floor():
		vertical_velocity = -0.5
	else:
		vertical_velocity -= gravity * delta

	var forward: Vector3 = -global_transform.basis.z
	velocity = forward * speed
	velocity.y = vertical_velocity
	move_and_slide()
