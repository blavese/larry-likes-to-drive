extends Area3D

var checkpoint_index: int = 0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is Kart:
		RaceManager.kart_hit_checkpoint(body, checkpoint_index)
