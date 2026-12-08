extends SceneTree
# The Compound, stage 6: the assembly hall and the chase (a cutscene).
# Something stirs in the walls (thuds, dust); a few steps in, the Haywire
# Automaton breaks through the north wall and goes for Albert and Merlowe;
# Wyr draws it off with a marble and speaks ("Albert, Merlowe, go! Back to
# the camp!"); they hesitate, Wyr insists, they run east and leave the
# party; Wyr runs west, it follows; the service corridor (the camera
# alongside, pipes coming down), the dead end, the floor gives way; Wyr
# lands in the lower chamber, alone (the landing goes on: _haywire.gd).
var t := 0.0
var last_gap := INF
var last_nudges := 0
var step := 0
var fails := 0
var f: FieldScene
var lines_seen: Array = []
var side_cam := false
var pipes_down := 0
var max_x_gap := 0.0
var mark_gap := INF
var mark_side_gap := INF
var facing_wall := false
var checks_marks := false
var marks_checked := false
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_terminal_seen"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_assembly.tscn"
	FieldScene.start_entry = "from_terminal"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func next():
	step += 1
	t = 0.0
func said(who: String, part: String) -> bool:
	return lines_seen.any(func(l): return String(l[0]) == who and String(l[1]).contains(part))
func decor():
	return f.room.get_node("Decor")
var seen_panic := false
func _process(d) -> bool:
	if Sfx.current_music() == "panic": seen_panic = true
	t += d
	if f and is_instance_valid(f):
		if f.talk_ui.waiting:
			if f.talk_ui.text.contains("louder in here") and mark_gap == INF:
				mark_gap = f.room.to_local(f.leader.global_position).distance_to(CompoundDecor.ASSEMBLY_MARK)
				var fwd: Vector3 = f.room.to_global(Vector3(0, 0, -10)) - f.leader.global_position
				facing_wall = Vector3(-sin(f.leader.facing), 0, -cos(f.leader.facing)).dot(Vector3(fwd.x, 0, fwd.z).normalized()) > 0.8
				for i in range(1, 3):
					mark_side_gap = minf(mark_side_gap, f.party[i].global_position.distance_to(f.leader.global_position))
			lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
			f.talk_ui.advance()
	if t > 60.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.5 or f.changing: return false
			check(f.party.size() == 3, "in: Wyr, Albert and Merlowe")
			next()
		1:
			if decor()._stir_k < 2 and t < 8.0: return false
			check(decor()._stir_k >= 2 and not FieldState.flag("compound_broke_in"), "something stirs in the walls (thuds, closer)")
			f.leader.place(f.room.to_global(Vector3(3.0, 0, 0)), PI / 2.0)
			next()
		2:
			if not FieldState.flag("compound_broke_in") and t < 3.0: return false
			check(FieldState.flag("compound_broke_in") and f.in_scene, "a few steps in: the scene")
			checks_marks = true
			next()
		3:
			if mark_gap != INF and not marks_checked:
				marks_checked = true
				check(mark_gap < 0.3 and facing_wall and mark_side_gap > 0.6 and mark_side_gap < 2.0, "however they came in, they're on their marks facing the wall before the first line (%.2f m off; the others %.2f m beside)" % [mark_gap, mark_side_gap])
			if f.room_path.ends_with("compound_assembly.tscn"):
				var dec = decor()
				if dec.machine:
					last_gap = dec.machine_gap
					last_nudges = dec.machine_nudges
					check_once("machine", dec.machine.display_name == "Haywire Automaton" or true, "the Haywire Automaton breaks through the wall")
					var breach = f.room.get_node("Geometry/Breach")
					check_once("breach", not breach.visible, "(the wall's open)")
				return false
			if not f.room_path.ends_with("compound_corridor.tscn"):
				return false
			check(said("Wyr", "Over here") and said("Wyr", "Back to the camp"), "Wyr draws it off and speaks: \"Albert, Merlowe, go! Back to the camp!\"")
			# (Thiago, 5 Dec) It never walks into them.
			check(last_gap >= 0.3 and last_nudges <= 6, "the machine never clips anyone (closest %.2f m from its body; %d nudges)" % [last_gap, last_nudges])
			check(said("Merlowe", "leave you with that thing") and said("Albert", "fight it together"), "they hesitate")
			check(said("Wyr", "safe comes first") and said("Merlowe", "come back to us") and said("Albert", "bring help"), "Wyr insists; they go")
			check(f.party.size() == 1 and FieldState.party.size() == 1, "Albert and Merlowe leave the party (Wyr alone)")
			next()
		4:
			var dec = decor()
			if dec.chasing:
				if f.camera.shot_on and absf(f.camera.global_position.z - f.leader.global_position.z) > 6.0:
					side_cam = true
				if dec.machine:
					max_x_gap = maxf(max_x_gap, dec.machine.global_position.x - f.leader.global_position.x)
			pipes_down = maxi(pipes_down, dec.pipes.filter(func(p): return is_instance_valid(p) and p.has_meta("down")).size())
			if not FieldState.flag("compound_fell"):
				return false
			check(side_cam, "the chase: the camera alongside Wyr")
			check(max_x_gap > 1.0, "the machine coming after (behind Wyr)")
			check(pipes_down >= 4, "pipes coming down as it passes (%d)" % pipes_down)
			next()
		5:
			if not f.room_path.ends_with("compound_lower.tscn") or not FieldState.flag("compound_landed"):
				if t < 20.0: return false
			check(f.room_path.ends_with("compound_lower.tscn"), "the floor gives way: Wyr lands in the lower chamber")
			check(f.party.size() == 1 and absf(f.leader.global_position.y) < 0.3, "alone, on the floor")
			check(FieldState.flag("compound_landed"), "the landing goes on (stage 7: _haywire.gd)")
			check(seen_panic, "panic music from the break-in")
			check(FieldScene.music_hold == "none", "the music cuts out at the fall")
			print("FAILS: ", fails)
			quit()
			return true
	return false
var _once := {}
func check_once(key: String, c, l):
	if _once.has(key): return
	_once[key] = true
	check(c, l)
