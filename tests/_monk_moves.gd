extends SceneTree
# The Monk's reworked moves (Thiago, 30 Nov): kung fu stances and kicks, a
# boxer's punches, elbows and knees that bend, no shell moves. Punch is a
# jab, a cross and a left hook; kicks lift the knee first; Heavy Punch is
# chambered at his side; Heavy Kick is an axe kick from high; Knee Smash
# pulls it down onto a raised knee; Mountain Crusher ends with both fists
# in the ground; Tortoise Special ends with a bow of the head, not a
# roll in his shell. Every sequence is well formed and his arms stay out of
# his body and head.
var fails := 0
var c: Combatant
var queue: Array = []
var cur: Array = []
var phase := ""
var t := 0.0
var wait := 0.6
var worst_pen := 0.0
var worst_at := ""
var seen := {}
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1

func _initialize():
	var all := []
	for n in MoveAnims.DATA["monk"]:
		var e: Dictionary = MoveAnims.DATA["monk"][n]
		if e.has("hits"): all.append_array(e["hits"])
		else: all.append(e)
	for n in MoveAnims.ABILITIES["monk"]:
		all.append(MoveAnims.ABILITIES["monk"][n])
	var bad := 0
	var spins := 0
	for s in all:
		var last := -1.0
		if float(s["impact"]) >= float(s["len"]): bad += 1
		for k in s["keys"]:
			if float(k[0]) <= last or float(k[0]) >= float(s["len"]): bad += 1
			last = float(k[0])
			for j in k[1]:
				if not (j in FigureAnim.JOINTS or j in ["lean", "step", "dash"]): bad += 1
			# no shell spins (Thiago: no shell moves): no turn of 360° or more about
			# his up axis
			if absf(Vector3(k[1].get("lean", Vector3.ZERO)).y) >= 300.0: spins += 1
	check(bad == 0 and all.size() == 24, "every Monk sequence: keys in order, impact inside, known joints (%d bad, %d sequences)" % [bad, all.size()])
	check(spins == 0, "no spinning in his shell (%d keys)" % spins)
	var world := Node3D.new()
	root.add_child(world)
	# (The fighter alone: no cutscene face, whose random glances turned his
	# head into the Provoke thump now and then.)
	c = (load("res://scenes/characters/monk.tscn") as PackedScene).instantiate() as Combatant
	world.add_child(c)
	c.hide_reach = true
	c.remove_from_group("combatants")
	var d: Dictionary = MoveAnims.DATA["monk"]
	queue = [["Punch (jab)", d["Punch"]["hits"][0], "jab"], ["Punch (cross)", d["Punch"]["hits"][1], "cross"], ["Punch (hook)", d["Punch"]["hits"][2], "hook"],
		["Kick (front)", d["Kick"]["hits"][0], "front"], ["Kick (roundhouse)", d["Kick"]["hits"][1], "round"],
		["Heavy Punch", d["Heavy Punch"], "heavy"], ["Heavy Kick", d["Heavy Kick"], "axe"], ["Knee Smash", d["Knee Smash"], "knee"],
		["Mountain Crusher (last)", d["Mountain Crusher"]["hits"][3], "slam"]]
	for n in ["Headbutt", "Palm Strike", "Flash Kick", "Triple Rush", "Mountain Crusher", "Tortoise Special"]:
		var e: Dictionary = d[n]
		for h in (e["hits"] if e.has("hits") else [e]):
			queue.append([n, h, ""])

func _local(p: Vector3) -> Vector3:
	return c.global_transform.affine_inverse() * p

func _hand(side: String) -> Vector3:
	return _local(c.anim.hand_point(side))

## the foot: the middle of the foot (the shin's farthest part from the knee)
func _foot(side: String) -> Vector3:
	var shin: Node3D = c.anim.joints["Shin" + side]
	var best := shin.global_position
	for m in shin.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var p: Vector3 = mi.global_transform * mi.get_aabb().get_center()
		if p.distance_to(shin.global_position) > best.distance_to(shin.global_position):
			best = p
	return _local(best)

func _knee(side: String) -> Vector3:
	return _local((c.anim.joints["Shin" + side] as Node3D).global_position)

func _hip(side: String) -> Vector3:
	return _local((c.anim.joints["Leg" + side] as Node3D).global_position)

## How deep the arms go into his torso or head (as in _archer_moves).
func _pen(side: String) -> float:
	var chest: Node3D = c.anim.joints["Chest"]
	var head: Node3D = c.anim.joints["Head"]
	var arm: Node3D = c.anim.joints["Arm" + side]
	var fore: Node3D = c.anim.joints["Forearm" + side]
	var pts := []
	for k in [0.14, 0.2, 0.26]:
		pts.append(arm.to_global(Vector3(0, -k, 0)))
	for k in [0.0, 0.07, 0.14]:
		pts.append(fore.to_global(Vector3(0, -k, 0)))
	pts.append(c.anim.hand_point(side))
	var total := 0.0
	for p in pts:
		var lc := chest.to_local(p)
		if lc.y > -0.1 and lc.y < 0.45:
			total += maxf(0.0, 0.33 - Vector2(lc.x, lc.z).length())
		var lh := head.to_local(p)
		total += maxf(0.0, 0.21 - lh.distance_to(Vector3(0, 0.3, 0)))
		if lh.y > 0.02 and lh.y < 0.32:
			total += maxf(0.0, 0.21 - Vector2(lh.x, lh.z).length())
	return total


