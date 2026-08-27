extends Node

# sits as a child of the player's Kart and drives its input each frame.
# kept separate from Kart.gd so AI karts can reuse the same movement code
# without dragging keyboard handling along with them.

@onready var kart: Kart = get_parent()

func _physics_process(_delta: float) -> void:
	var forward := 0.0
	if Input.is_action_pressed("accelerate"):
		forward += 1.0
	if Input.is_action_pressed("brake"):
		forward -= 1.0

	var steer := 0.0
	if Input.is_action_pressed("steer_left"):
		steer -= 1.0
	if Input.is_action_pressed("steer_right"):
		steer += 1.0

	kart.forward_input = forward
	kart.steer_input = steer
