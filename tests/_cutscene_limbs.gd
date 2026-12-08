extends SceneTree
# Cutscene sweep (Thiago, 29 Nov: use the limbs, make it fluid). Sitting and
# kneeling are worked out from each figure's own legs: the hips on the seat
# or a knee on the floor, the knees bent, the feet on the floor (Wyr used to
# stay standing: the seat was worked out for taller legs). Held poses ease
# in rather than snapping, but a figure set up seated is seated at once.
# Robed figures (no leg joints) can sit too. Fidgets suit the pose. A salute
# brings the hand to the brow. Kneeling and holding the broken arm go
# together.
var fails := 0
var t := 0.0
var step := 0
var wyr: Combatant
var soldier: Combatant
var mage: Combatant
var made_seated: Combatant
var mid_drop := 0.0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1

func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	wyr = Actor.make(world, "res://scenes/characters/knight.tscn", Vector3(0, 0, 0), 0.0)
	soldier = Npc.make(world, Npc.soldier_look(51), Vector3(3, 0, 0), 0.0)
	mage = Actor.make(world, "res://scenes/characters/mage.tscn", Vector3(-3, 0, 0), 0.0)
	made_seated = Npc.make(world, Npc.soldier_look(52), Vector3(6, 0, 0), 0.0)
	Actor.sheathe(wyr)
	Actor.sit(made_seated, true, 0.47)  # set up seated, before it's even built

## The lowest point of a figure's legs (world y), its hip height (the leg
## joint), and the knee bend.
func _feet(c: Combatant) -> float:
	var lo := 99.0
	for side in ["LegL", "LegR"]:
		var leg: Node3D = c.anim.joints[side]
		for m in leg.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (m as MeshInstance3D).get_aabb()
			for k in 8:
				lo = minf(lo, ((m as Node3D).global_transform * a.get_endpoint(k)).y)
	return lo

func _hip(c: Combatant) -> float:
	return (c.anim.joints["LegL"] as Node3D).global_position.y

func _knee_bend(c: Combatant, side: String) -> float:
	return absf((c.anim.joints["Shin" + side] as Node3D).rotation_degrees.x)

func _tip(j: Node3D) -> Vector3:
	var best := j.global_position
	var bd := 0.0
	for m in j.find_children("*", "MeshInstance3D", false, false):
		var a: AABB = (m as MeshInstance3D).get_aabb()
		for k in 8:
			var p: Vector3 = (m as Node3D).global_transform * a.get_endpoint(k)
			if p.distance_to(j.global_position) > bd:
				bd = p.distance_to(j.global_position)
				best = p
	return best

func _process(d):
	t += d
	match step:
		0:
			if t < 0.6: return false
			check(made_seated.has_meta("seated") and _hip(made_seated) < 0.52, "set up seated: seated as the scene opens, no sitting down (hips %.2f)" % _hip(made_seated))
			Actor.sit(wyr, true, 0.32)
			Actor.sit(soldier, true, 0.47)
			Actor.sit(mage, true, 0.32)
			step = 1
			t = 0.0
		1:
			if mid_drop == 0.0 and t > 0.05:
				mid_drop = _hip(wyr)
			if t < 1.4: return false
			var full := _hip(wyr)
			check(mid_drop > full + 0.05, "sitting eases down (hips %.2f a moment in, %.2f settled)" % [mid_drop, full])
			for c in [wyr, soldier]:
				var seat := 0.32 if c == wyr else 0.47
				var name := "Wyr" if c == wyr else "a soldier"
				check(absf(_hip(c) - seat) < 0.06, "%s sits: hips on the seat (%.2f for %.2f)" % [name, _hip(c), seat])
				check(_knee_bend(c, "L") > 40.0 and _knee_bend(c, "R") > 40.0, "%s sits: knees bent (%.0f°, %.0f°)" % [name, _knee_bend(c, "L"), _knee_bend(c, "R")])
				check(absf(_feet(c)) < 0.07, "%s sits: feet on the floor (%.2f)" % [name, _feet(c)])
			var body: Node3D = mage.get_node("Body")
			check(mage.has_meta("seated") and body.position.y < mage.anim.body_rest.y - 0.1, "the Mage (a long robe, no knees) sits down too")
			# Fidgets: sitting, never the standing weight shift.
			var face := Face.of(soldier)
			var shift := false
			for i in 30:
				soldier.anim._seq = {}
				face._fidget_in = 0.0
				face._idle_life(0.01)
				if soldier.anim._seq == Actor.SHIFT: shift = true
			check(not shift, "sitting: fidgets with the hands, never shifts weight from foot to foot")
			soldier.anim._seq = {}
			for c in [wyr, soldier, mage]:
				Actor.sit(c, false)
			step = 2
			t = 0.0
		2:
			if t < 1.4: return false
			Actor.kneel(wyr)
			Actor.kneel(soldier)
			Actor.hold_arm(wyr)
			step = 3
			t = 0.0
		3:
			if t < 1.4: return false
			for c in [wyr, soldier]:
				var name := "Wyr" if c == wyr else "a soldier"
				var knee: Node3D = c.anim.joints["ShinR"]
				check(knee.global_position.y < 0.12, "%s kneels: the right knee on the floor (%.2f)" % [name, knee.global_position.y])
				check(absf(_feet(c)) < 0.07, "%s kneels: nothing through the floor, a foot on it (%.2f)" % [name, _feet(c)])
			check(wyr.has_meta("holding_arm") and wyr.anim.extra.has("step") and Vector3(wyr.anim.extra["ForearmL"]).x < -60.0,
					"kneeling and holding the broken arm together")
			# Holding the arm: no fidgets (they'd let go of it).
			var face := Face.of(wyr)
			var any := false
			for i in 20:
				wyr.anim._seq = {}
				face._fidget_in = 0.0
				face._idle_life(0.01)
				if not wyr.anim._seq.is_empty(): any = true
			check(not any, "holding the broken arm: no fidgets")
			wyr.anim._seq = {}
			Actor.kneel(wyr, false)
			Actor.hold_arm(wyr, false)
			Actor.kneel(soldier, false)
			step = 4
			t = 0.0
		4:
			if t < 1.2: return false
			check(absf(_hip(wyr) - Actor.legs(wyr)["hip"]) < 0.04, "back up on their feet (hips %.2f)" % _hip(wyr))
			Actor.gesture(wyr, Actor.SALUTE)
			Actor.gesture(soldier, Actor.SALUTE)
			step = 5
			t = 0.0
		5:
			if t < 0.7: return false
			for c in [wyr, soldier]:
				var name := "Wyr" if c == wyr else "a soldier"
				var hand := _tip(c.anim.joints["ForearmR"])
				var head: Node3D = c.anim.joints["Head"]
				var lo := 99.0
				var hi := -99.0
				for m in head.find_children("*", "MeshInstance3D", true, false):
					var a: AABB = (m as MeshInstance3D).get_aabb()
					for k in 8:
						var y: float = ((m as Node3D).global_transform * a.get_endpoint(k)).y
						lo = minf(lo, y)
						hi = maxf(hi, y)
				check(hand.y > lo and hand.y < hi + 0.08, "%s salutes: the hand up at the head (%.2f, head %.2f-%.2f)" % [name, hand.y, lo, hi])
			print("FAILS: ", fails)
			quit()
	return false
