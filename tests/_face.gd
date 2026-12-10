extends SceneTree
# Faces in cutscenes (Face): every species' eyes are found; expressions
# change the eyes and show brows / a mouth only when needed (neutral looks
# as before); figures blink; heads turn to look at a point; idle figures
# glance and fidget, busy ones don't fidget; Wyr's face is subtle except
# when surprised or stressed.
var fails := 0
var t := 0.0
var step := 0
var world: Node3D
var all: Array = []
var fox: Combatant
var wyr: Combatant
var worker: Combatant
var min_h := 9.0
var fidgeted := false
var worker_fidgeted := false
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1
func _initialize():
	world = Node3D.new()
	root.add_child(world)
	for i in Npc.SPECIES.size():
		all.append(Npc.make(world, {"species": Npc.SPECIES[i]}, Vector3(i * 1.2, 0, -6), 0.0))
	# The named-only species too (Geldast, 9 Dec).
	for i in Npc.NAMED_SPECIES.size():
		all.append(Npc.make(world, {"species": Npc.NAMED_SPECIES[i]}, Vector3(i * 1.2, 0, -9), 0.0))
	fox = Npc.make(world, Cast.ALBERT, Vector3.ZERO, 0.0)
	wyr = Actor.make(world, "res://scenes/characters/knight.tscn", Vector3(3, 0, 0), 0.0)
	worker = Npc.make(world, {"species": "badger", "tool": "pickaxe"}, Vector3(-3, 0, 0), 0.0)
	Actor.loop_sequence(worker, Actor.DIG_PICK, 30.0, {}, 20.0)
func eye_h(c: Combatant) -> float:
	var f := Face.of(c)
	var e: MeshInstance3D = f.eyes[0]
	var rest: Array = f._eye_rest[0]
	return e.scale.z / Vector3(rest[1]).z if int(rest[2]) == 2 else e.scale.y / Vector3(rest[1]).y
func _process(d):
	t += d
	match step:
		0:
			if t < 0.4: return false
			var missing := []
			for c in all:
				var f := Face.of(c)
				if f == null or f.eyes.size() != 2:
					missing.append(String(c.get_meta("look")["species"]))
			check(missing.is_empty(), "every species' two eyes are found (missing: %s)" % [missing])
			var blend := []
			for c in all:
				var f := Face.of(c)
				if f and not f.eyes.is_empty():
					var bl := Face._albedo(f.brows[0]).get_luminance()
					if absf(bl - Face._albedo(f.eyes[0]).get_luminance()) < 0.2:
						blend.append(String(c.get_meta("look")["species"]))
			check(blend.is_empty(), "every species' brows stand out from its eyes (blending: %s)" % [blend])
			var badger: Combatant = all[Npc.SPECIES.find("badger")]
			check(Face._albedo(Face.of(badger).brows[0]).get_luminance() > 0.4, "a badger's brows are light (its eyes and stripes are black)")
			# Every species: what's right behind an eye differs from the eye.
			var lost := []
			for c in all:
				var f := Face.of(c)
				if f == null or f.eyes.is_empty():
					continue
				var e: MeshInstance3D = f.eyes[0]
				var spot := f.head.position + e.position
				for mi in f.head.get_children():
					if not mi is MeshInstance3D or f.eyes.has(mi) or f.brows.has(mi) or mi == f.mouth or not (mi as MeshInstance3D).mesh is BoxMesh:
						continue
					var box: AABB = (mi as MeshInstance3D).mesh.get_aabb()
					box.position += f.head.position + mi.position
					if not (box.size.x <= 0.06 and box.size.y <= 0.06) and box.grow(0.03).has_point(Vector3(spot.x, spot.y, box.get_center().z)) and box.position.z <= -0.12:
						if absf(Face._albedo(mi).get_luminance() - Face._albedo(e).get_luminance()) < 0.2:
							lost.append(String(c.get_meta("look")["species"]))
			check(lost.is_empty(), "no species' eyes sit on a marking of their own colour (%s)" % [lost])
			var f := Face.of(fox)
			check(f.brows.size() == 2 and not f.brows[0].visible and not f.mouth.visible, "a neutral face shows no brows or mouth (as before)")
			f.show_expression("surprised")
			Face.of(wyr).show_expression("happy")
			f.look_at_point(fox.global_position + Vector3(-3, 1.5, 0))
			step = 1
			t = 0.0
		1:
			if t < 0.8: return false
			var f := Face.of(fox)
			check(f.brows[0].visible and f.mouth.visible and float(f._now["h"]) > 1.2, "surprised: wide eyes, brows up, an open mouth (brows %s, mouth %s, eyes %.2f)" % [f.brows[0].visible, f.mouth.visible, float(f._now["h"])])
			var yaw := Vector3(fox.anim.extra.get("Head", Vector3.ZERO)).y
			check(yaw > 30.0, "the head turns to look to the side (%.0f deg)" % yaw)
			var w := Face.of(wyr)
			check(not w.brows[0].visible and not w.mouth.visible and eye_h(wyr) > 0.7, "Wyr's happy is faint (no brows or mouth)")
			w.show_expression("surprised")
			f.show_expression("stern")
			step = 2
			t = 0.0
		2:
			if t < 0.8: return false
			check(Face.of(wyr).brows[0].visible and float(Face.of(wyr)._now["h"]) > 1.2, "but Wyr's surprise shows clearly")
			var f := Face.of(fox)
			check(f.brows[0].visible and not f.mouth.visible and f.brows[0].rotation_degrees.z * signf(f.brows[0].position.x) > 10.0, "stern: brows angled down at the middle, no mouth")
			f.show_expression("neutral")
			f.look_ahead()
			step = 3
			t = 0.0
		3:
			# Watch for blinks and fidgets for a while.
			min_h = minf(min_h, eye_h(fox))
			if not fox.anim._seq.is_empty():
				fidgeted = true
			if not worker.anim._seq.is_empty():
				worker_fidgeted = true
			if t < 14.0: return false
			check(min_h < 0.4, "the eyes blink (down to %.2f)" % min_h)
			check(not Face.of(fox).brows[0].visible, "back to neutral, brows gone")
			check(fidgeted, "an idle figure fidgets now and then")
			check(not worker_fidgeted, "a working figure doesn't fidget between strokes")
			# Restyling someone who already has a face (Npc.restyle rebuilds it).
			Npc.restyle(wyr, Cast.ALBERT)
			step = 4
			t = 0.0
		4:
			if t < 0.3: return false
			var f := Face.of(wyr)
			check(not f.eyes.is_empty() and is_instance_valid(f.eyes[0]) and is_instance_valid(f.head) and f.eyes[0].is_inside_tree(), "after a restyle the face finds its new eyes")
			print("FAILS: ", fails)
			quit()
			return true
	return false
