class_name WyrGear
## Wyr's gear through the Prologue's last fight (on a figure, field or
## battle): the fall breaks the helmet (the plume gone, a crack across the
## dome) and the shield (gone: left on the floor); then Aurora, on Wyr's
## arm in its place: an old segmented bracer with her round blue core,
## and Wyr's eyes glowing blue. The figure's parts aren't named, so they're
## found by their shape and colour (see Figure, "knight").

const EYES_GLOW := Color(0.45, 0.8, 1.0)
const BRACER := Color(0.42, 0.44, 0.46)
const CORE := Color(0.55, 0.85, 1.0)


static func _meshes(fig: Node) -> Array:
	return fig.find_children("*", "MeshInstance3D", true, false)


static func _box_is(mi: MeshInstance3D, size: Vector3) -> bool:
	return mi.mesh is BoxMesh and (mi.mesh as BoxMesh).size.is_equal_approx(size)


## The shield's three boxes (the kite, the cross's two bars).
static func _shield(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.07, 0.62, 0.44)) \
			or _box_is(mi, Vector3(0.08, 0.5, 0.07)) or _box_is(mi, Vector3(0.08, 0.07, 0.34)))


## The helmet's plume (a box in the class colour on top).
static func _plume(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.07, 0.14, 0.18)))


static func _eyes(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.05, 0.055, 0.02)))


## The left arm (where the shield was, and where Aurora goes).
static func _left_arm(fig: Node) -> MeshInstance3D:
	for mi in _meshes(fig):
		if _box_is(mi, Vector3(0.13, 0.46, 0.14)) and mi.get_parent().name == "ArmL":
			return mi
	return null


## After the fall: the plume knocked off, a crack across the dome, the
## shield gone.
static func break_gear(fig: Node) -> void:
	if fig == null or fig.has_meta("gear_broken"):
		return
	fig.set_meta("gear_broken", true)
	for mi in _plume(fig) + _shield(fig):
		mi.visible = false
	var plume: Array = _plume(fig)
	if not plume.is_empty():
		var dome: Node3D = plume[0].get_parent()
		var at: Vector3 = plume[0].position
		var c1 := Props.box(dome, Vector3(0.14, 0.012, 0.02), at + Vector3(0.05, -0.12, -0.16), Color(0.1, 0.1, 0.1), Vector3(0, 0, 25))
		var c2 := Props.box(dome, Vector3(0.08, 0.012, 0.02), at + Vector3(0.11, -0.16, -0.15), Color(0.1, 0.1, 0.1), Vector3(0, 0, -15))
		c1.name = "HelmCrack1"
		c2.name = "HelmCrack2"


## The helmet's pieces (the dome, its rim, the cracks).
static func _helm(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi):
		if String(mi.name).begins_with("HelmCrack"):
			return true
		if mi.mesh is ArrayMesh:  # the dome (an oval, baked)
			return mi.mesh.get_aabb().size.distance_to(Vector3(0.38, 0.28, 0.4)) < 0.03
		return mi.mesh is CylinderMesh and is_equal_approx((mi.mesh as CylinderMesh).top_radius, 0.205))


## Where the helmet sits (world).
static func helm_point(fig: Node) -> Vector3:
	var h := _helm(fig).filter(func(mi): return mi.mesh is ArrayMesh)
	return (h[0] as Node3D).global_position if not h.is_empty() else (fig as Node3D).global_position + Vector3(0, 1.4, 0)


## Wyr's lop ears (their pivots).
static func ears(fig: Node) -> Array:
	var out := []
	for mi in _meshes(fig):
		if _box_is(mi, Vector3(0.06, 0.42, 0.13)):
			out.append(mi.get_parent())
	return out


## The helmet off for good (after the landing): bare head, the ears free.
static func remove_helmet(fig: Node) -> void:
	if fig == null:
		return
	fig.set_meta("helmet_off", true)
	var head: Node3D = null
	for mi in _helm(fig) + _plume(fig):
		mi.visible = false
		if mi.mesh is ArrayMesh:
			head = mi.get_parent()
	if head and head.get_node_or_null("WyrHairTop") == null:
		_hair_top(head)


