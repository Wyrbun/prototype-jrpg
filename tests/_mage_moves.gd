extends SceneTree
# The Mage's reworked spells (Thiago, 30 Nov). Each element has its
# gesture, the Arts build on them: Fire a left-palm thrust, Ice the staff
# swept low along the ground, Lightning raised to the sky then snapped down
# at the target, Energy a push with the staff level in both hands. Every
# Mage sequence is well formed; the gestures do what they say; the
# two-handed holds have her left hand on the shaft; the staff never goes
# into the floor (the sweep skims it).
var fails := 0
var c: Combatant
var queue: Array = []
var cur: Dictionary = {}
var t := 0.0
var wait := 0.6
var lo := 99.0
var snaps: Array = []
var ends: Array = []
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1

func _initialize():
	var all := []
	for n in MoveAnims.DATA["mage"]:
		var e: Dictionary = MoveAnims.DATA["mage"][n]
		if e.has("hits"): all.append_array(e["hits"])
		else: all.append(e)
	for n in MoveAnims.ABILITIES["mage"]:
		all.append(MoveAnims.ABILITIES["mage"][n])
	var bad := 0
	for s in all:
		var last := -1.0
		if float(s["impact"]) >= float(s["len"]): bad += 1
		for k in s["keys"]:
			if float(k[0]) <= last or float(k[0]) >= float(s["len"]): bad += 1
			last = float(k[0])
			for j in k[1]:
				if not (j in FigureAnim.JOINTS or j in ["lean", "step", "dash", "GripR", "GripL"]): bad += 1
	check(bad == 0 and all.size() == 28, "every Mage sequence: keys in order, impact inside, known joints (%d bad, %d sequences)" % [bad, all.size()])
	check(MoveAnims.DATA["mage"]["Thunder"]["hits"].size() == 3, "Thunder: three strikes")
	var world := Node3D.new()
	root.add_child(world)
	c = Actor.make(world, "res://scenes/characters/mage.tscn", Vector3.ZERO, 0.0)
	c.set_meta("busy", true)  # (no idle fidgets: they start on a random timer between moves and blend into the next; 7 Dec)
	var d: Dictionary = MoveAnims.DATA["mage"]
	var a: Dictionary = MoveAnims.ABILITIES["mage"]
	queue = [["Fire", d["Fire"], "palm"], ["Ice", d["Ice"], "sweep"], ["Lightning", d["Lightning"], "sky"],
		["Energy Blast", d["Energy Blast"], "level:1"], ["Fireball", d["Fireball"], "cup"],
		["Stasis", d["Stasis"], "over:2"], ["Meteor", d["Meteor"], "high2:1"], ["Arcane Barrier", a["Arcane Barrier"], "plant:0"]]
	for n in d:
		if not ["Fire", "Ice", "Lightning", "Energy Blast", "Fireball", "Stasis", "Meteor"].has(n):
			var e: Dictionary = d[n]
			for h in (e["hits"] if e.has("hits") else [e]):
				queue.append([n, h, ""])
	for n in ["Enchant", "Teleport"]:
		queue.append([n, a[n], ""])


func _ends() -> void:
	var w: Node3D = c.anim.joints["WeapR"]
	var box := AABB()
	var first := true
	for m in w.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = (m as MeshInstance3D).get_aabb()
		for k in 8:
			var p: Vector3 = w.global_transform.affine_inverse() * ((m as Node3D).global_transform * bb.get_endpoint(k))
			if first: box = AABB(p, Vector3.ZERO); first = false
			else: box = box.expand(p)
	var ax := box.get_longest_axis_index()
	var e1 := box.get_center()
	var e2 := box.get_center()
	e1[ax] = box.position[ax]
	e2[ax] = box.end[ax]
	ends = [e1, e2] if (w.global_transform * e1).y > (w.global_transform * e2).y else [e2, e1]

func _hand(j: Node3D) -> Vector3:
	var best := j.global_position
	var bd := 0.0
	for m in j.find_children("*", "MeshInstance3D", false, false):
		var bb: AABB = (m as MeshInstance3D).get_aabb()
		for k in 8:
			var p: Vector3 = (m as Node3D).global_transform * bb.get_endpoint(k)
			if p.distance_to(j.global_position) > bd:
				bd = p.distance_to(j.global_position)
				best = p
	return best

