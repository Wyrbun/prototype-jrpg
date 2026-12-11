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


## The shield's boxes: the kite, and the Kingdom's crest on it (the star's
## arms and the ring's segments; Thiago, 6 Dec).
static func _shield(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.07, 0.62, 0.44)) \
			or _box_is(mi, Vector3(0.075, 0.18, 0.18)) or _box_is(mi, Vector3(0.08, 0.06, 0.06)) \
			or _box_is(mi, Vector3(0.075, 0.03, 0.095)))


## The helmet's plume (a box in the class colour on top).
static func _plume(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.07, 0.14, 0.18)))


static func _eyes(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi): return _box_is(mi, Vector3(0.05, 0.055, 0.02)))


## The left arm (where the shield was, and where Aurora goes).
static func _left_arm(fig: Node) -> MeshInstance3D:
	# (The forearm, now the arm bends at the elbow: its lower half.)
	# (Its length depends on where the hand is: the sleeve's the long box.)
	var best: MeshInstance3D = null
	for mi in _meshes(fig):
		if mi.get_parent().name == "ForearmL" and mi.mesh is BoxMesh:
			var size := (mi.mesh as BoxMesh).size
			if absf(size.x - 0.13) < 0.005 and absf(size.z - 0.14) < 0.005 and size.y > 0.18 and (best == null or size.y > (best.mesh as BoxMesh).size.y):
				best = mi
	if best:
		return best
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
		var c1 := Props.box(dome, Vector3(0.14, 0.012, 0.02), at + Vector3(0.05, -0.1, -0.2), Color(0.1, 0.1, 0.1), Vector3(0, 0, 25))
		var c2 := Props.box(dome, Vector3(0.08, 0.012, 0.02), at + Vector3(0.11, -0.13, -0.18), Color(0.1, 0.1, 0.1), Vector3(0, 0, -15))
		c1.name = "HelmCrack1"
		c2.name = "HelmCrack2"


## The helmet's pieces (the dome, its rim, the cracks).
static func _helm(fig: Node) -> Array:
	return _meshes(fig).filter(func(mi):
		if String(mi.name).begins_with("HelmCrack"):
			return true
		return mi.mesh != null and mi.mesh.has_meta("wyr_helm"))


## Where the helmet sits (world).
static func helm_point(fig: Node) -> Vector3:
	var h := _helm(fig).filter(func(mi): return mi.mesh is ArrayMesh)
	return (h[0] as Node3D).global_position if not h.is_empty() else (fig as Node3D).global_position + Vector3(0, 1.4, 0)


## Wyr's lop ears (their pivots).
static func ears(fig: Node) -> Array:
	var out := []
	for ear_name in ["EarL", "EarR"]:
		var n := fig.find_child(ear_name, true, false)
		if n:
			out.append(n)
	if not out.is_empty():
		return out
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


## The top of Wyr's hair, hidden under the helmet until now: one faceted
## shell in the PS1 way, after Thiago's art of Wyr (23 Nov): parted in the
## middle at the crown, loose locks swept to either side over the forehead,
## long curtains framing the face down to the jaw, a short bob at the back
## over the low ponytail (no strand sticking up). (Head-joint space:
## the head a block from y 0.02 to 0.32, half width 0.17, a dome on it up
## to 0.465; eyes at about 0.18 to 0.24; the face toward -z.)
static func _hair_top(head: Node3D) -> void:
	var hair := MeshInstance3D.new()
	hair.name = "WyrHairTop"
	hair.mesh = hair_mesh()
	hair.material_override = Figure.material(Figure.WYR_HAIR)
	head.add_child(hair)
	_hair_locks(hair)


