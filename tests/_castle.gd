extends SceneTree
## Geldast Castle, part 2 (Thiago, 9 Dec): the throne room and the
## audience. The town's north gate leads up; the audience plays once: the
## court, the Academy's machine (Aurora's lines typed on its green screen,
## not in a balloon), the vault (the core off the bracer, she goes quiet;
## back on), the split, the King makes Wyr her keeper, the purse (400 Marks),
## the transport promised. After it the town is open, and coming back to
## the throne room doesn't play it again. The new species build.

const CASTLE := "res://scenes/field/rooms/castle_throne.tscn"
const TOWN := "res://scenes/field/rooms/geldast_town.tscn"
var fails := 0
var f: FieldScene = null
var lines: Array = []
var screen_shown: Array = []
var screen_in_ui := false


func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1


func _initialize():
	_run.call_deferred()


func said_by(who: String, part: String) -> bool:
	return lines.any(func(l): return l[0] == who and String(l[1]).contains(part))


func decor() -> Node:
	return f.room.get_node_or_null("Decor") if f and f.room else null


func _step(done: Callable, limit: float) -> bool:
	var t := 0.0
	while t < limit:
		await process_frame
		t += 1.0 / 60.0
		if f == null:
			for c in root.get_children():
				if c is FieldScene:
					f = c
			continue
		if f.talk_ui.text != "" and (lines.is_empty() or lines.back()[1] != f.talk_ui.text):
			lines.append([f.talk_ui.speaker, f.talk_ui.text])
		if f.talk_ui.waiting:
			if f.talk_ui.speaker == "Screen":
				var d := decor() as CastleDecor
				if d and d.screen_label:
					screen_shown.append(d.screen_label.text.replace(" ", " ").replace("\n", " "))
				if not f.talk_ui.off_screen:
					screen_in_ui = true
			f.talk_ui.advance()
		if done.call():
			return true
	return false


