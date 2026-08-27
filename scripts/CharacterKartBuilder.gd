class_name CharacterKartBuilder
extends RefCounted

# builds a blocky, low-poly kart + rider out of primitive meshes. no
# imported models at all, everything here is boxes/capsules/cones so it
# naturally lands in the ps1-era "chunky mascot" look.

static func _mat(color: Color, unshaded: bool = true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if unshaded else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return m

static func _box(size: Vector3, pos: Vector3, color: Color, parent: Node3D, rot_y: float = 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = _mat(color)
	inst.position = pos
	inst.rotation.y = rot_y
	parent.add_child(inst)
	return inst

static func _cyl(radius: float, height: float, pos: Vector3, color: Color, parent: Node3D, rot_z: float = 0.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = _mat(color)
	inst.position = pos
	inst.rotation.z = rot_z
	parent.add_child(inst)
	return inst

static func _cone(radius: float, height: float, pos: Vector3, color: Color, parent: Node3D, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = _mat(color)
	inst.position = pos
	inst.rotation = rot
	parent.add_child(inst)
	return inst

static func _capsule(radius: float, height: float, pos: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = _mat(color)
	inst.position = pos
	parent.add_child(inst)
	return inst


static func build_kart_chassis(parent: Node3D, color: Color) -> void:
	# body tub
	_box(Vector3(1.6, 0.5, 2.6), Vector3(0, 0.45, 0), color, parent)
	# nose
	_box(Vector3(1.2, 0.4, 0.6), Vector3(0, 0.4, -1.5), color.darkened(0.1), parent)
	# 4 wheels
	var wheel_color := Color(0.05, 0.05, 0.05)
	var wy := 0.35
	_cyl(0.35, 0.3, Vector3(-0.9, wy, -0.9), wheel_color, parent, PI / 2)
	_cyl(0.35, 0.3, Vector3(0.9, wy, -0.9), wheel_color, parent, PI / 2)
	_cyl(0.35, 0.3, Vector3(-0.9, wy, 0.9), wheel_color, parent, PI / 2)
	_cyl(0.35, 0.3, Vector3(0.9, wy, 0.9), wheel_color, parent, PI / 2)


static func build_rider(parent: Node3D, mascot: Dictionary) -> void:
	var body_color: Color = mascot.get("body_color", Color.WHITE)
	var secondary_color: Color = mascot.get("secondary_color", Color.WHITE)
	var accent_color: Color = mascot.get("accent_color", Color.ORANGE)
	var head_style: String = mascot.get("head_style", "penguin")
	var seat_y := 0.75

	match head_style:
		"penguin":
			_capsule(0.45, 1.1, Vector3(0, seat_y + 0.55, 0.1), body_color, parent)
			_capsule(0.28, 0.75, Vector3(0, seat_y + 0.5, 0.3), secondary_color, parent)
			_box(Vector3(0.18, 0.12, 0.2), Vector3(0, seat_y + 0.95, 0.5), accent_color, parent)
			_box(Vector3(0.08, 0.08, 0.05), Vector3(-0.13, seat_y + 1.05, 0.55), Color.BLACK, parent)
			_box(Vector3(0.08, 0.08, 0.05), Vector3(0.13, seat_y + 1.05, 0.55), Color.BLACK, parent)
			_box(Vector3(0.3, 0.12, 0.35), Vector3(-0.35, seat_y - 0.15, -0.1), accent_color, parent)
			_box(Vector3(0.3, 0.12, 0.35), Vector3(0.35, seat_y - 0.15, -0.1), accent_color, parent)

		"horns":
			_box(Vector3(0.8, 1.0, 0.8), Vector3(0, seat_y + 0.5, 0.1), body_color, parent)
			_box(Vector3(0.4, 0.5, 0.4), Vector3(0, seat_y + 1.1, 0.25), secondary_color, parent)
			_cone(0.1, 0.4, Vector3(-0.18, seat_y + 1.55, 0.25), accent_color, parent, Vector3(0, 0, deg_to_rad(-20)))
			_cone(0.1, 0.4, Vector3(0.18, seat_y + 1.55, 0.25), accent_color, parent, Vector3(0, 0, deg_to_rad(20)))
			_box(Vector3(0.06, 0.06, 0.05), Vector3(-0.13, seat_y + 1.1, 0.46), Color.BLACK, parent)
			_box(Vector3(0.06, 0.06, 0.05), Vector3(0.13, seat_y + 1.1, 0.46), Color.BLACK, parent)

		"dragon":
			_capsule(0.4, 1.0, Vector3(0, seat_y + 0.5, 0.1), body_color, parent)
			_box(Vector3(0.3, 0.3, 0.5), Vector3(0, seat_y + 0.85, 0.45), body_color, parent)
			_box(Vector3(0.12, 0.12, 0.25), Vector3(0, seat_y + 0.75, 0.75), secondary_color, parent)
			_cone(0.18, 0.3, Vector3(-0.15, seat_y + 1.15, 0.35), body_color.darkened(0.2), parent)
			_cone(0.18, 0.3, Vector3(0.15, seat_y + 1.15, 0.35), body_color.darkened(0.2), parent)
			_box(Vector3(0.06, 0.06, 0.05), Vector3(-0.1, seat_y + 0.85, 0.68), Color.WHITE, parent)
			_box(Vector3(0.06, 0.06, 0.05), Vector3(0.1, seat_y + 0.85, 0.68), Color.WHITE, parent)

		"blob":
			_capsule(0.5, 1.0, Vector3(0, seat_y + 0.55, 0.1), body_color, parent)
			_capsule(0.14, 0.22, Vector3(-0.16, seat_y + 0.95, 0.42), Color.WHITE, parent)
			_capsule(0.14, 0.22, Vector3(0.16, seat_y + 0.95, 0.42), Color.WHITE, parent)
			_box(Vector3(0.06, 0.06, 0.05), Vector3(-0.16, seat_y + 0.92, 0.5), Color.BLACK, parent)
			_box(Vector3(0.06, 0.06, 0.05), Vector3(0.16, seat_y + 0.92, 0.5), Color.BLACK, parent)
			_box(Vector3(0.28, 0.1, 0.3), Vector3(0, seat_y + 0.55, 0.42), secondary_color, parent)


static func build(mascot: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Visual_" + String(mascot.get("name", "Kart"))
	var chassis_color: Color = mascot.get("chassis_color", Color(0.5, 0.5, 0.5))
	build_kart_chassis(root, chassis_color)
	build_rider(root, mascot)
	return root