## Sculpted low-poly hair locks attached to WyrHairTop: center-parted
## wispy curtain bangs, layered temple/cheek tufts, and shaggy flared
## back-bob tips matching Wyr's reference sheet.
static func _hair_locks(parent: Node3D) -> void:
	var col := Figure.WYR_HAIR
	var shade := col.darkened(0.07)
	var light := col.lightened(0.05)
	# Two little inner brow wisps curving inward from the center part.
	for s in [-1.0, 1.0]:
		_lock_prism(parent, Vector3(s * 0.036, 0.345, -0.188), Vector3(0.038, 0.115, 0.032), Vector3(-12, s * 10, -s * 18), light)
		# Main swept curtain bangs arching from the center part out to the temples.
		_lock_prism(parent, Vector3(s * 0.095, 0.315, -0.182), Vector3(0.068, 0.165, 0.045), Vector3(-10, s * 22, s * 24), col)
		# Outer temple framing locks tucked beside/behind the lop ears.
		_lock_prism(parent, Vector3(s * 0.165, 0.215, -0.125), Vector3(0.056, 0.22, 0.062), Vector3(4, s * 18, s * 14), shade)
		_lock_prism(parent, Vector3(s * 0.188, 0.165, -0.055), Vector3(0.052, 0.21, 0.068), Vector3(8, s * 10, s * 18), col)
		# Shaggy back-side flared bob tufts (ref sheet back view).
		_lock_prism(parent, Vector3(s * 0.165, 0.135, 0.115), Vector3(0.072, 0.19, 0.068), Vector3(18, -s * 24, s * 24), col)
		_lock_prism(parent, Vector3(s * 0.085, 0.11, 0.188), Vector3(0.078, 0.16, 0.058), Vector3(22, -s * 12, s * 12), shade)
	# Crown volume puff & nape center tuft.
	_lock_prism(parent, Vector3(0.0, 0.105, 0.198), Vector3(0.085, 0.15, 0.055), Vector3(18, 0, 0), col)


static func _lock_prism(parent: Node3D, at: Vector3, size: Vector3, rot_deg: Vector3, col: Color) -> void:
	var cy := CylinderMesh.new()
	cy.top_radius = size.x * 0.52
	cy.bottom_radius = 0.008
	cy.height = size.y
	cy.radial_segments = 4
	cy.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cy
	mi.position = at
	mi.rotation_degrees = rot_deg
	mi.scale = Vector3(1.0, 1.0, maxf(size.z / maxf(size.x, 0.01), 0.35))
	mi.material_override = Figure.material(col)
	parent.add_child(mi)


## How many facets round the hair, and its rings (half widths, heights).
const HAIR_SIDES := 24
const HAIR_CROWN := Vector3(0.0, 0.515, 0.01)
const HAIR_RING_A := Vector2(0.138, 0.468)  # (half width, y)
const HAIR_RING_B := Vector2(0.19, 0.365)


## The hair's shell, flat-shaded.
static func hair_mesh() -> ArrayMesh:
	return _shell(_hair_rim, 1.0, true)


## Where the hair ends, going round from the front (degrees off the front,
## which side, which facet): height and how far out.
static func _hair_rim(off: float, side: float, k: int) -> Vector2:
	var jag := 0.0 if k % 2 == 0 else -0.042
	if off < 10.0:
		return Vector2(0.355, 0.184)  # crisp center parting over the forehead
	if off < 52.0:
		# Swept bangs arching outward toward the temples.
		return Vector2(lerpf(0.32, 0.205, (off - 10.0) / 42.0) + jag, 0.194)
	if off < 116.0:
		# Layered side curtains framing the cheeks.
		return Vector2(lerpf(0.145, 0.045, clampf((off - 52.0) / 36.0, 0.0, 1.0)) + jag * 1.35, 0.21)
	# Shaggy flared bob round the back.
	return Vector2(lerpf(0.055, 0.095, (off - 116.0) / 64.0) + jag * 1.1, 0.208)


## The helmet: the hair's own shape, a size up, in steel, its rim at the
## brow and round above the ears (Thiago, 23 Nov: the jump in size when it
## came off felt off; now the outline barely changes).
static func helm_mesh() -> ArrayMesh:
	var m := _shifted(_shell(_helm_rim, HELM_GROW, false), Vector3(0, -HELM_PART_Y, 0))
	m.set_meta("wyr_helm", "dome")
	return m


