extends SceneTree
# The Compound, stage 4: the storage hall. Three Defective Sentries (a
# guard turning by the way west, two walking the side aisles) with sight
# cones on the floor; shelves block their sight; the party's lines coming
# in; a marble stuns one (its cone goes out); a marble clacking nearby makes
# one look that way; being seen starts a fight (with fights off: the
# message); the way west to the terminal room.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var lines_seen: Array = []
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_sort_solved"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_storage.tscn"
	FieldScene.start_entry = "from_junction"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func next():
	step += 1
	t = 0.0
func said(part: String) -> bool:
	return lines_seen.any(func(l): return String(l[1]).contains(part))
func sentry(nm: String) -> FieldEnemy:
	return f.room.get_node("Enemies/" + nm) as FieldEnemy
func room_pt(x: float, z: float) -> Vector3:
	return f.room.to_global(Vector3(x, 0, z))
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f) and f.talk_ui.text != "" and (lines_seen.is_empty() or lines_seen[-1][1] != f.talk_ui.text):
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
	if t > 20.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.5 or f.changing: return false
			check(f.enemies.size() == 3 and f.enemies.all(func(e): return e.figure and e.figure.display_name == "Defective Sentry"), "three Defective Sentries")
			check(f.enemies.all(func(e): return e._cone.visible and not e.alarm_only), "their sight on the floor (they fight)")
			f.leader.place(room_pt(6.5, 0), PI / 2.0)
			next()
		1:
			if not said("blind it for a moment") and t < 14.0: return false
			check(said("watch where they're looking"), "the party's lines coming in")
			check(said("blind it for a moment"), "(a marble should blind one)")
			# Shelves block sight: just behind the north shelf row, in the
			# guard's range, unseen; out in the middle aisle in front, seen.
			var g := sentry("Guard")
			g.facing = -PI / 2.0  # (looking east, down the middle aisle)
			g._face_figure()
			g.calm_left = 0.0
			f.leader.place(room_pt(-4.0, -3.2), 0.0)
			check(not g._sees_leader(), "behind the shelves: unseen")
			f.leader.place(room_pt(-4.0, 0.0), 0.0)
			check(g._sees_leader(), "in the middle aisle in front of it: seen")
			f.leader.place(room_pt(6.5, 0), PI / 2.0)
			next()
		2:
			if t < 0.3: return false
			# A marble at the north walker: stunned, its sight goes out.
			var n := sentry("NorthWalker")
			f.tools.throw_marble(n.global_position + Vector3(1.2, 0.06, 0), Vector3(-1, 0, 0))
			next()
		3:
			var n := sentry("NorthWalker")
			if not n.is_stunned() and t < 1.0: return false
			check(n.is_stunned() and not n._cone.visible and not n._sees_leader(), "a marble stuns a sentry: its sight goes out")
			next()
		4:
			if sentry("NorthWalker").is_stunned() and t < 4.0: return false
			check(not sentry("NorthWalker").is_stunned() and sentry("NorthWalker")._cone.visible, "and it comes round")
			# A marble clacking off the north wall near the guard.
			var g := sentry("Guard")
			g.facing = -PI / 2.0
			g._face_figure()
			set_meta("from_facing", g.facing)
			f.tools.throw_marble(room_pt(-8.6, 2.6) + Vector3(0, 0.06, 0), Vector3(0, 0, 1))  # (off the crate nearby)
			next()
		5:
			var g := sentry("Guard")
			if g.heard_left > 0.0 and not has_meta("heard"):
				set_meta("heard", true)
			if not has_meta("heard") and t < 1.5: return false
			if t < 1.2: return false
			check(has_meta("heard"), "a marble clacking nearby: the guard hears it")
			var to: Vector3 = g._heard_at - g.global_position
			var aim := atan2(-to.x, -to.z)
			check(absf(wrapf(g.facing - aim, -PI, PI)) < 0.5 and absf(wrapf(g.facing - float(get_meta("from_facing")), -PI, PI)) > 0.4, "and turns to look that way")
			next()
		6:
			if sentry("Guard").heard_left > 0.0 and t < 5.0: return false
			# Seen: a fight would start (fights off in this test: the message).
			var g := sentry("Guard")
			g.facing = -PI / 2.0
			g._face_figure()
			g.calm_left = 0.0
			f.leader.place(room_pt(-5.0, 0.0), PI / 2.0)
			next()
		7:
			if f.last_engagement.is_empty() and t < 6.0: return false
			check(not f.last_engagement.is_empty() and f.last_engagement[0].figure.display_name == "Defective Sentry", "seen and caught: a fight with the sentries")
			f.go_to(R + "compound_terminal.tscn", "from_storage")
			next()
		8:
			if f.changing or t < 1.0: return false
			check(f.room_path.ends_with("compound_terminal.tscn"), "the way west: the terminal room")
			print("FAILS: ", fails)
			quit()
			return true
	return false
