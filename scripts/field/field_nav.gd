class_name FieldNav
extends RefCounted
## A walking grid for people in a room (NPCs on the field): built from the
## room's solid shapes (CSG with collision: walls, tents, crates, fences...)
## so scripted walks go round things instead of through them (Thiago).
## People standing about count too (`people`), so nobody walks through
## someone. The invisible bounds (the "ramp" group) don't: NPCs may leave
## the camp down the road.
##
## route(from, to) gives the corners to walk through (A* on the grid, then
## straightened where there's a clear line). inside_obstacle() is for tests.

const CELL := 0.4
## How far from things people keep (their half width, about).
const RADIUS := 0.45

var grid := AStarGrid2D.new()
var area := Rect2()
## [global transform, half size] of each solid (for the tests' check).
var boxes: Array = []


## Builds the grid over `area` (x, z) from `root`'s solids, plus people
## standing at `people` (positions).
static func build(root: Node3D, area_xz: Rect2, people: Array = []) -> FieldNav:
	var nav := FieldNav.new()
	nav.area = area_xz
	nav.grid.region = Rect2i(0, 0, int(ceil(area_xz.size.x / CELL)), int(ceil(area_xz.size.y / CELL)))
	nav.grid.cell_size = Vector2.ONE
	nav.grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.grid.update()
	for shape in root.find_children("*", "CSGShape3D", true, false):
		nav._add_shape(shape as CSGShape3D)
	for p in people:
		nav._block_box(Transform3D(Basis(), Vector3(p)), Vector3(0.3, 0.9, 0.3), false)
	return nav


func _add_shape(shape: CSGShape3D) -> void:
	if not shape.use_collision or shape.is_in_group("ramp") or not shape.is_inside_tree():
		return
	var n: Node = shape.get_parent()
	while n:
		if n is Combatant or n.is_in_group("ramp"):
			return  # someone's own "post" (they move), or the bounds
		n = n.get_parent()
	var half := Vector3.ZERO
	if shape is CSGBox3D:
		half = (shape as CSGBox3D).size / 2.0
	elif shape is CSGCylinder3D:
		var r := (shape as CSGCylinder3D).radius
		half = Vector3(r, (shape as CSGCylinder3D).height / 2.0, r)
	else:
		return
	var xf := shape.global_transform
	# Only what stands in a walker's way (not floors, not things overhead).
	var bottom := (xf * Vector3(0, -half.y, 0)).y
	var top := (xf * Vector3(0, half.y, 0)).y
	if top < 0.3 or bottom > 1.8:
		return
	if half.x * half.z > 300.0:
		return  # the ground
	_block_box(xf, half, true)


## Marks every cell a box (grown by RADIUS) covers.
func _block_box(xf: Transform3D, half: Vector3, keep: bool) -> void:
	if keep:
		boxes.append([xf, half])
	var reach := Vector2(half.x, half.z).length() + RADIUS
	var c := xf.origin
	var lo := _cell(Vector3(c.x - reach, 0, c.z - reach))
	var hi := _cell(Vector3(c.x + reach, 0, c.z + reach))
	var inv := xf.affine_inverse()
	for cx in range(maxi(lo.x, 0), mini(hi.x, grid.region.size.x - 1) + 1):
		for cz in range(maxi(lo.y, 0), mini(hi.y, grid.region.size.y - 1) + 1):
			var p := _point(Vector2i(cx, cz))
			p.y = c.y
			var local := inv * p
			# (the box's own scale is in its transform; compare in its units)
			var s := xf.basis.get_scale()
			if absf(local.x) <= half.x + RADIUS / maxf(s.x, 0.01) and absf(local.z) <= half.z + RADIUS / maxf(s.z, 0.01):
				grid.set_point_solid(Vector2i(cx, cz), true)


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor((p.x - area.position.x) / CELL)), int(floor((p.z - area.position.y) / CELL)))


func _point(cell: Vector2i) -> Vector3:
	return Vector3(area.position.x + (cell.x + 0.5) * CELL, 0, area.position.y + (cell.y + 0.5) * CELL)


func _inside(cell: Vector2i) -> bool:
	return grid.is_in_boundsv(cell)


func blocked(p: Vector3) -> bool:
	var cell := _cell(p)
	return not _inside(cell) or grid.is_point_solid(cell)


## The nearest free cell to a point (a walker starting or ending against
## something).
func _free_near(p: Vector3) -> Vector2i:
	var cell := _cell(p)
	cell.x = clampi(cell.x, 0, grid.region.size.x - 1)
	cell.y = clampi(cell.y, 0, grid.region.size.y - 1)
	if not grid.is_point_solid(cell):
		return cell
	for r in range(1, 20):
		var best := Vector2i(-1, -1)
		var best_d := INF
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var c := cell + Vector2i(dx, dz)
				if _inside(c) and not grid.is_point_solid(c):
					var d := _point(c).distance_squared_to(Vector3(p.x, 0, p.z))
					if d < best_d:
						best = c
						best_d = d
		if best.x >= 0:
			return best
	return cell


## The corners to walk through from `from` to `to` (the last one `to`, or
## the nearest free spot to it).
func route(from: Vector3, to: Vector3) -> Array[Vector3]:
	var a := _free_near(from)
	var b := _free_near(to)
	var cells := grid.get_id_path(a, b, true)
	var out: Array[Vector3] = []
	if cells.is_empty():
		out.append(to)
		return out
	var pts: Array[Vector3] = []
	for c in cells:
		pts.append(_point(c))
	var end := to if not blocked(to) else _point(b)
	pts[pts.size() - 1] = end
	# Straighten: from each corner, on to the furthest point in plain sight.
	var at := Vector3(from.x, 0, from.z)
	var i := 0
	while i < pts.size() - 1:
		var j := pts.size() - 1
		while j > i and not clear(at, pts[j]):
			j -= 1
		if j == i:
			j = i + 1
		out.append(pts[j])
		at = pts[j]
		i = j
	if out.is_empty():
		out.append(end)
	for k in out.size():
		out[k].y = to.y
	return out


## True if nothing's in the way along a straight line.
func clear(a: Vector3, b: Vector3) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z)
	var steps := int(ceil(d.length() / (CELL * 0.5)))
	for s in range(1, steps + 1):
		var p := a.lerp(b, float(s) / steps)
		if blocked(p) and not _cell(p) == _cell(a):
			return false
	return true


## For tests: is the point inside a solid (grown by `pad`)?
func inside_obstacle(p: Vector3, pad := 0.1) -> bool:
	for box in boxes:
		var xf: Transform3D = box[0]
		var half: Vector3 = box[1]
		var local := xf.affine_inverse() * Vector3(p.x, xf.origin.y, p.z)
		if absf(local.x) <= half.x + pad and absf(local.z) <= half.z + pad:
			return true
	return false
