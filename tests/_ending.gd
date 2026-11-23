extends SceneTree
# The Prologue's ending: after the Haywire Automaton, Aurora wakes the lower
# chamber's old service door; the service way up (Aurora and Wyr's lines);
# out through a slab in the mine cave's wall by the cart; Albert, Merlowe
# and two soldiers with lanterns find Wyr; Wyr tells them about Aurora; the
# camp at night (the hunters there, sent by Wyr), the Captain's word;
# "End of the Prologue"; the title screen. (_shotending: pictures, SHOT=prefix.)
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
	OutskirtsDecor.quick_end = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.keep_party(1)
	for n in ["marble_bag", "compound_broke_in", "compound_fell", "compound_landed", "helmet_off", "aurora", "won_haywire",
			"camp_arrival", "pouch_given", "mine_briefing", "hunters_met", "hunters_to_camp", "hunters_left"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "compound_lower.tscn"
	FieldScene.start_entry = "from_fall"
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
func door(name: String) -> FieldDoor:
	return f.room.get_node("Doors/" + name) as FieldDoor
func _process(d) -> bool:
	t += d
	if Sfx.current_music() == "reunion": seen_reunion = true
	if f and is_instance_valid(f) and f.talk_ui.waiting:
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
			check(f.room.get_node("Decor")._service_solid != null or FieldState.flag("secret_path_open"), "the service door starts sealed")
			next()
		1:
			if not FieldState.flag("haywire_beaten") or f.in_scene:
				if t < 30.0: return false
			check(said("old service door") and said("open doors, too"), "Aurora wakes the old service door")
			check(FieldState.flag("secret_path_open") and f.room.get_node("Decor")._service_solid == null, "it's open (the way's clear)")
			check(Sfx.current_music() == "relief" and FieldScene.music_hold == "relief", "calm music after the fight")
			f.leader.place(door("Door_west").global_position - Vector3(0, 1.2, 0), 0.0)
			next()
		2:
			if not f.room_path.ends_with("compound_shaft.tscn") or f.changing or f.in_scene or t < 2.0:
				if t < 20.0: return false
			check(f.room_path.ends_with("compound_shaft.tscn"), "up the service way")
			check(said("Take it slowly") and said("smell coal"), "Aurora and Wyr on the way up")
			f.leader.place(door("Door_up").global_position - Vector3(0, 1.2, 0), 0.0)
			next()
		3:
			if not f.room_path.ends_with("mine_cave.tscn"):
				return false
			check(true, "out into the mine's cave")
			var dec = f.room.get_node("Decor")
			check(dec.get_node_or_null("SecretWay") != null and not (f.room.get_node("Geometry/Wall_2") as CSGBox3D).use_collision, "the slab's opening in the cave wall")
			next()
		4:
			if not f.room_path.ends_with("outskirts.tscn"):
				if t < 40.0: return false
			check(seen_reunion, "happy music when they find Wyr")
			check(said("I'm back in the mine") and said("Wyr! You're alive!") and said("She's called Aurora") and said("bracer's glowing"), "the reunion: Wyr tells them about Aurora")
			next()
		5:
			var title := root.get_children().any(func(c): return c.scene_file_path.ends_with("title_menu.tscn"))
			if f and is_instance_valid(f) and f.room_path.ends_with("outskirts.tscn") and not _seen_night:
				_seen_night = true
				check(f._env.background_color.v < 0.1, "the camp, at night")
				var dec = f.room.get_node("Decor")
				check(Sfx.current_music() == "" and dec.fire_sound != null and dec.fire_sound.playing, "no music at the camp: the fire and the wind")
			if not title: return false
			check(said("Glad you made it") and said("Their medic says I'll be fine"), "the hunters at the camp (sent there)")
			check(said("Soldier.") and said("voice in your head") and said("tell me everything again"), "the Captain's word")
			check(said("I'll be here"), "Aurora, last")
			check(FieldState.flag("prologue_over"), "the Prologue's over")
			check(true, "End of the Prologue, then the title screen")
			print("FAILS: ", fails)
			quit()
			return true
	return false
var _seen_night := false
var seen_reunion := false