## The helmet's rim: a dark band round its lower edge.
static func helm_band_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var lo: Array = []
	var hi: Array = []
	for k in HAIR_SIDES:
		var ang := TAU * k / HAIR_SIDES
		var dir := Vector3(sin(ang), 0.0, -cos(ang))
		var sq := 1.0 / maxf(absf(dir.x), absf(dir.z))
		var round := lerpf(1.0, sq, 0.75)
		var off := absf(wrapf(rad_to_deg(ang), -180.0, 180.0))
		var r := _helm_rim(off, 0.0, 0)
		lo.append(dir * r.y * round * (HELM_GROW + 0.03) + Vector3(0, r.x - 0.005, 0))
		hi.append(dir * r.y * round * (HELM_GROW + 0.03) + Vector3(0, r.x + 0.035, 0))
	for k in HAIR_SIDES:
		var n := (k + 1) % HAIR_SIDES
		_quad(st, hi[k], hi[n], lo[n], lo[k])
	st.generate_normals()
	var m := _shifted(st.commit(), Vector3(0, -HELM_PART_Y, 0))
	m.set_meta("wyr_helm", "band")
	return m


const HELM_GROW := 1.07
## The helmet's parts sit this far above the head joint (the figure's rig
## takes parts from y 0.5 up as the head's), so their meshes are built this
## much lower.
const HELM_PART_Y := 0.30


static func _shifted(mesh: ArrayMesh, by: Vector3) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i] += by
	arrays[Mesh.ARRAY_VERTEX] = verts
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static func _helm_rim(off: float, _side: float, _k: int) -> Vector2:
	if off < 45.0:
		return Vector2(0.285, 0.186)  # the brow, clear of the eyes
	if off < 120.0:
		return Vector2(lerpf(0.285, 0.22, (off - 45.0) / 75.0), 0.19)
	return Vector2(lerpf(0.22, 0.2, (off - 120.0) / 60.0), 0.19)


## A shell from a point at the crown down to a rim (`rim`: see _hair_rim),
## on a squarish head; `grow` scales it out (the helmet sits over the hair's
## shape). Flat-shaded.
static func _shell(rim_at: Callable, grow: float, parted: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var ring_a: Array = []
	var ring_b: Array = []
	var rim: Array = []
	for k in HAIR_SIDES:
		var ang := TAU * k / HAIR_SIDES  # 0: straight ahead (the face)
		var dir := Vector3(sin(ang), 0.0, -cos(ang))
		# A rounded square, to sit on a blocky head.
		var sq := 1.0 / maxf(absf(dir.x), absf(dir.z))
		var round := lerpf(1.0, sq, 0.75)
		var off := absf(wrapf(rad_to_deg(ang), -180.0, 180.0))  # 0 front, 180 back
		var side := signf(dir.x)
		# The parting: a little dip down the middle at the front.
		var dip := 0.012 if parted and off < 12.0 else 0.0
		ring_a.append(dir * HAIR_RING_A.x * lerpf(1.0, sq, 0.4) * grow + Vector3(0, HAIR_RING_A.y * lerpf(1.0, grow, 0.5) - dip, 0.0))
		ring_b.append(dir * HAIR_RING_B.x * round * grow + Vector3(0, HAIR_RING_B.y - dip, 0.0))
		var r: Vector2 = rim_at.call(off, side, k)
		rim.append(dir * r.y * round * grow + Vector3(0, r.x, 0.0))
	var crown := HAIR_CROWN * Vector3(1, lerpf(1.0, grow, 0.5), 1)
	for k in HAIR_SIDES:
		var n := (k + 1) % HAIR_SIDES
		_tri(st, crown, ring_a[n], ring_a[k])
		_quad(st, ring_a[k], ring_a[n], ring_b[n], ring_b[k])
		_quad(st, ring_b[k], ring_b[n], rim[n], rim[k])
	st.generate_normals()
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)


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
	# The same pieces as on Wyr's head (the hair's shape, in steel), the
	# crack across the front. (Its meshes sit HELM_PART_Y low: lifted back.)
	for part in [[helm_mesh(), Figure.STEEL], [helm_band_mesh(), Figure.DARK_STEEL]]:
		var mi := MeshInstance3D.new()
		mi.mesh = part[0]
		mi.material_override = Figure.material(part[1])
		mi.position = Vector3(0, HELM_PART_Y - 0.25, 0)
		prop.add_child(mi)
	Props.box(prop, Vector3(0.14, 0.012, 0.02), Vector3(0.05, 0.2, -0.18), Color(0.1, 0.1, 0.1), Vector3(0, 0, 25))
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
		holder.position = arm.position + (Vector3(-0.02, 0.015, 0) if arm.get_parent().name == "ForearmL" else Vector3(-0.02, -0.1, 0))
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