func _process(d):
	if wait > 0.0:
		wait -= d
		c.anim.extra = {}
		return false
	if phase != "":
		t += d
		var pen := _pen("R") + _pen("L") if (phase != "build" or t > 0.3) and not c.anim._seq.is_empty() else 0.0
		if pen > worst_pen:
			worst_pen = pen
			worst_at = "%s (%s)" % [cur[0], phase]
		# kicks lift the knee before the foot goes out
		if cur[2] in ["front", "round"] and phase == "build" and t > 0.45 and not seen.has(cur[2] + "_dbg"):
			seen[cur[2] + "_dbg"] = true
			pass
		if cur[2] in ["front", "round"] and phase == "build" and t > 0.45:
			seen[cur[2] + "_knee"] = _knee("R").y > _hip("R").y - 0.1 and _foot("R").y > 0.1
	match phase:
		"":
			if queue.is_empty():
				return _abilities()
			cur = queue.pop_front()
			c.anim._begin_build(cur[1], "test", 1.5, float(cur[1]["impact"]) + 0.5)
			phase = "build"
			t = 0.0
		"build":
			if t >= 0.5:
				if cur[2] == "heavy":
					check(_hand("R").z > -0.2 and _hand("R").y < 1.3, "Heavy Punch: the fist chambered at his side (%.2f m up, %.2f m back)" % [_hand("R").y, _hand("R").z])
				if cur[2] in ["front", "round"]:
					check(seen.get(cur[2] + "_knee", false), "%s: the knee lifted first, the foot off the ground" % cur[0])
				phase = "aim"
		"aim":
			if t >= 0.5 + float(cur[1]["impact"]) + 0.02:
				c.anim._seq_hold = false
				phase = "hit"
				t = 0.0
		"hit":
			if t >= 0.03:
				match cur[2]:
					"jab":
						check(_hand("L").z < -0.65 and _hand("L").y > 1.3, "Punch: the jab, the left fist out at head height (%.2f m)" % -_hand("L").z)
					"cross":
						check(_hand("R").z < -0.65 and _hand("R").y > 1.3, "Punch: the cross, the right fist out at head height (%.2f m)" % -_hand("R").z)
					"hook":
						var e := _local((c.anim.joints["ForearmL"] as Node3D).global_position)
						check(_hand("L").z < -0.4 and _hand("L").x > -0.15 and _hand("L").y > 1.3 and absf(_hand("L").y - e.y) < 0.15,
							"Punch: the left hook, the fist swung across in front at head height, the forearm level")
					"front":
						print("  dbg front foot %s knee %s" % [_foot("R"), _knee("R")])
						check(_foot("R").z < -0.55 and _foot("R").y > 0.5, "Kick: the front kick, the foot out at the target (%.2f m out, %.2f m up)" % [-_foot("R").z, _foot("R").y])
					"round":
						print("  dbg round foot %s" % _foot("R"))
						check(_foot("R").y > 0.6, "Kick: the roundhouse, the foot up high (%.2f m)" % _foot("R").y)
					"heavy":
						check(_hand("R").z < -0.7, "Heavy Punch: driven through (%.2f m)" % -_hand("R").z)
					"axe":
						seen["axe_down"] = _foot("R").y < 0.4 and _foot("R").z < -0.3
						check(seen.get("axe_up", false) and seen["axe_down"], "Heavy Kick: the heel up high, then brought down in front")
					"knee":
						check(_knee("R").y > _hip("R").y - 0.05 and _hand("L").y < 1.4 and _hand("R").y < 1.4, "Knee Smash: the knee driven up, the hands pulling down")
					"slam":
						check(_hand("L").y < 0.55 and _hand("R").y < 0.55, "Mountain Crusher: both fists down into the ground (%.2f, %.2f m)" % [_hand("L").y, _hand("R").y])
				phase = "follow"
		"follow":
			if t >= 0.8:
				phase = ""
				wait = 0.3
	if cur.size() > 2 and cur[2] == "axe" and phase == "aim" and _foot("R").y > 1.1:
		seen["axe_up"] = true
	return false

var ab := -1
var ab_t := 0.0
func _abilities():
	var a: Dictionary = MoveAnims.ABILITIES["monk"]
	var names := ["Provoke", "Suplex", "Deep Breath"]
	if ab < 0 or ab_t > float(a[names[ab]]["len"]) + 0.3:
		ab += 1
		if ab >= names.size():
			return _done()
		c.anim.play_sequence(a[names[ab]])
		ab_t = 0.0
		return false
	ab_t += 1.0 / 60.0
	var n: String = names[ab]
	var s: Dictionary = a[n]
	if ab_t <= float(s["len"]):
		var pen := _pen("R") + _pen("L")
		if pen > worst_pen:
			worst_pen = pen
			worst_at = n
	if n == "Provoke":
		var f := _local((c.anim.joints["ForearmR"] as Node3D).global_position)
		if _hand("R").y > f.y + 0.15:
			seen["beckon"] = true
		if _hand("R").z > -0.45 and _hand("R").x < 0.2 and ab_t > 0.7:
			seen["thump"] = true
	if n == "Suplex" and absf(ab_t - 0.6) < 0.01:
		check(_hand("R").x - _hand("L").x > 0.9, "Suplex: arms wide (%.2f m)" % (_hand("R").x - _hand("L").x))
	if n == "Deep Breath":
		if absf(ab_t - 0.75) < 0.01:
			seen["in"] = (_hand("R").y + _hand("L").y) * 0.5
		if absf(ab_t - 1.4) < 0.01:
			check((_hand("R").y + _hand("L").y) * 0.5 < float(seen.get("in", 0.0)) - 0.25, "Deep Breath: arms up breathing in, pressed down breathing out")
	return false

func _done():
	check(seen.has("beckon") and seen.has("thump"), "Provoke: a beckon (the hand raised on the forearm), then a thump on his chest")
	check(worst_pen < 0.08, "his arms stay out of his body and head (deepest %.3f m, %s)" % [worst_pen, worst_at])
	print("FAILS: %d" % fails)
	quit()
	return true
