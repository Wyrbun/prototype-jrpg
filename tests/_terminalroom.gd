extends SceneTree
# The Compound, stage 5: the terminal room. The save terminal on the wall
# (the party's first words, the camera turning to its screen, saving in
# a slot, HP restored, a lost fight returns here, not the pouch); the
# cracked window onto the assembly hall (looking out); now and then a thud
# in the walls (the party hears it, once); the way west to the assembly hall.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var lines_seen: Array = []
var cam_on_screen := false
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	PrologueSave.folder = "user://test_"  # (never the player's own saves)
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_sort_solved", "compound_storage_seen"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "compound_terminal.tscn"
	FieldScene.start_entry = "from_storage"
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
func talkable(verb: String) -> Node3D:
	for n in decor().find_children("*", "Node3D", true, false):
		if n.has_meta("examine") and n.get_meta("examine") == verb:
			return n
	return null
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f):
		if f.talk_ui.text != "" and (lines_seen.is_empty() or lines_seen[-1][1] != f.talk_ui.text):
			lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		if f.talk_ui.waiting:
			f.talk_ui.advance()
		if f.talk_ui.options.size() > 0:  # the terminal: save in slot 1 (over it, if asked)
			f.talk_ui.pick(0)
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
			check(dec.screen != null and dec.hum != null and dec.hum.playing, "a terminal on the wall: its screen, its hum")
			FieldState.hp[0] = 10
			FieldState.pouch["Potion"] = 0
			f._talk_to(talkable("Use"))
			next()
		1:
			var dec = decor()
			if f.in_scene and dec.screen:
				var to: Vector3 = (dec.screen_middle() - f.camera.global_position).normalized()
				if f.camera.shot_on and (-f.camera.global_basis.z).dot(to) > 0.98:
					cam_on_screen = true
			if f.in_scene and t < 20.0: return false
			check(said("Like the one in the mine") and said("look out of place"), "the party's first words")
			check(cam_on_screen, "the camera turns to its screen")
			check(PrologueSave.exists("1") and PrologueSave.info("1")["kind"] == "terminal", "saved in slot 1")
			PrologueSave.delete("1")
			check(FieldState.hp[0] == -1 and int(FieldState.pouch.get("Potion", 0)) == 0, "HP restored, not the pouch")
			check(FieldState.respawn_room.ends_with("compound_terminal.tscn") and FieldState.respawn_entry == "from_storage", "a lost fight comes back here")
			check(said("Rested again"), "and after")
			f._talk_to(talkable("Look"))
			next()
		2:
			if f.in_scene and t < 10.0: return false
			check(said("A big hall") and said("Cranes"), "the window: a big dark hall beyond")
			next()
		3:
			if (decor().thuds < 1 or not said("Something big")) and t < 24.0: return false
			check(decor().thuds >= 1, "a thud in the walls")
			check(said("Inside the walls") and said("Something big"), "the party hears it")
			f.go_to(R + "compound_assembly.tscn", "from_terminal")
			next()
		4:
			if f.changing or t < 1.0: return false
			check(f.room_path.ends_with("compound_assembly.tscn"), "the way west: the assembly hall")
			print("FAILS: ", fails)
			quit()
			return true
	return false
