extends SceneTree
# The Archer's reworked shots (Thiago, 30 Nov). Each shot's build-up is the
# hand at the quiver pulling an arrow out; then the arrow is set on the
# string, drawn side-on to her cheek and let go. The bowstring bends back to
# the drawing hand (a V from the tips) and snaps straight on release; the
# nocked arrow lies on the bow pointing at the target, and is gone once
# loosed. Every Archer sequence is well formed; the string never bends to
# the far side of the bow; her arms stay out of her body and head the whole
# way (Thiago, 30 Nov: the drawing arm went through her chest), and the draw
# is an archer's: elbow back behind the hand, not tucked behind her neck.
var fails := 0
var c: Combatant
var queue: Array = []
var cur: Array = []
var phase := ""
var t := 0.0
var wait := 0.6
var worst_front := 0.0
var notes := {}
var worst_pen := 0.0
var rest_pen := 0.0
var worst_pen_at := ""
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1

func _initialize():
	var all := []
	for n in MoveAnims.DATA["archer"]:
		var e: Dictionary = MoveAnims.DATA["archer"][n]
		if e.has("hits"): all.append_array(e["hits"])
		else: all.append(e)
	for n in MoveAnims.ABILITIES["archer"]:
		all.append(MoveAnims.ABILITIES["archer"][n])
	var bad := 0
	for s in all:
		var last := -1.0
		if float(s["impact"]) >= float(s["len"]): bad += 1
		for k in s["keys"]:
			if float(k[0]) <= last or float(k[0]) >= float(s["len"]): bad += 1
			last = float(k[0])
			for j in k[1]:
				if not (j in FigureAnim.JOINTS or j in ["lean", "step", "dash", "Draw", "Nock"]): bad += 1
	check(bad == 0 and all.size() == 18, "every Archer sequence: keys in order, impact inside, known joints (%d bad, %d sequences)" % [bad, all.size()])
	check(MoveAnims.DATA["archer"]["Triple Shot"]["hits"].size() == 3 and MoveAnims.DATA["archer"]["Arrow Rain"]["hits"].size() == 3
		and MoveAnims.DATA["archer"]["Double Shot"]["hits"].size() == 2, "Double Shot two arrows, Triple Shot and Arrow Rain three")
	var world := Node3D.new()
	root.add_child(world)
	c = Actor.make(world, "res://scenes/characters/archer.tscn", Vector3.ZERO, 0.0)
	c.set_meta("busy", true)  # (no idle fidgets: they start on a random timer between moves and blend into the next; 7 Dec)
	for n in MoveAnims.DATA["archer"]:
		var e: Dictionary = MoveAnims.DATA["archer"][n]
		var hits: Array = e["hits"] if e.has("hits") else [e]
		for h in hits.size():
			queue.append(["%s #%d" % [n, h + 1], hits[h], n])

func _nock_local() -> Vector3:
	var b: Dictionary = c.anim._bow
	var up: MeshInstance3D = b["upper"]
	return up.position * 2.0 - Vector3(b["top"])

func _mid() -> Vector3:
	var b: Dictionary = c.anim._bow
	return (Vector3(b["top"]) + Vector3(b["bottom"])) * 0.5

func _quiver_top() -> Vector3:
	for m in c.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh is BoxMesh and ((mi.mesh as BoxMesh).size - Vector3(0.035, 0.16, 0.035)).length() < 0.001:
			return mi.global_transform * Vector3(0, 0.08, 0)
	return Vector3.ZERO

## How deep an arm goes into her torso or head (metres, summed over points
## along it, the shoulder and hand ends left out: the hand may touch her
## cheek). Standing, arms hanging, is about 0.03.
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
	var total := 0.0
	for p in pts:
		var lc := chest.to_local(p)
		if lc.y > -0.1 and lc.y < 0.45:
			total += maxf(0.0, 0.36 - Vector2(lc.x, lc.z).length())
		elif lc.y >= 0.45 and lc.y < 0.66:
			total += maxf(0.0, 0.31 - Vector2(lc.x, lc.z).length())  # the hood
		var lh := head.to_local(p)
		total += maxf(0.0, 0.22 - lh.distance_to(Vector3(0, 0.3, 0)))
		if lh.y > 0.02 and lh.y < 0.32:
			total += maxf(0.0, 0.23 - Vector2(lh.x, lh.z).length())
		total += maxf(0.0, 0.12 - lh.distance_to(Vector3(0, 0.13, -0.21)))
	return total

