extends SceneTree
# The Assassin's reworked moves (Thiago, 30 Nov). His daggers are held in a
# reverse grip: the blade comes out of the bottom of the fist, so held out
# in front it points down. Stab takes turns between a right punch, a left
# punch (the blade raking down through) and a backhand across; Backstab
# drives the raised fist down, the point into the target; Execute does it
# with both. Hook flings a dagger out on a cord and yanks it back; Shadow
# Cloak crosses the blades in front of his face. Every sequence is well
# formed, and his arms stay out of his body and head the whole way.
var fails := 0
var c: Combatant
var queue: Array = []
var cur: Array = []
var phase := ""
var t := 0.0
var wait := 0.6
var worst_pen := 0.0
var worst_at := ""
var rest_pen := 0.0
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1

func _initialize():
	var all := []
	for n in MoveAnims.DATA["assassin"]:
		var e: Dictionary = MoveAnims.DATA["assassin"][n]
		if e.has("variants"): all.append_array(e["variants"])
		elif e.has("hits"): all.append_array(e["hits"])
		else: all.append(e)
	for n in MoveAnims.ABILITIES["assassin"]:
		all.append(MoveAnims.ABILITIES["assassin"][n])
	var bad := 0
	for s in all:
		var last := -1.0
		if float(s["impact"]) >= float(s["len"]): bad += 1
		for k in s["keys"]:
			if float(k[0]) <= last or float(k[0]) >= float(s["len"]): bad += 1
			last = float(k[0])
			for j in k[1]:
				if not (j in FigureAnim.JOINTS or j in ["lean", "step", "dash", "GripR", "GripL"]): bad += 1
	check(bad == 0 and all.size() == 23, "every Assassin sequence: keys in order, impact inside, known joints (%d bad, %d sequences)" % [bad, all.size()])
	check(MoveAnims.DATA["assassin"]["Stab"]["variants"].size() == 3, "Stab takes turns between three")
	var world := Node3D.new()
	root.add_child(world)
	c = Actor.make(world, "res://scenes/characters/assassin.tscn", Vector3.ZERO, 0.0)
	c.set_meta("busy", true)  # (no idle fidgets: they start on a random timer between moves and blend into the next; 7 Dec)
	var d: Dictionary = MoveAnims.DATA["assassin"]
	var v: Array = d["Stab"]["variants"]
	queue = [["Stab (right)", v[0], "punchR"], ["Stab (left)", v[1], "punchL"], ["Stab (backhand)", v[2], "backhand"],
		["Backstab", d["Backstab"], "plungeR"], ["Execute", d["Execute"], "plunge2"]]
	for n in ["Shadowstep", "Ambush", "Twin Fangs", "Phantom Rush", "Cutthroat", "Thousand Cuts"]:
		var e: Dictionary = d[n]
		for h in (e["hits"] if e.has("hits") else [e]):
			queue.append([n, h, ""])

func _local(p: Vector3) -> Vector3:
	return c.global_transform.affine_inverse() * p

func _hand(side: String) -> Vector3:
	return _local(c.anim.hand_point(side))

## the blade's direction toward its point, figure space
func _blade(side: String) -> Vector3:
	var w: Node3D = c.anim.joints["Weap" + side]
	return (c.global_transform.basis.inverse() * (w.global_basis * FigureAnim._weapon_axis(w))).normalized()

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
			total += maxf(0.0, 0.3 - Vector2(lc.x, lc.z).length())
		var lh := head.to_local(p)
		total += maxf(0.0, 0.21 - lh.distance_to(Vector3(0, 0.3, 0)))
		if lh.y > 0.02 and lh.y < 0.32:
			total += maxf(0.0, 0.21 - Vector2(lh.x, lh.z).length())
	return total

