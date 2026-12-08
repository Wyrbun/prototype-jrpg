extends SceneTree
# Hands stay on the arms (Thiago, 5 Dec: "make sure they are attached to the
# arm and never floating"). Some sleeves tilted back while the hand sat
# forward (the Assassin's hands, the Archer's bow hand, the Cleric's right
# hand: up to 7 cm apart). The lower sleeve now runs from the elbow to the
# hand. Checked on every class, Albert, Merlowe, the Captain and townsfolk
# and soldiers of every outfit: each hand ball overlaps its sleeve, and a
# hand (a ball, or the Monk's wrapped fist) rides on the forearm, so it stays joined however the arm moves.
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1

## How far a point is outside a box / cylinder / ball mesh (negative: inside).
func _sd(mi: MeshInstance3D, world_p: Vector3) -> float:
	var p := mi.global_transform.affine_inverse() * world_p
	var m := mi.mesh
	if m is BoxMesh:
		var h: Vector3 = (m as BoxMesh).size * 0.5
		var q := p.abs() - h
		return Vector3(maxf(q.x, 0), maxf(q.y, 0), maxf(q.z, 0)).length() + minf(maxf(q.x, maxf(q.y, q.z)), 0.0)
	if m is CylinderMesh:
		var c := m as CylinderMesh
		var t := clampf(p.y / c.height + 0.5, 0, 1)
		var r := lerpf(c.bottom_radius, c.top_radius, t)
		var dr := Vector2(p.x, p.z).length() - r
		var dy := absf(p.y) - c.height * 0.5
		return Vector2(maxf(dr, 0), maxf(dy, 0)).length() + minf(maxf(dr, dy), 0.0)
	return 99.0

func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	var list := []
	for cls in ["knight", "archer", "mage", "assassin", "cleric", "monk"]:
		list.append([cls, "res://scenes/characters/%s.tscn" % cls, {}])
	list.append(["Albert", FieldScene.PROLOGUE_PARTY[1], Cast.ALBERT])
	list.append(["Merlowe", FieldScene.PROLOGUE_PARTY[2], Cast.MERLOWE])
	list.append(["the Captain", "res://scenes/characters/knight.tscn", Cast.CAPTAIN])
	for i in Npc.OUTFITS.size():
		list.append(["a townsfolk (%s)" % Npc.OUTFITS[i], "res://scenes/characters/knight.tscn", Npc.random_look(40 + i, {"outfit": Npc.OUTFITS[i]})])
	list.append(["a soldier", "res://scenes/characters/knight.tscn", Npc.soldier_look(7)])
	var x := 0.0
	var figs := []
	for e in list:
		var c := (load(e[1]) as PackedScene).instantiate() as Combatant
		world.add_child(c)
		c.position.x = x
		x += 3.0
		if not e[2].is_empty():
			Npc.restyle(c, e[2])
		figs.append(c)
	await process_frame
	await process_frame
	var worst := 1.0
	var worst_at := ""
	var hands := 0
	var riding := true
	for k in list.size():
		var c: Combatant = figs[k]
		for side in ["L", "R"]:
			var fore := c.find_child("Forearm" + side, true, false) as Node3D
			if fore == null:
				continue
			var balls := []
			var sleeves := []
			for n in fore.get_children():
				if n is MeshInstance3D:
					var fist: bool = n.mesh is BoxMesh and (n.mesh as BoxMesh).size[(n.mesh as BoxMesh).size.max_axis_index()] <= 0.18 and (n.mesh as BoxMesh).size[(n.mesh as BoxMesh).size.min_axis_index()] >= 0.08
					if n.mesh is SphereMesh or fist: balls.append(n)
					else: sleeves.append(n)
			if balls.is_empty():
				continue
			balls.sort_custom(func(a, b): return a.global_position.y < b.global_position.y)
			var hand: MeshInstance3D = balls[0]
			for b in balls:
				if b != hand: sleeves.append(b)  # (only the lowest is the hand)
			var r: float = ((hand.mesh as SphereMesh).radius if hand.mesh is SphereMesh else (hand.mesh as BoxMesh).size[(hand.mesh as BoxMesh).size.max_axis_index()] * 0.5) * hand.global_transform.basis.get_scale().x
			var gap := 99.0
			for o in sleeves:
				gap = minf(gap, _sd(o, hand.global_position) * hand.global_transform.basis.get_scale().x)
			hands += 1
			riding = riding and hand.get_parent() == fore
			if r - gap < worst:
				worst = r - gap
				worst_at = "%s, %s hand" % [list[k][0], "left" if side == "L" else "right"]
	check(hands >= 2 * list.size() - 2, "hands found on the forearms (%d)" % hands)
	check(worst >= 0.015, "every hand overlaps its sleeve (least %.3f m: %s)" % [worst, worst_at])
	check(riding, "each hand rides on its forearm (moves with it)")
	print("FAILS: %d" % fails)
	quit()