## The top of Wyr's hair, hidden under the helmet until now (Thiago's
## reference sheet: the same grey-brown as the fringe, side locks and
## ponytail): a flat, blocky crown down to the fringe, a few loose locks
## falling over the forehead and one sticking up, mussed from the fall.
## (Head-joint space: the head's centre at y 0.3, radius 0.165.)
static func _hair_top(head: Node3D) -> void:
	var hair := Node3D.new()
	hair.name = "WyrHairTop"
	head.add_child(hair)
	var c := Figure.WYR_HAIR
	# A flat, blocky crown (not a dome): a thin slab over the top of the
	# head, the back filled down to the ponytail.
	# (Thiago: shorter, close to the head.)
	Props.box(hair, Vector3(0.31, 0.07, 0.31), Vector3(0, 0.44, 0.015), c)
	Props.box(hair, Vector3(0.28, 0.1, 0.07), Vector3(0, 0.36, 0.13), c)
	Props.box(hair, Vector3(0.08, 0.12, 0.045), Vector3(-0.065, 0.315, -0.155), c, Vector3(-10, 0, -18))
	Props.box(hair, Vector3(0.08, 0.13, 0.045), Vector3(0.05, 0.31, -0.16), c, Vector3(-10, 0, 14))
	Props.box(hair, Vector3(0.06, 0.1, 0.04), Vector3(-0.005, 0.33, -0.17), c.darkened(0.08), Vector3(-14, 0, 4))
	Props.box(hair, Vector3(0.04, 0.07, 0.04), Vector3(0.03, 0.49, 0.0), c, Vector3(-20, 0, -25))


## Takes the helmet off the figure as a prop of its own (same pieces, same
## place, in the world), to be carried and dropped in a scene.
static func take_off(fig: Node3D) -> Node3D:
	var pieces := _helm(fig).filter(func(mi): return mi.visible)
	var prop := Node3D.new()
	prop.name = "WyrHelmet"
	fig.get_parent().add_child(prop)
	var at := helm_point(fig)
	prop.global_transform = Transform3D(fig.global_basis.orthonormalized(), at)
	for mi in pieces:
		var copy := (mi as MeshInstance3D).duplicate() as MeshInstance3D
		prop.add_child(copy)
		copy.global_transform = mi.global_transform
	remove_helmet(fig)
	return prop


## The cracked helmet on its own (lying on the chamber floor later).
static func helmet_prop(parent: Node3D) -> Node3D:
	var prop := Node3D.new()
	prop.name = "WyrHelmet"
	parent.add_child(prop)
	var dome := MeshInstance3D.new()
	var o := SphereMesh.new()
	o.radius = 1.0
	o.height = 2.0
	o.radial_segments = 8
	o.rings = 4
	dome.mesh = o
	dome.scale = Vector3(0.2, 0.14, 0.21)
	dome.material_override = Figure.material(Figure.STEEL)
	prop.add_child(dome)
	Props.cyl(prop, 0.205, 0.205, 0.05, Vector3(0, -0.035, 0), Figure.DARK_STEEL, Vector3.ZERO, 8)
	Props.box(prop, Vector3(0.14, 0.012, 0.02), Vector3(0.05, 0.06, -0.12), Color(0.1, 0.1, 0.1), Vector3(0, 0, 25))
	return prop


## Aurora on Wyr's arm (the shield's place): an old segmented bracer on the
## forearm, her round blue core on top; and Wyr's eyes glowing blue.
static func aurora_arm(fig: Node) -> void:
	if fig == null or fig.has_meta("aurora_arm"):
		return
	fig.set_meta("aurora_arm", true)
	for mi in _shield(fig):
		mi.visible = false
	var arm := _left_arm(fig)
	if arm:
		var holder := Node3D.new()
		holder.name = "AuroraBracer"
		arm.get_parent().add_child(holder)
		holder.position = arm.position + Vector3(-0.02, -0.1, 0)
		holder.rotation = arm.rotation
		for k in 3:
			Props.box(holder, Vector3(0.17, 0.06, 0.18), Vector3(0, -0.06 + k * 0.08, 0), BRACER.darkened(k * 0.08))
		Props.cyl(holder, 0.05, 0.05, 0.03, Vector3(-0.09, 0.03, 0), CORE, Vector3(0, 0, 90), 8)
		var glow := OmniLight3D.new()
		glow.light_color = CORE
		glow.light_energy = 0.4
		glow.omni_range = 1.2
		glow.position = Vector3(-0.2, 0.03, 0)
		holder.add_child(glow)
	for mi in _eyes(fig):
		(mi as MeshInstance3D).material_override = Figure.material(EYES_GLOW)


## The plates fan out into a shield (Defend / Parry), or fold back.
static func fan(fig: Node, open: bool) -> void:
	var holder := fig.find_child("AuroraBracer", true, false) as Node3D if fig else null
	if holder == null:
		return
	var plates := holder.get_children().filter(func(c): return c is MeshInstance3D and (c as MeshInstance3D).mesh is BoxMesh)
	for k in plates.size():
		var p: MeshInstance3D = plates[k]
		var t := p.create_tween().set_parallel()
		var spread := (k - 1) * 0.16 if open else 0.0
		t.tween_property(p, "position:y", (-0.06 + k * 0.08) + (spread if open else 0.0), 0.12)
		t.tween_property(p, "scale", Vector3(1.0, 1.0 + (2.2 if open else 0.0), 1.0 + (1.4 if open else 0.0)), 0.12)
