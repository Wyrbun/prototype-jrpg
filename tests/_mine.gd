extends SceneTree
# The Outskirts' hill and the mine's mouth: the hillside runs on past the
# room's edges both ways, earth is heaped over the entrance, the way in
# is open (nothing in the passage, people can walk up to it), and inside
# it goes down (a floor under the ramp, lower than the camp).
var f: FieldScene
var t := 0.0
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	OutskirtsDecor.arrival = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = FieldScene.OUTSKIRTS
	FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func _process(d):
	t += d
	if t < 1.0:
		return false
	var decor := f.room.get_node("Decor") as OutskirtsDecor
	# The hillside: slopes reaching past both edges of the room.
	var min_x := 0.0
	var max_x := 0.0
	for mi in decor.find_children("*", "MeshInstance3D", false, false):
		var p := (mi as Node3D).position
		if p.z < -20.0 and p.y > 2.0:
			min_x = minf(min_x, p.x)
			max_x = maxf(max_x, p.x)
	check(min_x < -30.0 and max_x > 30.0, "the hillside runs on past the room's edges (%.0f to %.0f)" % [min_x, max_x])
	check(not f.room.get_node("Geometry/CliffW").visible and f.room.get_node("Geometry/CliffW").use_collision, "the old cliff is only an unseen wall now")
	var earth := decor.get_node_or_null("MineEarth") as CSGCombiner3D
	check(earth != null and earth.get_child_count() >= 4, "earth heaped over the entrance")
	# Every part of it has a colour: the passage cut out of it too (its
	# faces were plain white under the doorway, Thiago 5 Dec).
	var bare: Array = earth.get_children().filter(func(c): return c is CSGBox3D and (c as CSGBox3D).material == null).map(func(c): return c.name)
	check(bare.is_empty(), "every part of the mine's earth has a material, the cut passage too (bare: %s)" % [bare])
	# The walkable ramp is hidden (the "ramp" group); a floor you can see
	# lies along it.
	var shown_floor := decor.get_node_or_null("MineFloor") as MeshInstance3D
	check(shown_floor != null and shown_floor.is_visible_in_tree() and shown_floor.rotation_degrees.x < -10.0, "a visible floor goes down into the mine under the doorway")
	# The way in is open, and goes down.
	var space := f.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(Vector3(0, 1.2, -12.0), Vector3(0, 1.2, -15.4))
	check(space.intersect_ray(ray).is_empty(), "nothing in the way at the mouth")
	var down := PhysicsRayQueryParameters3D.create(Vector3(0, 3.0, -17.5), Vector3(0, -5.0, -17.5))
	var hit := space.intersect_ray(down)
	check(not hit.is_empty() and float(hit["position"].y) < -0.3, "inside, the floor goes down (%.2f)" % (float(hit["position"].y) if not hit.is_empty() else 99.0))
	var door := f.room.get_node("Doors/Door_mine") as Node3D
	check(door.position.z > -15.8, "the way into the mine starts at its mouth")
	check(decor.nav != null and not decor.nav.blocked(Vector3(0, 0, -14.6)) and decor.nav.blocked(Vector3(2.2, 0, -14.6)), "people can walk up to the mouth, not through its timber wings")
	print("FAILS: ", fails)
	quit()
	return true
