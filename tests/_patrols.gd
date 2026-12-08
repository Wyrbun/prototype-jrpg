extends SceneTree
# Every field enemy's patrol, in every room (Thiago, 5 Dec: one walked into
# a wall). The path from where it starts through each point (and back, or
# round) stays on the floor and clear of the room's solid parts: walls,
# shelves, crates, pillars, with the sentry's own width.
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1

const ROOMS := "res://scenes/field/rooms/"
const RADIUS := 0.35

func _initialize():
	_run.call_deferred()


func _run():
	var dir := DirAccess.open(ROOMS)
	var rooms: Array = []
	for f in dir.get_files():
		if f.ends_with(".tscn") and not f.begins_with("test_"):
			rooms.append(f)
	await process_frame
	var walkers := 0
	for f in rooms:
		var room := (load(ROOMS + f) as PackedScene).instantiate() as Node3D
		root.add_child(room)
		var solids: Array = []
		var floors: Array = []
		for n in room.find_children("*", "CSGBox3D", true, false):
			var b := n as CSGBox3D
			if not b.use_collision or b.is_in_group("ramp"):
				continue
			var box := b.global_transform * AABB(-b.size / 2.0, b.size)
			if box.end.y <= 0.15:
				floors.append(box)
			elif box.position.y < 1.0:
				solids.append([b.name, box])
		var enemies := room.get_node_or_null("Enemies")
		if enemies:
			for e in enemies.get_children():
				var patrol := e.get_node_or_null("Patrol")
				if patrol == null:
					continue
				walkers += 1
				# The points as the sentry read them (before it turned its body
				# straight: they're laid out relative to it as placed).
				var pts: Array = [(e as Node3D).global_position]
				pts.append_array(e.get("_points"))
				var bad := ""
				for k in pts.size():
					var a: Vector3 = pts[k]
					var b2: Vector3 = pts[(k + 1) % pts.size()]
					for s in 21:
						var at := a.lerp(b2, s / 20.0)
						if not floors.any(func(fl): return fl.grow(0.01).has_point(Vector3(at.x, fl.position.y + fl.size.y / 2.0, at.z))):
							bad = "off the floor at %s" % at
							break
						for sd in solids:
							var box: AABB = sd[1]
							var near := Vector2(clampf(at.x, box.position.x, box.end.x), clampf(at.z, box.position.z, box.end.z))
							if near.distance_to(Vector2(at.x, at.z)) < RADIUS:
								bad = "into %s at %s" % [sd[0], at]
								break
						if bad != "":
							break
					if bad != "":
						break
				check(bad == "", "%s: %s's patrol stays clear%s" % [f.get_basename(), e.name, ("  (" + bad + ")") if bad != "" else ""])
		room.queue_free()
	check(walkers >= 4, "(patrols checked: %d)" % walkers)
	print("FAILS: %d" % fails)
	quit()
