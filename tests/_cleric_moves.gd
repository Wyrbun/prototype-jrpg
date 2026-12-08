extends SceneTree
# The Cleric's reworked moves (Thiago, 30 Nov). Bash takes turns between a
# forehand, a backhand and an overhead knock; every Cleric sequence is well
# formed; the swings go the right way; planting the staff (Divine Barrier,
# Blessed Strike, Sanctuary) slides her grip up it so the butt meets the
# floor; the two-handed poses have her left hand on the shaft; the staff
# never goes into the floor; the grip slides back after.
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
	var seen := []
	for i in 4:
		seen.append(MoveAnims.sequence("cleric", "Bash", 0))
	check(seen[0] != seen[1] and seen[1] != seen[2] and seen[0] != seen[2] and seen[3] == seen[0], "Bash: three swings in turn, then round again")
	var all := []
	for n in MoveAnims.DATA["cleric"]:
		var e: Dictionary = MoveAnims.DATA["cleric"][n]
		if e.has("variants"): all.append_array(e["variants"])
		elif e.has("hits"): all.append_array(e["hits"])
		else: all.append(e)
	for n in MoveAnims.ABILITIES["cleric"]:
		all.append(MoveAnims.ABILITIES["cleric"][n])
	var bad := 0
	for s in all:
		var last := -1.0
		if float(s["impact"]) >= float(s["len"]): bad += 1
		for k in s["keys"]:
			if float(k[0]) <= last or float(k[0]) >= float(s["len"]): bad += 1
			last = float(k[0])
			for j in k[1]:
				if not (j in FigureAnim.JOINTS or j in ["lean", "step", "dash", "GripR", "GripL"]): bad += 1
	check(bad == 0, "every Cleric sequence: keys in order, impact inside, known joints (%d bad)" % bad)
	var world := Node3D.new()
	root.add_child(world)
	c = Actor.make(world, "res://scenes/characters/cleric.tscn", Vector3.ZERO, 0.0)
	c.set_meta("busy", true)  # (no idle fidgets: they start on a random timer between moves and blend into the next; 7 Dec)
	var d: Dictionary = MoveAnims.DATA["cleric"]
	var a: Dictionary = MoveAnims.ABILITIES["cleric"]
	# [name, sequence, what to check]
	queue = [
		["Bash forehand", MoveAnims.CL_CUT_FORE, "sweep:-1"],
		["Bash backhand", MoveAnims.CL_CUT_BACK, "sweep:1"],
		["Bash overhead", MoveAnims.CL_CUT_OVER, "down"],
		["Holy Light", d["Holy Light"], "two:1"],
		["Divine Barrier", d["Divine Barrier"], "plant:2"],
		["Smite", d["Smite"], "two:1"],
		["Judgment", d["Judgment"], ""],
		["Blessed Strike", d["Blessed Strike"], "plant:3"],
		["Sanctuary", d["Sanctuary"], "plant:2"],
		["Divine Judgment's slam", d["Divine Judgment"]["hits"][2], "slam:2"],
		["Healing", a["Healing"], ""],
		["Shielding", a["Shielding"], "two:2"],
		["Haste", a["Haste"], ""],
		["Full Cure", a["Full Cure"], ""],
		["Lifeline", a["Lifeline"], ""],
	]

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

## [tip, butt, the left hand's gap to the shaft] (figure-local).
func _measure() -> Array:
	var w: Node3D = c.anim.joints["WeapR"]
	var inv := c.global_transform.affine_inverse()
	var tip: Vector3 = inv * (w.global_transform * ends[0])
	var butt: Vector3 = inv * (w.global_transform * ends[1])
	var lh: Vector3 = inv * _hand(c.anim.joints["ForearmL"])
	var seg: Vector3 = butt - tip
	var k := clampf((lh - tip).dot(seg) / seg.length_squared(), 0.0, 1.0)
	return [tip, butt, lh.distance_to(tip + seg * k)]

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
		check(lo > -0.03, "%s: the staff never goes into the floor (lowest %.2f)" % [n, lo])
		var what: String = cur["what"]
		if what.begins_with("sweep:"):
			var dir := int(what.split(":")[1])
			var a: Vector3 = snaps[0][0]
			var b: Vector3 = snaps[snaps.size() - 1][0]
			check((b.x - a.x) * dir > 0.6 and a.y > b.y + 0.6, "%s: sweeps across and down (tip x %.2f -> %.2f, y %.2f -> %.2f)" % [n, a.x, b.x, a.y, b.y])
		elif what == "down":
			check(snaps[0][0].y > 1.5 and snaps[snaps.size() - 1][0].y < 0.6, "%s: raised high, brought down (%.2f -> %.2f)" % [n, snaps[0][0].y, snaps[snaps.size() - 1][0].y])
		elif what.begins_with("plant:"):
			var s: Array = snaps[int(what.split(":")[1])]
			check(absf(s[1].y) < 0.06 and s[0].y - s[1].y > 1.2 and s[2] < 0.15, "%s: the staff planted, the butt on the floor, both hands on it (butt %.2f, left hand %.2f off)" % [n, s[1].y, s[2]])
		elif what.begins_with("two:"):
			var s2: Array = snaps[int(what.split(":")[1])]
			check(s2[2] < 0.15, "%s: both hands on the staff (left hand %.2f off)" % [n, s2[2]])
		elif what.begins_with("slam:"):
			var s3: Array = snaps[int(what.split(":")[1])]
			check(absf(s3[0].y) < 0.06 and s3[0].z < -0.8, "%s: the staff's head slammed into the ground in front (%.2f, %.2f)" % [n, s3[0].y, s3[0].z])
		cur = {}
		wait = 0.2
	return false
