class_name Props
extends RefCounted
## Low-poly building blocks for cutscene sets, in the PS1 material (the
## figures' wobble): boxes, cylinders, balls, and ready-made pieces (cars,
## rubble, grass, road slabs, ruined walls, lights). Colours are muted.

const RUST := Color(0.46, 0.27, 0.17)
const RUST_DARK := Color(0.3, 0.19, 0.13)
const CONCRETE := Color(0.5, 0.49, 0.46)
const CONCRETE_DARK := Color(0.34, 0.33, 0.31)
const ASPHALT := Color(0.24, 0.24, 0.25)
const GRASS := Color(0.3, 0.36, 0.25)
const GRASS_DARK := Color(0.23, 0.29, 0.2)
const DIRT := Color(0.34, 0.29, 0.23)
const STEEL := Color(0.42, 0.45, 0.5)
const STEEL_DARK := Color(0.2, 0.22, 0.26)
const WINDOW := Color(0.08, 0.09, 0.11)
const OLIVE := Color(0.36, 0.38, 0.27)
const CLOTH := Color(0.55, 0.42, 0.3)
const LAMP := Color(1.0, 0.78, 0.45)


static func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _put(parent, mesh, pos, color, rot)


static func cyl(parent: Node3D, top: float, bottom: float, height: float, pos: Vector3, color: Color,
		rot := Vector3.ZERO, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return _put(parent, mesh, pos, color, rot)


static func ball(parent: Node3D, radius: float, pos: Vector3, color: Color, sides := 6) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = sides
	mesh.rings = maxi(sides / 2, 3)
	return _put(parent, mesh, pos, color, Vector3.ZERO)


## Something that glows (unlit), e.g. a window at night or a lamp.
static func glow(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func light(parent: Node3D, pos: Vector3, color: Color, energy := 1.5, reach := 6.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	parent.add_child(l)
	return l


static func _put(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, rot: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = Figure.material(color)
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi


static func node(parent: Node3D, pos := Vector3.ZERO, yaw := 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = yaw
	parent.add_child(n)
	return n


# --- Pieces ------------------------------------------------------------------

static func ground(parent: Node3D, size: Vector2, color: Color, y := 0.0) -> void:
	box(parent, Vector3(size.x, 0.4, size.y), Vector3(0, y - 0.2, 0), color)


## An old car, rusted: body, cabin, wheels (some gone), tipped a little.
static func car(parent: Node3D, pos: Vector3, yaw: float, color: Color, rng: RandomNumberGenerator, wrecked := true) -> Node3D:
	var c := node(parent, pos, yaw)
	if wrecked:
		c.rotation_degrees.x = rng.randf_range(-4, 4)
		c.rotation_degrees.z = rng.randf_range(-6, 6)
	box(c, Vector3(1.8, 0.55, 4.0), Vector3(0, 0.6, 0), color)
	box(c, Vector3(1.6, 0.5, 2.0), Vector3(0, 1.1, 0.2), color.darkened(0.1))
	box(c, Vector3(1.62, 0.36, 1.6), Vector3(0, 1.12, 0.2), WINDOW)
	box(c, Vector3(1.7, 0.1, 0.3), Vector3(0, 0.45, -2.05), STEEL_DARK)
	for wx in [-0.85, 0.85]:
		for wz in [-1.3, 1.3]:
			if wrecked and rng.randf() < 0.3:
				continue
			cyl(c, 0.34, 0.34, 0.24, Vector3(wx, 0.34, wz), Color(0.12, 0.12, 0.13), Vector3(0, 0, 90), 8)
	return c


static func rubble(parent: Node3D, center: Vector3, radius: float, count: int, rng: RandomNumberGenerator,
		colors := [CONCRETE, CONCRETE_DARK, RUST_DARK]) -> void:
	for i in count:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * radius
		var s := rng.randf_range(0.2, 0.7) * (1.0 - r / radius * 0.5)
		box(parent, Vector3(s * rng.randf_range(0.8, 1.6), s * rng.randf_range(0.5, 1.0), s * rng.randf_range(0.8, 1.6)),
				center + Vector3(cos(a) * r, s * 0.3, sin(a) * r), colors[rng.randi() % colors.size()],
				Vector3(rng.randf_range(-25, 25), rng.randf() * 360.0, rng.randf_range(-25, 25)))


static func grass(parent: Node3D, center: Vector3, size: Vector2, count: int, rng: RandomNumberGenerator) -> void:
	for i in count:
		var p := center + Vector3(rng.randf_range(-size.x, size.x) / 2.0, 0, rng.randf_range(-size.y, size.y) / 2.0)
		var h := rng.randf_range(0.25, 0.6)
		cyl(parent, 0.0, rng.randf_range(0.12, 0.22), h, p + Vector3(0, h / 2.0, 0),
				GRASS.lerp(GRASS_DARK, rng.randf()).lightened(rng.randf_range(0.0, 0.12)), Vector3(0, rng.randf() * 360.0, 0), 3)


## A stretch of cracked road along Z: slabs, some tipped or missing.
static func road(parent: Node3D, start: Vector3, length: float, width: float, rng: RandomNumberGenerator,
		missing := 0.15) -> void:
	var slab := 3.0
	var n := int(length / slab)
	for i in n:
		if rng.randf() < missing:
			continue
		var z := start.z - i * slab - slab / 2.0
		box(parent, Vector3(width * rng.randf_range(0.85, 1.0), 0.2, slab * 0.95),
				Vector3(start.x + rng.randf_range(-0.2, 0.2), start.y + rng.randf_range(-0.05, 0.08), z), ASPHALT.lightened(rng.randf_range(0, 0.06)),
				Vector3(rng.randf_range(-3, 3), rng.randf_range(-3, 3), rng.randf_range(-3, 3)))
		if rng.randf() < 0.5:
			box(parent, Vector3(0.15, 0.03, slab * 0.4), Vector3(start.x, start.y + 0.11, z), Color(0.6, 0.56, 0.4))


## A ruined wall along X with window holes and a broken top.
static func ruined_wall(parent: Node3D, pos: Vector3, width: float, height: float, yaw: float,
		color: Color, rng: RandomNumberGenerator, windows := true) -> Node3D:
	var w := node(parent, pos, yaw)
	var cols := int(width / 1.6)
	for i in cols:
		var x := -width / 2.0 + 0.8 + i * 1.6
		var h := height * rng.randf_range(0.55, 1.0) if rng.randf() < 0.5 else height
		if windows:
			# Pillar between windows, a sill and a lintel.
			box(w, Vector3(0.5, h, 0.4), Vector3(x - 0.55, h / 2.0, 0), color)
			box(w, Vector3(1.1, 0.9, 0.4), Vector3(x + 0.25, 0.45, 0), color)
			if h > 2.4:
				box(w, Vector3(1.1, h - 2.2, 0.4), Vector3(x + 0.25, 2.2 + (h - 2.2) / 2.0, 0), color)
		else:
			box(w, Vector3(1.6, h, 0.4), Vector3(x, h / 2.0, 0), color)
	return w


## A wooden lamp: post, glowing lantern, light.
static func lantern(parent: Node3D, pos: Vector3, height := 2.4) -> void:
	box(parent, Vector3(0.12, height, 0.12), pos + Vector3(0, height / 2.0, 0), Color(0.3, 0.22, 0.14))
	glow(parent, Vector3(0.22, 0.28, 0.22), pos + Vector3(0, height + 0.1, 0), LAMP)
	light(parent, pos + Vector3(0, height, 0), LAMP, 1.2, 5.0)