func _process(d):
	if wait > 0.0:
		wait -= d
		return false
	if phase == "" and rest_pen == 0.0:
		rest_pen = _pen("R") + _pen("L") + 0.0001
		# the scar lies flat on his face, not standing out of it (Thiago,
		# 30 Nov: it looked like something stuck in his face)
		var head: Node3D = c.anim.joints["Head"]
		var worst := 1.0
		for m in head.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh is BoxMesh and ((mi.mesh as BoxMesh).size - Vector3(0.022, 0.17, 0.008)).length() < 0.001:
				worst = 0.0
				for y in [-0.085, 0.0, 0.085]:
					var p := head.to_local(mi.to_global(Vector3(0, y, 0)))
					worst = maxf(worst, Vector2(p.x, p.z).length())
		check(worst < 0.17, "his scar lies on his face (%.3f m out from the middle of his head, the face is about 0.16)" % worst)
		# reverse grip: in his ready stance, fists out, the blades point down
		check(_blade("R").y < -0.1 and _blade("L").y < -0.1 and _blade("R").z > -0.3,
			"reverse grip: standing ready, the blades point down out of his fists (%.2f, %.2f)" % [_blade("R").y, _blade("L").y])
	if phase != "":
		t += d
		var pen := _pen("R") + _pen("L") if (phase != "build" or t > 0.3) and not c.anim._seq.is_empty() else 0.0
		if pen > worst_pen:
			worst_pen = pen
			worst_at = "%s (%s)" % [cur[0], phase]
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
				phase = "aim"
		"aim":
			if t >= 0.5 + float(cur[1]["impact"]) + 0.03:
				c.anim._seq_hold = false
				phase = "hit"
				t = 0.0
		"hit":
			# just past the hit
			if t >= 0.05:
				match cur[2]:
					"punchR", "punchL":
						var s: String = "R" if cur[2] == "punchR" else "L"
						var h := _hand(s)
						check(h.z < -0.55 and _blade(s).y < -0.6, "%s: the fist out in front (%.2f m), the blade down under it (%.2f)" % [cur[0], -h.z, _blade(s).y])
					"backhand":
						check(_hand("R").x > 0.6, "%s: the right fist swept out to his right (%.2f m)" % [cur[0], _hand("R").x])
					"plungeR":
						check(_hand("R").y < 1.4 and _blade("R").y < -0.6 and _blade("R").z < 0.0,
							"%s: the fist driven down, the point down and into the target (%.2f, %.2f)" % [cur[0], _blade("R").y, _blade("R").z])
					"plunge2":
						check(_blade("R").y < -0.6 and _blade("L").y < -0.6, "%s: both blades driven down (%.2f, %.2f)" % [cur[0], _blade("R").y, _blade("L").y])
				phase = "follow"
		"follow":
			if t >= 0.7:
				phase = ""
				wait = 0.3
	return false

var ab := -1
var ab_t := 0.0
var seen := {}
func _abilities():
	var a: Dictionary = MoveAnims.ABILITIES["assassin"]
	var names := ["Hook", "Death Sentence", "Shadow Cloak", "Vanish"]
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
	var w: Node3D = c.anim.joints["WeapR"]
	var cord := c.get_node_or_null("CordR") as Node3D
	if n == "Hook":
		if absf(ab_t - float(s["impact"])) < 0.01:
			var out := c.anim.hand_point("R").distance_to(w.global_position)
			check(out > 1.8 and cord != null and cord.visible, "Hook: the dagger flung out on its cord (%.1f m)" % out)
		if absf(ab_t - (float(s["len"]) - 0.05)) < 0.01:
			check(c.anim.hand_point("R").distance_to(w.global_position) < 0.25 and (cord == null or not cord.visible), "Hook: yanked back into his hand, the cord gone")
	if n == "Shadow Cloak" and absf(ab_t - float(s["impact"])) < 0.01:
		check(_blade("R").x < -0.4 and _blade("L").x > 0.4 and _blade("R").y > 0.3 and _blade("L").y > 0.3,
			"Shadow Cloak: the blades crossed up in front of him (%.2f, %.2f)" % [_blade("R").x, _blade("L").x])
	if n == "Death Sentence":
		var h := _hand("R")
		if h.x < 0.0 and h.y > 1.25:
			seen["throat_l"] = true
		if seen.has("throat_l") and h.x > 0.2 and h.y > 1.25:
			seen["throat_r"] = true
	return false

func _done():
	check(seen.has("throat_r"), "Death Sentence: the fist drawn across his throat, left to right")
	check(worst_pen < 0.15, "his arms stay out of his body and head (deepest %.3f m, %s; standing %.3f)" % [worst_pen, worst_at, rest_pen])
	print("FAILS: %d" % fails)
	quit()
	return true
