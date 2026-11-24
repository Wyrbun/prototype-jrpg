extends SceneTree
# The Compound, stage 1: the Mysterious Door opens for the party (Albert
# and Merlowe look it over, the core lights, a garbled "Access granted",
# the door slides aside into the wall, everyone watching it; the hunters
# carry Tamsin out; then you just walk through);
# the stairs down (rock, concrete, metal; walking down the ramp; the light
# flickering on; the party's remark); on through to the intake hall and
# back; up again into the hunters' room with the door still open.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var lines_seen: Array = []
var remarks_seen: Array = []
var top_y := 0.0
var options_seen := PackedStringArray()
var pick := 0
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "mine2_puzzle_solved", "hunters_met", "hunters_fought", "hunters_none", "hunters_talked"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_hall"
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
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f):
		if f.talk_ui.waiting:
			lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
			f.talk_ui.advance()
		if not f.talk_ui.options.is_empty():
			options_seen = f.talk_ui.options
			f.talk_ui.pick(pick)
		for b in f.get_tree().get_nodes_in_group("remark_balloon") if false else []:
			pass
	if t > 60.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 1.5 or f.changing: return false
			var dec = decor()
			check(dec.mystery_door != null and dec._door_halves.size() == 2, "the Mysterious Door, in two halves")
			check(dec._mystery_look.get_meta("examine") == "Look", "shut: you can look at it")
			f._talk_to(dec._mystery_look)
			next()
		1:
			if not FieldState.flag("compound_door_open") or f.in_scene:
				if t < 55.0: return false
			var dec = decor()
			check(said("No handle") and said("glowing"), "Albert and Merlowe look it over")
			check(lines_seen.any(func(l): return String(l[0]) == "" and String(l[1]).contains("Acc") and String(l[1]).contains("gr")), "a garbled \"Access granted\" from somewhere")
			check(FieldState.flag("compound_door_open"), "it opens for them")
			check(absf(dec._door_slide.position.x) > 3.0, "the door slid aside into the wall")
			check(dec._mystery_solid == null, "nothing in the way")
			check(dec._core.material_override == Figure.material(Color(0.62, 0.86, 1.0)), "the core lit up")
			check(said("A week we tried") and said("access granted") and said("Or something"), "the hunters can't believe it; someone, or something, is letting them in")
			check(said("what do we do with them") and options_seen == PackedStringArray(["Send them to the camp", "Let them go"]), "Merlowe asks Wyr what to do with the hunters (two answers)")
			check(FieldState.flag("hunters_to_camp") and said("Albert sent you") and said("For Tamsin"), "sent to the camp: Albert vouches for them")
			check(FieldState.flag("hunters_left") and dec._carrying, "and they leave, carrying Tamsin between them")
			var way: FieldDoor = f.room.find_child("Door_mystery", true, false)
			check(way != null and not dec._mystery_look.is_in_group("talkable"), "no \"Go in\": you just walk through")
			# Walk into it (it used to sit inside the wall, out of reach).
			f.leader.place(way.global_position - Vector3(0, 1.5, 0) + Vector3(2.0, 0, 0), PI / 2.0)
			Input.action_press("move_left")
			next()
		2:
			if f.changing or t < 1.0 or not f.room_path.ends_with("compound_stairs.tscn"):
				if t < 10.0: return false
			Input.action_release("move_left")
			check(f.room_path.ends_with("compound_stairs.tscn"), "in: the stairs down (walked in)")
			check(f.room.room_name == "Abandoned Subterranean Compound", "the place's official name")
			check(f.room.dungeon, "a dungeon (weapons out)")
			top_y = f.leader.global_position.y
			check(absf(top_y) < 0.2, "at the top, by the door (y %.2f)" % top_y)
			Input.action_press("move_left")
			next()
		3:
			# Walking west, down the stairs.
			var x: float = f.leader.global_position.x
			if x > -13.5 and t < 12.0: return false
			Input.action_release("move_left")
			var y: float = f.leader.global_position.y
			check(x <= -13.5 and absf(y + 3.0) < 0.3, "walked down the stairs to the bottom (x %.1f, y %.2f)" % [x, y])
			check(decor()._light_on and decor().light.light_energy > 0.5, "the dead light flickered on as they passed")
			check(FieldState.flag("compound_stairs_seen"), "the party remarks on it")
			next()
		4:
			if t < 0.5: return false
			FieldState.set_flag("compound_intake_seen")  # (its scene: _intake.gd)
			f.go_to(R + "compound_intake.tscn", "from_stairs")
			next()
		5:
			if f.changing or t < 1.0: return false
			check(f.room_path.ends_with("compound_intake.tscn") and f.room.ground == "metal", "on into the intake hall (metal underfoot)")
			# Back through its east door.
			Input.action_press("move_right")
			next()
		6:
			if not f.room_path.ends_with("compound_stairs.tscn") and t < 6.0: return false
			Input.action_release("move_right")
			check(f.room_path.ends_with("compound_stairs.tscn"), "and back through its doorway to the stairs")
			next()
		7:
			if f.changing or t < 1.0: return false
			check(absf(f.leader.global_position.y + 3.0) < 0.3, "arriving at the bottom of the stairs")
			f.go_to(R + "mine2_hunters.tscn", "from_ruins")
			next()
		8:
			if f.changing or t < 1.0: return false
			var dec = decor()
			check(f.room_path.ends_with("mine2_hunters.tscn") and f.leader.global_position.x < -7.0, "back up: in front of the door")
			check(absf(dec._door_slide.position.x) > 3.0 and f.room.find_child("Door_mystery", true, false) != null, "and it's still open (walk through)")
			check(dec.gritt == null and dec.vessa == null and dec.tamsin == null, "the hunters are gone (their bedroll's still there)")
			# Again, letting them go this time.
			for n in ["compound_door_open", "hunters_left", "hunters_to_camp"]:
				FieldState.set_flag(n, false)
			lines_seen.clear()
			pick = 1
			f.go_to(R + "mine2_hunters.tscn", "from_ruins")
			next()
		9:
			if f.changing or t < 1.0: return false
			f._talk_to(decor()._mystery_look)
			next()
		10:
			if not FieldState.flag("hunters_left") or f.in_scene:
				if t < 55.0: return false
			check(FieldState.flag("hunters_let_go") and not FieldState.flag("hunters_to_camp"), "or Wyr lets them go")
			check(said("We were sent down here for people like them") and said("old air shaft"), "Albert's surprised; they know a way out")
			print("FAILS: ", fails)
			quit()
			return true
	return false