func _run() -> void:
	# The species first (King Aldric the lion, Queen Isolde the snow
	# leopard, Tobin the armadillo, Mirelle the fennec).
	for sp in Npc.NAMED_SPECIES:
		check(Npc.COATS.has(sp), "%s has its coat colours" % sp)
	var town: Node = load(TOWN).instantiate()
	var door := town.get_node_or_null("Doors/Door_castle") as FieldDoor
	check(door != null and door.to_room == CASTLE and door.to_entry == "from_town", "the town's north gate leads up to the Castle")
	town.free()
	PrologueChapters.start(self, PrologueChapters.names().find("Geldast: the Castle Town"))
	FieldState.set_flag("geldast_arrival")
	await _step(func(): return f != null and decor() != null and decor().field != null, 20.0)
	var marks_before: int = FieldState.marks
	var potions_before := int(FieldState.pouch.get(Items.POTION, 0))
	check(not Journal.owned(), "no Journal before the goodbye")
	f._load_room(CASTLE, "from_town")
	var ok: bool = await _step(func(): return decor() is CastleDecor and FieldState.flag("geldast_goodbye") and not (decor() as CastleDecor).busy and not f.in_scene, 400.0)
	check(ok, "the audience and the goodbye play through")
	var d := decor() as CastleDecor
	# 1. Presented.
	check(said_by("Captain", "The soldier from the coal mines"), "the Captain presents Wyr")
	check(said_by("King Aldric", "You're not on trial"), "the King")
	check(said_by("Queen Isolde", "that would be the bracer"), "the Queen")
	check(said_by("Wyr", "There was a door under the mine"), "Wyr tells it short")
	check(said_by("Aurora", "Short, and true"), "Aurora, to Wyr")
	# 2. The machine; Aurora typed on its screen.
	check(said_by("Albert", "Built last night") and said_by("Merlowe", "still warm"), "Albert and Merlowe wheel the machine in")
	check(said_by("Screen", "HELLO."), "the screen says hello")
	check(not screen_in_ui, "the screen's lines aren't drawn in the dialogue box")
	check(screen_shown.any(func(t): return t.contains("HELLO.")), "the words are typed on the machine's screen (%s)" % [screen_shown.slice(0, 1)])
	check(screen_shown.any(func(t): return t.contains("YOUR MACHINE IS VERY") and t.contains("BRAVE.")), "a long line wraps on the screen")
	check(said_by("Merlowe", "compliment it"), "Merlowe: did she compliment it?")
	check(not lines.any(func(l): return String(l[1]).begins_with("(")), "no narration lines in the box (Thiago: cut)")
	# 3, 4. Aurora speaks; the vault.
	check(said_by("Screen", "MY NAME IS AURORA"), "Aurora answers the King")
	check(said_by("Queen Isolde", "For the vault"), "the Queen orders the core taken off")
	check(d.core_was_off, "the core came off the bracer")
	check(said_by("Screen", "WYR, I CAN'T SE"), "the screen stops mid-word")
	check(said_by("Screen", "THERE YOU ARE."), "back on: there you are")
	var bracer := f.leader.figure.find_child("AuroraBracer", true, false) as Node3D
	var core_seen := false
	if bracer:
		for c in bracer.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).mesh is CylinderMesh:
				core_seen = (c as Node3D).visible
	check(core_seen, "the core is back on Wyr's bracer")
	check(said_by("Aurora", "Please don't do that again"), "Aurora: don't do that again")
	# 5, 6. The split, the decision, the purse, the transport.
	check(said_by("Screen", "TAKE ME WITH YOU"), "Aurora asks Wyr to take her")
	check(said_by("King Aldric", "you are her keeper"), "the King makes Wyr her keeper")
	check(said_by("Queen Isolde", "Closely"), "the Queen will be reading")
	check(d.paid and FieldState.marks == marks_before + CastleDecor.PURSE, "the purse: %d Marks (had %d, now %d)" % [CastleDecor.PURSE, marks_before, FieldState.marks])
	check(lines.any(func(l): return String(l[1]).contains("Received 400 Marks")), "\"Received 400 Marks.\"")
	check(said_by("King Aldric", "the Kingdom will send it to you"), "a transport promised")
	check(said_by("Aurora", "I liked the treads"), "Aurora on the treads")
	check(said_by("Aurora", "We have somewhere to go"), "the last line")
	check(not lines.any(func(l): return String(l[1]).contains("Pandora")), "nothing about Pandora")
	check(not lines.any(func(l): return l[0] == "Wyr" and String(l[1]).contains(" his ")), "no \"his\" for Wyr")
	# The goodbye at the Academy's door (Thiago, 9 Dec: right after).
	check(said_by("Merlowe", "Did the Queen frighten you?") and said_by("Wyr", "A little."), "the goodbye: did the Queen frighten you?")
	check(said_by("Albert", "I've ruled the pages for you"), "Albert gives the notebook")
	check(Journal.owned() and lines.any(func(l): return String(l[1]).contains("Received the Journal")), "\"Received the Journal.\"")
	check(FieldState.flag("pouch_voucher") and int(FieldState.pouch.get(Items.POTION, 0)) == int(FieldState.START_POUCH[Items.POTION]),
		"Merlowe's Item Shop Voucher")
	check(said_by("Merlowe", "That's the whole request"), "come back, Wyr")
	check(said_by("Aurora", "I'll miss them"), "Aurora: I'll miss them")
	check(FieldState.flag("geldast_goodbye"), "the goodbye's flagged")
	check(absf((d.get_node("AcademyDoor/Leaf") as Node3D).rotation_degrees.y) < 1.0, "the Academy's door shut behind them")
	check(d.captain == null and d.cart == null and d.albert == null and d.merlowe == null, "the Captain, the scholars and the machine are gone after")
	check(d.king.is_in_group("talkable") and d.queen.is_in_group("talkable"), "the King and Queen talk after")
	check(d.king.has_meta("seated") and d.queen.has_meta("seated"), "the King and Queen sit on their thrones")
	var out := f.room.get_node_or_null("Doors/Door_town") as FieldDoor
	check(out != null and out.to_room == TOWN, "the way back down to the town")
	# Again: not replayed.
	var n := lines.size()
	f._load_room(CASTLE, "from_town")
	await _step(func(): return false, 3.0)
	check(not f.in_scene and lines.size() == n, "the audience doesn't play again")
	print("FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)
