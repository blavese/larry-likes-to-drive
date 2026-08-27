extends Node3D

const RENDER_WIDTH := 384
const RENDER_HEIGHT := 216
const KART_LAYER := 2

var world: Node3D
var karts: Array[Kart] = []
var player_kart: Kart
var camera: ChaseCameraScript
var laps_label: Label
var position_label: Label
var speed_label: Label
var message_label: Label

const ChaseCameraScript = preload("res://scripts/ChaseCamera.gd")

const MASCOTS := [
	{
		"name": "Tux", "head_style": "penguin",
		"body_color": Color(0.05, 0.05, 0.06), "secondary_color": Color(0.95, 0.95, 0.92),
		"accent_color": Color(0.9, 0.55, 0.1), "chassis_color": Color(0.15, 0.45, 0.85),
	},
	{
		"name": "GNU", "head_style": "horns",
		"body_color": Color(0.42, 0.35, 0.3), "secondary_color": Color(0.62, 0.53, 0.45),
		"accent_color": Color(0.85, 0.85, 0.8), "chassis_color": Color(0.7, 0.2, 0.2),
	},
	{
		"name": "Konqi", "head_style": "dragon",
		"body_color": Color(0.15, 0.55, 0.25), "secondary_color": Color(0.85, 0.75, 0.2),
		"accent_color": Color(0.1, 0.4, 0.18), "chassis_color": Color(0.85, 0.7, 0.15),
	},
	{
		"name": "Wilber", "head_style": "blob",
		"body_color": Color(0.95, 0.75, 0.15), "secondary_color": Color(0.8, 0.35, 0.15),
		"accent_color": Color(0.95, 0.75, 0.15), "chassis_color": Color(0.55, 0.2, 0.6),
	},
]


func _ready() -> void:
	_build_viewport_pipeline()
	_build_environment()
	_build_track_and_karts()
	_build_hud()
	RaceManager.kart_finished.connect(_on_kart_finished)


func _build_viewport_pipeline() -> void:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(RENDER_WIDTH, RENDER_HEIGHT)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)

	world = Node3D.new()
	world.name = "World"
	viewport.add_child(world)

	camera = ChaseCameraScript.new()
	world.add_child(camera)
	camera.current = true


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.06, 0.1)
	env.fog_enabled = true
	env.fog_light_color = Color(0.35, 0.4, 0.55)
	env.fog_density = 0.035
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.5, 0.6)
	env.ambient_light_energy = 0.9

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	world.add_child(world_env)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_energy = 1.1
	world.add_child(light)


func _build_track_and_karts() -> void:
	var track := TrackBuilder.build(world)
	var path: PackedVector3Array = track["path"]
	var checkpoints: Array = track["checkpoints"]
	var typed_checkpoints: Array[Area3D] = []
	for c in checkpoints:
		typed_checkpoints.append(c)

	RaceManager.reset(typed_checkpoints)
	RaceManager.total_laps = 3

	var start_pos: Vector3 = track["start_position"]
	var start_dir: Vector3 = track["start_direction"]
	var right: Vector3 = start_dir.cross(Vector3.UP).normalized()

	for i in range(MASCOTS.size()):
		var mascot: Dictionary = MASCOTS[i]
		var kart := _spawn_kart(mascot)

		var row := i / 2
		var col := i % 2
		var offset: Vector3 = right * (2.4 if col == 0 else -2.4) - start_dir * (row * 3.0)

		world.add_child(kart)
		kart.global_position = start_pos + offset + Vector3(0, 0.3, 0)
		kart.look_at(kart.global_position + start_dir, Vector3.UP)
		karts.append(kart)
		RaceManager.register_kart(kart)

		if i == 0:
			player_kart = kart
			var player_input := Node.new()
			player_input.set_script(load("res://scripts/PlayerInput.gd"))
			kart.add_child(player_input)
			camera.target = kart
			camera.global_position = kart.global_position - start_dir * 9.0 + Vector3.UP * 4.5
		else:
			var ai := Node.new()
			ai.set_script(load("res://scripts/AIInput.gd"))
			ai.path = path
			# stagger each AI's starting target so they don't clump identically
			ai.target_index = int(float(path.size()) * i / MASCOTS.size())
			kart.add_child(ai)


func _spawn_kart(mascot: Dictionary) -> Kart:
	var kart := Kart.new()
	kart.kart_name = mascot.get("name", "Kart")
	kart.collision_layer = KART_LAYER
	kart.collision_mask = 1

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 1.4, 2.6)
	shape.shape = box
	shape.position = Vector3(0, 0.7, 0)
	kart.add_child(shape)

	var visual := CharacterKartBuilder.build(mascot)
	kart.add_child(visual)

	return kart


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	laps_label = _make_label(root, Vector2(16, 12), 22)
	position_label = _make_label(root, Vector2(16, 42), 22)
	speed_label = _make_label(root, Vector2(16, 72), 16)

	message_label = _make_label(root, Vector2(0, 260), 34)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.text = ""


func _make_label(parent: Control, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.9))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 6)
	parent.add_child(label)
	return label


func _process(_delta: float) -> void:
	if player_kart == null:
		return

	var lap: int = clamp(player_kart.lap, 1, RaceManager.total_laps)
	laps_label.text = "Lap %d / %d" % [lap, RaceManager.total_laps]

	var standings: Array = RaceManager.get_standings()
	var place: int = standings.find(player_kart) + 1
	position_label.text = "Place %d / %d" % [place, karts.size()]

	speed_label.text = "%d km/h" % int(abs(player_kart.speed) * 9.0)

	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func _on_kart_finished(kart: Kart, place: int) -> void:
	if kart == player_kart:
		var suffix := "th"
		if place == 1: suffix = "st"
		elif place == 2: suffix = "nd"
		elif place == 3: suffix = "rd"
		message_label.text = "You finished %d%s!\nPress R to race again" % [place, suffix]