## [tip, butt, the left hand's gap to the shaft, left hand, right hand]
## (figure-local).
func _measure() -> Array:
	var w: Node3D = c.anim.joints["WeapR"]
	var inv := c.global_transform.affine_inverse()
	var tip: Vector3 = inv * (w.global_transform * ends[0])
	var butt: Vector3 = inv * (w.global_transform * ends[1])
	var lh: Vector3 = inv * _hand(c.anim.joints["ForearmL"])
	var rh: Vector3 = inv * _hand(c.anim.joints["ForearmR"])
	var seg: Vector3 = butt - tip
	var k := clampf((lh - tip).dot(seg) / seg.length_squared(), 0.0, 1.0)
	return [tip, butt, lh.distance_to(tip + seg * k), lh, rh]

func _process(dt):
	if c == null or c.anim == null:
		return false
	if wait > 0.0:
		wait -= dt
		return false
	if ends.is_empty():
		_ends()
	if cur.is_empty():
		if queue.is_empty():
			var w: Node3D = c.anim.joints["WeapR"]
			check(not c.anim._gripping.get("WeapR", false) and w.position.distance_to(c.anim._grip_rest["WeapR"][0]) < 0.001, "after: the grip back where it was, hands off")
			print("FAILS: ", fails)
			quit()
			return false
		var q: Array = queue.pop_front()
		cur = {"name": q[0], "seq": q[1], "what": q[2]}
		c.anim._start_seq(q[1], "test", 1.7, 0.0)
		t = 0.0
		lo = 99.0
		snaps = []
		return false
	t += dt
	var m := _measure()
	lo = minf(lo, minf(m[0].y, m[1].y))
	var keys: Array = cur["seq"]["keys"]
	if snaps.size() < keys.size() and t >= float(keys[snaps.size()][0]):
		snaps.append(m)
	if t >= float(cur["seq"]["len"]):
		var n: String = cur["name"]
		check(lo > -0.06, "%s: the staff never goes into the floor (lowest %.2f)" % [n, lo])
		var what: String = cur["what"]
		var at := func(k: int) -> Array: return snaps[k]
		match what.split(":")[0]:
			"palm":
				check(at.call(1)[3].z < -0.35 and at.call(0)[3].z > -0.1, "Fire: the left palm drawn back, then thrust out (%.2f -> %.2f)" % [at.call(0)[3].z, at.call(1)[3].z])
			"sweep":
				var ok := true
				for k in 3: ok = ok and at.call(k)[0].y < 0.25
				check(ok and at.call(0)[0].x > 0.6 and at.call(2)[0].x < -0.6, "Ice: the staff swept low along the ground, right to left (%.2f -> %.2f)" % [at.call(0)[0].x, at.call(2)[0].x])
			"sky":
				check(at.call(0)[0].y > 2.3 and at.call(1)[0].z < -1.2, "Lightning: raised to the sky (%.2f), then snapped down at the target (%.2f ahead)" % [at.call(0)[0].y, -at.call(1)[0].z])
			"level", "over":
				var sn: Array = at.call(int(what.split(":")[1]))
				var high := what.begins_with("over")
				check(absf(sn[0].y - sn[1].y) < 0.2 and sn[2] < 0.12 and (sn[0].y > 1.6 if high else sn[0].y < 1.4), "%s: the staff held level in both hands%s (left hand %.2f off)" % [n, " over her head" if high else "", sn[2]])
			"high2":
				var sn2: Array = at.call(int(what.split(":")[1]))
				check(sn2[0].y > 2.3 and sn2[2] < 0.12, "%s: raised high in both hands (left hand %.2f off)" % [n, sn2[2]])
			"cup":
				check(at.call(0)[3].y > 1.5 and at.call(0)[4].y > 1.5 and at.call(1)[0].z < -1.0, "Fireball: both hands up over her head, then hurled")
			"plant":
				var sn3: Array = at.call(int(what.split(":")[1]))
				check(absf(sn3[1].y) < 0.06 and sn3[2] < 0.15, "%s: the staff planted, both hands on it (butt %.2f, left hand %.2f off)" % [n, sn3[1].y, sn3[2]])
		cur = {}
		wait = 0.2
	return false
