extends SceneTree
# Saving the Prologue (Thiago, 30 Nov): three slots written at the save
# terminals and a Quick Save from the field's pause menu (not during a
# scene). Loading puts everything back: the party's HP, the pouch, the
# story flags, experience, enemies beaten, where a lost fight goes, the
# tools, the Prologue's Arts book, the music a scene left playing and the
# play time; a Quick Save at the leader's own spot, a terminal save at the
# terminal. A slot in use asks before it's saved over. The title screen
# offers Load Game once there's a save, and the Boss Rush's save is left
# alone. (Files go to a test folder, never the player's own saves.)
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var spot := Vector3.ZERO
var face := 0.0
var saw_confirm := false
var picks: Array = []
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1

func _initialize():
	PrologueSave.folder = "user://test_"
	for slot in PrologueSave.SLOTS + [PrologueSave.QUICK]:
		PrologueSave.delete(slot)
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_sort_solved", "compound_storage_seen"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldState.hp = [12, -1, 30]
	FieldState.pouch = {"Potion": 1, "Ether": 0, "Revive": 2}
	FieldState.experience = 140
	FieldState.beaten = {"res://x.tscn:Sentry": true}
	FieldState.respawn_room = R + "compound_terminal.tscn"
	FieldState.respawn_entry = "from_storage"
	ArtsBook.reset_prologue()
	ArtsBook.book = "prologue."
	ArtsBook.discover("knight", "Double Slash")
	ArtsBook.book = ""
	PrologueSave.play_time = 3725.0
	FieldScene.music_hold = "panic"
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
func talkable(verb: String) -> Node3D:
	for n in f.room.get_node("Decor").find_children("*", "Node3D", true, false):
		if n.has_meta("examine") and n.get_meta("examine") == verb:
			return n
	return null
func pause_pick(item: String) -> void:
	f.pause_menu.index = f.pause_menu.items().find(item)
	f.pause_menu._select()

