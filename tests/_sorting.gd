extends SceneTree
# The Compound, stage 3: the junction (a shutter west with three red lamps,
# wires to the open way north, the party's remark, the worn floor plan) and
# the sorting floor: three blind automatons rolling back and forth on their
# tracks, behind a railing people can't pass; a marble that knocks one as it
# passes its spur sends it down onto its plate (it stays); a knock anywhere
# else only stuns it; the far track's spur is open to a straight shot (the low wall's short)
# off the east wall; all three: the junction's shutter opens (green lamps)
# and the way on to the storage hall.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var lines_seen: Array = []
var track := 0
var thrown := false
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_door_open", "hunters_left", "compound_stairs_seen", "compound_intake_seen", "won_intake_sentry", "compound_intake_after"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_junction.tscn"
	FieldScene.start_entry = "from_intake"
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
func decor():
	return f.room.get_node("Decor")
func remarked(part: String) -> bool:
	return f.talk_ui.text.contains(part) or said(part)
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f):
		if f.talk_ui.waiting:
			lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
			f.talk_ui.advance()
		if f.talk_ui.text != "" and (lines_seen.is_empty() or lines_seen[-1][1] != f.talk_ui.text):
			lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
	if t > 30.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.5 or f.changing: return false
			var dec = decor()
			check(dec.shutter != null and dec.shutter.has_meta("solid"), "the junction: the shutter west is shut")
			check(dec.lamps.size() == 3 and dec.lamps.all(func(l): return l.material_override == Figure.material(CompoundDecor.LAMP_OFF)), "three lamps over it, all red")
			# (Into the middle with everyone: the line waits until the
			# party's all in, 7 Dec.)
			f.leader.place(Vector3(0.5, 0, 0), PI / 2.0)
			f.place_party(Vector3(0.5, 0, 0), PI / 2.0)
			next()
		1:
			if not remarked("Three little lamps") and t < 6.0: return false
			check(remarked("Three little lamps"), "the party notices the lamps and the wires")
			var dec = decor()
			f._talk_to(dec.get_children().filter(func(c): return c.has_meta("examine") and c.get_meta("examine") == "Read")[0])
			next()
		2:
			if f.in_scene and t < 10.0: return false
			check(said("INTAKE") and said("ASSEMBLY"), "the worn floor plan: a few words left")
			f.go_to(R + "compound_sorting.tscn", "from_junction")
			next()
		3:
			if f.changing or t < 1.0: return false
			var dec = decor()
			check(dec.sorters.size() == 3 and dec.sorters.all(func(a): return a.blind and not a._cone.visible), "the sorting floor: three automatons, blind to the party")
			# (8 Dec) Knocks stay on the groove: side-on, it just stops; along
			# the lane, it's pushed along. Not near a spur, so nothing's sorted.
			var a0: RoundAutomaton = dec.sorters[0]
			check(a0.knock_along_track and a0.track_dir(a0.global_position).abs().is_equal_approx(Vector3(1, 0, 0)), "the sorters' knocks run along their lanes")
			a0.marble_hit(Vector3(0, 0, -1))
			check(a0._knock.length() < 0.01, "hit side-on: no knock off the groove, it just stops")
			a0.marble_hit(Vector3(1, 0, -1))
			check(absf(a0._knock.z) < 0.01 and a0._knock.x > 0.5, "hit at an angle: pushed along the lane only (%s)" % a0._knock)
			a0._knock = Vector3.ZERO
			a0.stunned_left = 0.0
			set_meta("p0", dec.sorters.map(func(a): return a.global_position))
			Input.action_press("move_forward")
			next()
		4:
			if t < 2.0: return false
			Input.action_release("move_forward")
			var dec = decor()
			var p0: Array = get_meta("p0")
			check(dec.sorters.all(func(a): return a.global_position.distance_to(p0[dec.sorters.find(a)]) > 0.5), "rolling their tracks on their own")
			check(f.leader.global_position.z > 2.6, "the railing stops the party (z %.2f)" % f.leader.global_position.z)
			check(remarked("not even looking at us"), "the party's remark")
			# A knock well away from a spur: stunned, nothing more.
			var a: RoundAutomaton = dec.sorters[1]
			var at: Vector3 = a.global_position
			if absf(dec.to_local(at).x - CompoundDecor.SPURS[1][0]) < 2.0:
				return false
			f.tools.throw_marble(at + Vector3(0, 0.06, 1.0), Vector3(0, 0, -1))
			next()
		5:
			var a: RoundAutomaton = decor().sorters[1]
			if not a.is_stunned() and t < 1.0: return false
			check(a.is_stunned() and not FieldState.flag("sort_plate_1"), "knocked away from its spur: only stunned")
			next()
		6:
			if decor().sorters[1].is_stunned(): return false
			track = 0
			thrown = false
			next()
		7:
			# Each track: wait till its automaton is at the spur, knock it north.
			var dec = decor()
			var a: RoundAutomaton = dec.sorters[track]
			var spur: float = CompoundDecor.SPURS[track][0]
			if not thrown:
				var lx: float = dec.to_local(a.global_position).x
				if absf(lx - spur) > 0.15 or a.is_stunned():
					return false
				f.tools.throw_marble(a.global_position + Vector3(0, 0.06, 0.7), Vector3(0, 0, -1))
				thrown = true
				t = 0.0
				return false
			if not FieldState.flag("sort_plate_%d" % track) and t < 3.0: return false
			if t < 1.5: return false
			check(FieldState.flag("sort_plate_%d" % track), "track %d: knocked at its spur, it rolls down onto its plate" % (track + 1))
			var plate: Vector3 = dec.to_global(CompoundDecor.SPURS[track][1])
			check(Vector2(a.global_position.x - plate.x, a.global_position.z - plate.z).length() < 0.2, "and stays there")
			track += 1
			thrown = false
			t = 0.0
			if track == 2:
				next()
		8:
			# The far track: the low wall's shorter now (Thiago, 23 Nov), so a
			# straight shot from the walkway reaches its spur.
			var dec = decor()
			f.leader.place(dec.to_global(Vector3(-1.0, 0, 3.4)), 0.0)
			next()
		9:
			if t < 0.3: return false
			var dec = decor()
			f.leader.facing = 0.0
			f.leader.figure.rotation.y = 0.0
			f.tools.aiming = true
			var path: Array = f.tools.aim_path()
			f.tools.aiming = false
			var reaches := path.any(func(p): var l = dec.to_local(p); return l.z < -5.6 and absf(l.x + 1.0) < 1.0)
			check(reaches, "a straight shot from the walkway reaches the far track's spur")
			track = 2
			thrown = false
			step = 10
			t = 0.0
		10:
			var dec = decor()
			var a: RoundAutomaton = dec.sorters[2]
			var spur: float = CompoundDecor.SPURS[2][0]
			if not thrown:
				var lx: float = dec.to_local(a.global_position).x
				if absf(lx - spur) > 0.15 or a.is_stunned():
					return false
				# (From the east, as a banked marble arrives.)
				f.tools.throw_marble(a.global_position + Vector3(0.8, 0.06, 0.1), Vector3(-1, 0, -0.1).normalized())
				thrown = true
				t = 0.0
				return false
			if not FieldState.flag("compound_sort_solved") and t < 4.0: return false
			check(FieldState.flag("sort_plate_2"), "track 3: knocked from the side at its spur, onto its plate")
			check(FieldState.flag("compound_sort_solved"), "all three: solved")
			next()
		11:
			if not remarked("back in the junction") and t < 8.0: return false
			check(remarked("all three") and remarked("back in the junction"), "\"Something opened, back in the junction.\"")
			f.go_to(R + "compound_junction.tscn", "from_sorting")
			next()
		12:
			if f.changing or t < 1.0: return false
			var dec = decor()
			check(not dec.shutter.has_meta("solid") and dec.shutter.position.y > 2.0, "the shutter's open")
			check(dec.lamps.all(func(l): return l.material_override == Figure.material(CompoundDecor.LAMP_ON)), "three green lamps")
			f.go_to(R + "compound_storage.tscn", "from_junction")
			next()
		13:
			if f.changing or t < 1.0: return false
			check(f.room_path.ends_with("compound_storage.tscn"), "the way on: the storage hall")
			print("FAILS: ", fails)
			quit()
			return true
	return false
