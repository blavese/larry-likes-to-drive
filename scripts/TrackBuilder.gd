class_name TrackBuilder
extends RefCounted

# builds a simple oval circuit: a ribbon-extruded road mesh + matching
# collision, side barriers, a grass floor, and evenly spaced checkpoints.
# everything is generated from one parametric ellipse so there's no
# hand-authored geometry to get subtly wrong.

const RADIUS_X := 34.0
const RADIUS_Z := 22.0
const SEGMENTS := 72
const ROAD_WIDTH := 9.0
const BARRIER_HEIGHT := 1.6
const CHECKPOINT_EVERY := 6

const ROAD_COLOR := Color(0.20, 0.19, 0.24)
const STRIPE_COLOR := Color(0.92, 0.92, 0.85)
const BARRIER_COLOR := Color(0.78, 0.18, 0.16)
const GRASS_COLOR := Color(0.07, 0.32, 0.15)


static func build_path() -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in range(SEGMENTS):
		var t := TAU * float(i) / float(SEGMENTS)
		points.append(Vector3(cos(t) * RADIUS_X, 0.0, sin(t) * RADIUS_Z))
	return points


static func _edge_points(points: PackedVector3Array, width: float) -> Dictionary:
	var n := points.size()
	var lefts := PackedVector3Array()
	var rights := PackedVector3Array()
	for i in range(n):
		var prev: Vector3 = points[(i - 1 + n) % n]
		var next: Vector3 = points[(i + 1) % n]
		var dir: Vector3 = (next - prev).normalized()
		var perp: Vector3 = dir.cross(Vector3.UP).normalized()
		lefts.append(points[i] - perp * (width * 0.5))
		rights.append(points[i] + perp * (width * 0.5))
	return {"lefts": lefts, "rights": rights}


static func _ribbon_mesh(lefts: PackedVector3Array, rights: PackedVector3Array, color: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(color)

	var n := lefts.size()
	for i in range(n):
		var j := (i + 1) % n
		st.add_vertex(lefts[i])
		st.add_vertex(rights[i])
		st.add_vertex(rights[j])

		st.add_vertex(lefts[i])
		st.add_vertex(rights[j])
		st.add_vertex(lefts[j])

	st.generate_normals()
	return st.commit()


static func _flat_material(color: Color, unshaded: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if unshaded else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mat.vertex_color_use_as_albedo = true
	return mat


static func build(parent: Node3D) -> Dictionary:
	var path := build_path()
	var edges := _edge_points(path, ROAD_WIDTH)
	var lefts: PackedVector3Array = edges["lefts"]
	var rights: PackedVector3Array = edges["rights"]

	# grass floor, big enough to sit well under the whole track
	var grass := MeshInstance3D.new()
	var grass_mesh := PlaneMesh.new()
	grass_mesh.size = Vector2((RADIUS_X + 20.0) * 2.0, (RADIUS_Z + 20.0) * 2.0)
	grass.mesh = grass_mesh
	grass.material_override = _flat_material(GRASS_COLOR)
	grass.position = Vector3(0, -0.05, 0)
	parent.add_child(grass)

	# safety net so a kart clipping past a barrier settles instead of
	# falling forever
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3((RADIUS_X + 40.0) * 2.0, 1.0, (RADIUS_Z + 40.0) * 2.0)
	floor_shape.shape = floor_box
	floor_shape.position = Vector3(0, -3.0, 0)
	floor_body.add_child(floor_shape)
	parent.add_child(floor_body)

	# road surface, visual + collision
	var road_mesh := _ribbon_mesh(lefts, rights, ROAD_COLOR)
	var road := MeshInstance3D.new()
	road.mesh = road_mesh
	road.material_override = _flat_material(ROAD_COLOR)
	parent.add_child(road)

	var road_body := StaticBody3D.new()
	var road_shape := CollisionShape3D.new()
	road_shape.shape = road_mesh.create_trimesh_shape()
	road_body.add_child(road_shape)
	parent.add_child(road_body)

	# a thin racing stripe down the centerline so the track reads as
	# "moving" even with flat unshaded colors
	var stripe_edges := _edge_points(path, 0.6)
	var stripe_mesh := _ribbon_mesh(stripe_edges["lefts"], stripe_edges["rights"], STRIPE_COLOR)
	var stripe := MeshInstance3D.new()
	stripe.mesh = stripe_mesh
	stripe.material_override = _flat_material(STRIPE_COLOR, true)
	stripe.position = Vector3(0, 0.02, 0)
	parent.add_child(stripe)

	# barriers along both edges so karts can't drive off into the grass
	_build_barrier(parent, lefts)
	_build_barrier(parent, rights)

	# checkpoints, evenly spaced, last one doubles as start/finish
	var checkpoints: Array[Area3D] = []
	var i := 0
	var checkpoint_index := 0
	while i < path.size():
		var cp := _build_checkpoint(parent, path, lefts, rights, i, checkpoint_index)
		checkpoints.append(cp)
		checkpoint_index += 1
		i += CHECKPOINT_EVERY

	var start_pos: Vector3 = path[0] + Vector3(0, 0.5, 0)
	var start_dir: Vector3 = (path[1] - path[path.size() - 1]).normalized()

	return {
		"path": path,
		"checkpoints": checkpoints,
		"start_position": start_pos,
		"start_direction": start_dir,
	}


static func _build_barrier(parent: Node3D, edge: PackedVector3Array) -> void:
	var n := edge.size()
	var top := PackedVector3Array()
	for p in edge:
		top.append(p + Vector3(0, BARRIER_HEIGHT, 0))

	var mesh := _ribbon_mesh(edge, top, BARRIER_COLOR)
	var wall := MeshInstance3D.new()
	wall.mesh = mesh
	wall.material_override = _flat_material(BARRIER_COLOR, true)
	parent.add_child(wall)

	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	parent.add_child(body)


static func _build_checkpoint(parent: Node3D, path: PackedVector3Array, lefts: PackedVector3Array,
		rights: PackedVector3Array, i: int, index: int) -> Area3D:
	var area := Area3D.new()
	area.name = "Checkpoint%d" % index

	# script must be attached before the node enters the tree, otherwise
	# _ready() (which wires up the body_entered signal) never fires
	var script := load("res://scripts/Checkpoint.gd")
	area.set_script(script)
	area.checkpoint_index = index

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(ROAD_WIDTH, 3.0, 1.0)
	shape.shape = box
	area.add_child(shape)
	area.collision_layer = 0
	area.collision_mask = 2 # karts live on layer 2, see Kart setup in Main.gd
	area.position = path[i]

	parent.add_child(area)

	var next_i := (i + 1) % path.size()
	var dir: Vector3 = (path[next_i] - path[i]).normalized()
	if dir.length() > 0.001:
		area.look_at(area.global_position + dir, Vector3.UP)

	return area