func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f) and f.talk_ui:
		if f.talk_ui.waiting:
			f.talk_ui.advance()
		if f.talk_ui.options.size() > 0 and not picks.is_empty():
			var o: PackedStringArray = f.talk_ui.options
			if String(o[0]).begins_with("Save over"):
				saw_confirm = true
			f.talk_ui.pick(int(picks.pop_front()))
	if t > 30.0:
		check(false, "step %d timed out" % step)
		return _done()
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.6 or f.changing: return false
			check(not PrologueSave.any(), "no saves to begin with")
			# Quick Save from the field menu (its own row since 7 Dec): not
			# during a scene...
			check(FieldMenu.ITEMS.has("Quick Save") and FieldMenu.ITEMS.has("Quit to title"), "the field menu has Quick Save and Quit to title")
			f.field_menu.open()
			f.in_scene = true
			f.field_menu.choose("Quick Save")
			check(not PrologueSave.exists(PrologueSave.QUICK) and f.field_menu.message.contains("Can't"), "no Quick Save during a scene")
			f.in_scene = false
			f.field_menu.close()
			f.leader.place(Vector3(1.3, 0, -0.6), 2.0)
			next()
		1:
			if t < 0.4: return false
			spot = f.leader.global_position
			face = f.leader.facing
			f.field_menu.open()
			f.field_menu.choose("Quick Save")
			var i := PrologueSave.info(PrologueSave.QUICK)
			check(not i.is_empty() and i["kind"] == "quick" and f.field_menu.message.contains("Saved"), "Quick Save writes the Quick Save slot")
			check(PrologueSave.label(PrologueSave.QUICK) == "Quick Save: %s  1:02" % f.room.room_name and f.room.room_name != "", "it shows the room and the play time (%s)" % PrologueSave.label(PrologueSave.QUICK))
			f.field_menu.close()
			# Everything changes after the save...
			FieldState.flags = {}
			FieldState.hp = [1, 1, 1]
			FieldState.pouch = {}
			FieldState.experience = 0
			FieldState.beaten = {}
			FieldState.tools = []
			FieldState.respawn_room = ""
			ArtsBook.reset_prologue()
			PrologueSave.play_time = 5.0
			FieldScene.music_hold = ""
			f.leader.place(Vector3(-1.0, 0, 1.0), 0.0)
			# ...then Load: the Quick Save.
			f.pause_menu.open_load()
			check(f.pause_menu.in_load and f.pause_menu.items().size() == 5 and String(f.pause_menu.items()[0]) == "Slot 1: empty", "Load lists the three slots and the Quick Save (%s)" % [f.pause_menu.items()])
			f.pause_menu.index = 0
			f.pause_menu._select()
			check(f.pause_menu.message.contains("Nothing"), "an empty slot doesn't load")
			f.pause_menu.index = 3
			f.pause_menu._select()
			f = null
			next()
		2:
			var nf: FieldScene = find(FieldScene)
			if nf == null or t < 0.8 or nf.changing: return false
			f = nf
			check(FieldState.flag("compound_sort_solved") and FieldState.hp == [12, -1, 30] and FieldState.pouch == {"Potion": 1, "Ether": 0, "Revive": 2},
				"loaded: the flags, everyone's HP and the pouch are back (%s, %s)" % [FieldState.hp, FieldState.pouch])
			check(FieldState.experience == 140 and FieldState.beaten.has("res://x.tscn:Sentry") and FieldState.tools == ["marble_bag"]
				and FieldState.respawn_room.ends_with("compound_terminal.tscn"), "experience, enemies beaten, the tools and where a lost fight goes are back")
			ArtsBook.book = "prologue."
			check(ArtsBook.known("knight", "Double Slash"), "the Prologue's Arts book is back")
			ArtsBook.book = ""
			check(absf(PrologueSave.play_time - 3725.0) < 2.0 and FieldScene.music_hold == "panic", "the play time and the scene's music are back (%.0f s)" % PrologueSave.play_time)
			check(f.room_path.ends_with("compound_terminal.tscn") and f.leader.global_position.distance_to(spot) < 0.2 and absf(wrapf(f.leader.facing - face, -PI, PI)) < 0.1,
				"a Quick Save loads exactly where the leader stood (%s)" % f.leader.global_position)
			# A terminal save, in slot 2.
			picks = [1]
			f._talk_to(talkable("Use"))
			next()
		3:
			if f.in_scene and t < 20.0: return false
			var i := PrologueSave.info("2")
			check(not i.is_empty() and i["kind"] == "terminal" and f.room.get_node("Decor").screen.text.contains("SESSION STORED.\nSLOT 2."), "the terminal saves in the slot picked (slot 2)")
			check(not PrologueSave.exists("1") and not PrologueSave.exists("3"), "and only there")
			# Again in slot 2: it asks first; "Pick another", then don't save.
			picks = [1, 1, 3]
			f.leader.place(Vector3(1.3, 0, -0.6), 2.0)
			f._talk_to(talkable("Use"))
			next()
		4:
			if f.in_scene and t < 20.0: return false
			check(saw_confirm, "a slot in use asks before it's saved over")
			check(f.room.get_node("Decor").screen.text.contains("NOT STORED"), "and not saving is fine (NOT STORED)")
			# The title screen offers Load Game; the Boss Rush save is untouched.
			var title: Control = (load("res://scenes/ui/title_menu.tscn") as PackedScene).instantiate()
			check(title.call("_main_items").has("Load Game"), "the title screen offers Load Game")
			title.free()
			PrologueSave.folder = "user://test_none_"
			var title2: Control = (load("res://scenes/ui/title_menu.tscn") as PackedScene).instantiate()
			check(not title2.call("_main_items").has("Load Game"), "...and not when there's no save")
			title2.free()
			PrologueSave.folder = "user://test_"
			check(PrologueSave.path("2").begins_with("user://test_") and SaveGame.PATH != PrologueSave.path("2"), "the Prologue's saves are their own files, apart from the Boss Rush's")
			# Load slot 2: back at the terminal.
			f.leader.place(Vector3(-1.0, 0, 1.0), 0.0)
			PrologueSave.load_game(self, "2")
			f = null
			next()
		5:
			var nf: FieldScene = find(FieldScene)
			if nf == null or t < 0.8 or nf.changing: return false
			f = nf
			var entry: Node3D = f.room.entry("from_storage")
			check(f.room_path.ends_with("compound_terminal.tscn") and f.leader.global_position.distance_to(entry.global_position) < 0.3,
				"a terminal save loads at the terminal room's way in (%s)" % f.leader.global_position)
			return _done()
	return false

func _done() -> bool:
	for slot in PrologueSave.SLOTS + [PrologueSave.QUICK]:
		PrologueSave.delete(slot)
	print("FAILS: %d" % fails)
	quit()
	return true
