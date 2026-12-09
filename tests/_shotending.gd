extends SceneTree
# Pictures of the ending: SHOT_door, SHOT_shaft, SHOT_slab, SHOT_reunion, SHOT_aurora_told,
# SHOT_night, SHOT_captain, SHOT_card.
var saved := {}
var hold := 0.0
# The Prologue's ending: after the Haywire Automaton, Aurora wakes the lower
# chamber's old service door; the service way up (Aurora and Wyr's lines);
# out through a slab in the mine cave's wall by the cart; Albert, Merlowe
# and two soldiers with lanterns find Wyr; Wyr tells them about Aurora; the
# camp at night (the hunters there, sent by Wyr), the Captain's word;
# Wyr turns in (the morning after is _debriefing). (_shotending: pictures, SHOT=prefix.)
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
const SHOTS := {"back in the mine": "slab_open", "open doors, too": "door", "smell coal": "shaft", "Wyr! You're alive": "reunion",
	"She's called Aurora": "aurora_told", "Sit down, Wyr": "night", "voice in your head": "captain", "Was that you?": "tent", "I'll keep watch": "last"}
func save(n: String) -> void:
	if saved.has(n): return
	saved[n] = true
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
	print("saved ", n)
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
	if f and is_instance_valid(f):
		if f.talk_ui.typing:
			f.talk_ui.advance()
		elif f.talk_ui.waiting:
			for k in SHOTS:
				if f.talk_ui.text.contains(k): save(SHOTS[k])
			hold += d
			if hold > 0.5:
				hold = 0.0
				lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
				f.talk_ui.advance()
		if f.room_path.ends_with("mine_cave.tscn") and FieldState.flag("reunion") and not FieldState.flag("prologue_night"):
			if not has_meta("c0"): set_meta("c0", t)
			if t > float(get_meta("c0")) + 1.4: save("slab")
			if t > float(get_meta("c0")) + 2.6:
				save("slab2")
				if OS.get_environment("ONLYSLAB") != "":
					quit()
	for c in root.get_children():
		if c is FieldScene:
			var card = c.find_child("EndTitle", true, false)
			if card and card.get_parent().modulate.a > 0.9: save("card")
	if t > 120.0:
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
			check(said("I'm back in the mine") and said("Wyr! You're alive!") and said("She's called Aurora") and said("bracer's glowing"), "the reunion: Wyr tells them about Aurora")
			next()
		5:
			var title := root.get_children().any(func(c): return c.scene_file_path.ends_with("title_menu.tscn"))
			if f and is_instance_valid(f) and f.room_path.ends_with("outskirts.tscn") and not _seen_night:
				_seen_night = true
				check(f._env.background_color.v < 0.1, "the camp, at night")
			if not FieldState.flag("prologue_morning") and not title: return false
			check(said("Glad you made it") and said("Their medic says I'll be fine"), "the hunters at the camp (sent there)")
			check(said("Soldier.") and said("voice in your head") and said("tell me everything again"), "the Captain's word")
			check(said("Was that you?") and said("I could only watch") and said("I'll keep watch"), "in the tent: Wyr asks Aurora about the door")
			check(FieldState.flag("prologue_morning"), "Wyr turns in: the morning next")
			print("FAILS: ", fails)
			quit()
			return true
	return false
var _seen_night := false