func _process(d):
	if wait > 0.0:
		wait -= d
		return false
	if c.anim._bow.is_empty() or c.anim._bow.has("none"):
		check(false, "the Archer's bow has a string")
		return _done()
	if notes.is_empty():
		notes["rest"] = true
		# a shoulder cap on each arm (Thiago, 30 Nov: she looked like she had
		# no shoulder joint): a ball near the top of the upper arm
		var caps := 0
		for side in ["L", "R"]:
			var arm: Node3D = c.anim.joints["Arm" + side]
			for m in arm.get_children():
				if m is MeshInstance3D and (m as MeshInstance3D).mesh is SphereMesh and (m as Node3D).position.y > -0.12:
					caps += 1
					break
		check(caps == 2, "both arms have a shoulder cap (%d)" % caps)
		rest_pen = _pen("R") + _pen("L")
		check(_nock_local().distance_to(_mid()) < 0.01 and not (c.anim._bow["arrow"] as Node3D).visible,
			"standing: the string straight, no arrow in her hand")
	var parent: Node3D = c.anim._bow["parent"]
	if phase != "":
		t += d
		# never bent to the far side of the bow (a quiver past it is fine)
		worst_front = maxf(worst_front, _mid().z - _nock_local().z)
		# (from 0.3 s into the build-up: before that it's still blending out of
		# whatever idle gesture she was in)
		# (and only while the move plays: standing idle has its own gestures)
		# (and only the move itself: as it ends she may start an idle fidget,
		# a thinking pose with a paw at her chin, on its own random timer.
		# That's what made this fail now and then; 7 Dec.)
		var pen := _pen("R") + _pen("L") if (phase != "build" or t > 0.3) and c.anim._seq_key == "test" else 0.0
		if pen > worst_pen:
			worst_pen = pen
			worst_pen_at = "%s (%s)" % [cur[0], phase]
	match phase:
		"":
			if queue.is_empty():
				return _siphon()
			cur = queue.pop_front()
			var seq: Dictionary = cur[1]
			c.anim._begin_build(seq, "test", 1.5, float(seq["impact"]) + 0.6)
			phase = "build"
			t = 0.0
		"build":
			if t >= 0.5:
				var hand: Vector3 = c.anim.right_hand_point()
				var q := _quiver_top()
				check(hand.distance_to(q) < 0.2 and (c.anim._bow["arrow"] as Node3D).visible,
					"%s: building up, her hand is at the quiver (%.2f m) pulling an arrow" % [cur[0], hand.distance_to(q)])
				phase = "aim"
		"aim":
			if t >= 0.6 + float(cur[1]["impact"]) + 0.05:
				var hand := parent.to_local(c.anim.right_hand_point())
				var nock := _nock_local()
				var arrow: Node3D = c.anim._bow["arrow"]
				var fwd := c.global_transform.basis.inverse() * (-arrow.global_basis.z)
				var flat := Vector2(fwd.x, fwd.z).normalized()
				var yaw := rad_to_deg(acos(clampf(-flat.y, -1.0, 1.0)))
				check(nock.distance_to(hand) < 0.06 and nock.distance_to(_mid()) > 0.35,
					"%s: held at full draw, the string pulled back %.2f m to her hand" % [cur[0], nock.distance_to(_mid())])
				check(arrow.visible and yaw < 30.0, "%s: the arrow on the bow points at the target (%.0f° off)" % [cur[0], yaw])
				# drawn like an archer: the elbow back behind the hand, out at the
				# side, not tucked behind her neck (Thiago, 30 Nov)
				var inv := c.global_transform.affine_inverse()
				var elbow := inv * (c.anim.joints["ForearmR"] as Node3D).global_position
				var hand_f := inv * c.anim.right_hand_point()
				var neck := inv * (c.anim.joints["Head"] as Node3D).global_position
				var behind := (hand_f - elbow).dot(fwd)
				var side := Vector2(elbow.x - neck.x, elbow.z - neck.z).length()
				check(behind > 0.12 and side > 0.3, "%s: the drawing elbow is back behind the hand (%.2f m) and out from her neck (%.2f m)" % [cur[0], behind, side])
				var pitch := rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
				notes[cur[2]] = pitch
				c.anim._seq_hold = false
				phase = "loose"
				t = 0.0
		"loose":
			if t >= 0.12 and not notes.has(cur[0] + "gone"):
				notes[cur[0] + "gone"] = true
				check(not (c.anim._bow["arrow"] as Node3D).visible, "%s: let go, the arrow is gone from the bow" % cur[0])
			if t >= 0.5:
				check(_nock_local().distance_to(_mid()) < 0.02, "%s: the string snaps back straight" % cur[0])
				phase = ""
				wait = 0.4
	return false

var siphon_t := -1.0
func _siphon():
	var s: Dictionary = MoveAnims.ABILITIES["archer"]["Siphon Shot"]
	if siphon_t < 0.0:
		c.anim.play_sequence(s)
		siphon_t = 0.0
		return false
	siphon_t += 1.0 / 60.0
	var sp := _pen("R") + _pen("L")
	if sp > worst_pen:
		worst_pen = sp
		worst_pen_at = "Siphon Shot"
	if siphon_t >= float(s["impact"]) - 0.02:
		var hand := (c.anim._bow["parent"] as Node3D).to_local(c.anim.right_hand_point())
		check(_nock_local().distance_to(hand) < 0.06 and (c.anim._bow["arrow"] as Node3D).visible,
			"Siphon Shot (no build-up): the arrow is fetched and drawn before it's loosed")
		check(float(notes["Exposing Shot"]) < -10.0, "Exposing Shot aims low, at the legs (%.0f°)" % float(notes["Exposing Shot"]))
		check(float(notes["Arrow Rain"]) > 30.0, "Arrow Rain is loosed up into the sky (%.0f°)" % float(notes["Arrow Rain"]))
		check(absf(float(notes["Shoot"])) < 10.0, "Shoot is level (%.0f°)" % float(notes["Shoot"]))
		check(worst_front < 0.09, "the string never bends to the far side of the bow (%.2f m)" % worst_front)
		check(worst_pen < 0.15, "her arms stay out of her body and head (deepest %.3f m, %s; standing %.3f)" % [worst_pen, worst_pen_at, rest_pen])
		return _done()
	return false

func _done():
	print("FAILS: %d" % fails)
	quit()
	return true
