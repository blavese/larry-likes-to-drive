extends Node

# autoload singleton. tracks every kart's checkpoint progress and lap count,
# and works out finishing order. checkpoints must be hit in order, so
# driving backwards through the finish line doesn't grant a lap.

signal kart_finished(kart: Kart, place: int)
signal race_started

var total_laps: int = 3
var checkpoints: Array[Area3D] = []
var karts: Array[Kart] = []
var finish_order: Array[Kart] = []
var race_over: bool = false

func reset(new_checkpoints: Array[Area3D]) -> void:
	checkpoints = new_checkpoints
	karts.clear()
	finish_order.clear()
	race_over = false

func register_kart(kart: Kart) -> void:
	karts.append(kart)

func kart_hit_checkpoint(kart: Kart, index: int) -> void:
	if kart.finished:
		return
	if index != kart.next_checkpoint_index:
		return

	kart.next_checkpoint_index += 1
	if kart.next_checkpoint_index >= checkpoints.size():
		kart.next_checkpoint_index = 0
		kart.lap += 1
		if kart.lap > total_laps:
			kart.finished = true
			finish_order.append(kart)
			kart_finished.emit(kart, finish_order.size())
			if finish_order.size() >= karts.size():
				race_over = true

func get_standings() -> Array[Kart]:
	var sorted_karts: Array[Kart] = karts.duplicate()
	sorted_karts.sort_custom(func(a: Kart, b: Kart) -> bool: return _progress(a) > _progress(b))
	return sorted_karts

func _progress(kart: Kart) -> float:
	if checkpoints.is_empty():
		return 0.0
	var score := float(kart.lap) * checkpoints.size() + kart.next_checkpoint_index
	var target: Area3D = checkpoints[kart.next_checkpoint_index]
	var dist := kart.global_position.distance_to(target.global_position)
	return score - dist * 0.01
