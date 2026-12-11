extends SceneTree
## The Royal Guard Base (Thiago, 9 Dec): through the town's east gate. The
## yard (the Captain at the command post, Sergeant Brask at the Training
## Grounds going over the fighting on request, recruits drilling, off-duty
## Guards) and the barracks inside (Wyr's squad, the pair from the road
## ambush; Wyr's own bunk heals HP for free, no save).

const TOWN := "res://scenes/field/rooms/geldast_town.tscn"
const BASE := "res://scenes/field/rooms/guard_base.tscn"
const BARRACKS := "res://scenes/field/rooms/guard_barracks.tscn"
var fails := 0
var f: FieldScene = null
var lines: Array = []


func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1


func _initialize():
	_run.call_deferred()


func said_by(who: String, part: String) -> bool:
	return lines.any(func(l): return l[0] == who and String(l[1]).contains(part))


func _talk(c: Node, picks: Array = []) -> void:
	var done := [false]
	(func():
		await f._talk_to(c)
		done[0] = true).call()
	for k in 3000:
		await process_frame
		if f.talk_ui.text != "" and (lines.is_empty() or lines.back()[1] != f.talk_ui.text):
			lines.append([f.talk_ui.speaker, f.talk_ui.text])
		if not f.talk_ui.options.is_empty():
			f.talk_ui.pick(int(picks.pop_front()) if not picks.is_empty() else f.talk_ui.options.size() - 1)
		elif f.talk_ui.waiting:
			f.talk_ui.advance()
		if done[0]:
			return


func _door(room: Node, name: String) -> FieldDoor:
	return room.get_node_or_null("Doors/" + name) as FieldDoor


func _run() -> void:
	# The doors: town <-> yard <-> barracks, every entry where it's meant.
	var town: Node = load(TOWN).instantiate()
	var base: Node = load(BASE).instantiate()
	var bar: Node = load(BARRACKS).instantiate()
	var d1 := _door(town, "Door_base")
	var d2 := _door(base, "Door_town")
	var d3 := _door(base, "Door_barracks")
	var d4 := _door(bar, "Door_yard")
	check(d1 and d1.to_room == BASE and base.has_node("Entries/" + d1.to_entry), "the town's east gate leads to the base")
	check(d2 and d2.to_room == TOWN and town.has_node("Entries/" + d2.to_entry), "and back")
	check(d3 and d3.to_room == BARRACKS and bar.has_node("Entries/" + d3.to_entry), "the yard's door into the barracks")
	check(d4 and d4.to_room == BASE and base.has_node("Entries/" + d4.to_entry), "and out")
	for n in [town, base, bar]:
		n.free()
	PrologueChapters.start(self, PrologueChapters.names().find("Geldast: the Castle Town"))
	for fl in ["geldast_arrival", "geldast_audience", "geldast_goodbye", "journal"]:
		FieldState.set_flag(fl)
	for k in 90:
		await process_frame
	for c in root.get_children():
		if c is FieldScene:
			f = c
	f._load_room(BASE, "from_town")
	for k in 30:
		await process_frame
	var yard := f.room.get_node("Decor") as GuardBaseDecor
	check(yard != null, "the yard loads")
	# The Captain: two lines the first time, one after.
	await _talk(yard.people["captain"])
	check(said_by("Captain", "Keeper now") and said_by("Captain", "The pair from the road are in the barracks"), "the Captain, the first time")
	await _talk(yard.people["captain"])
	check(said_by("Captain", "won't walk themselves"), "the Captain, after")
	# Brask: the greeting, two topics, then done.
	await _talk(yard.people["brask"], [0, 5, GuardBaseDecor.TIPS.size()])
	check(said_by("Sergeant Brask", "Still in one piece"), "Brask's greeting")
	check(yard.heard == ["The timeline", "Parry and Defend"], "two topics gone over (%s)" % [yard.heard])
	check(said_by("Sergeant Brask", "timeline") and said_by("Sergeant Brask", "ring shrinks onto you"), "their words")
	check(not lines.any(func(l): return String(l[1]).contains("{")), "the keys named, not {tokens}")
	check(said_by("Sergeant Brask", "keep your guard up"), "and off with you")
	check(GuardBaseDecor.TIPS.size() == 8, "eight topics")
	await _talk(yard.people["brask"], [GuardBaseDecor.TIPS.size()])
	check(lines.filter(func(l): return String(l[1]).contains("Still in one piece")).size() == 1, "the greeting only once")
	for k in ["offduty0", "offduty1", "offduty2", "sentry"]:
		await _talk(yard.people[k])
	check(lines.filter(func(l): return l[0] in ["Guard", "Sentry"]).size() >= 4, "the off-duty Guards and the sentry talk")
	var drilling := 0
	for k in yard.people:
		if String(k).begins_with("recruit") and (yard.people[k] as Node).has_meta("busy"):
			drilling += 1
	check(drilling == 6, "recruits drilling (%d)" % drilling)
	# The barracks.
	f._load_room(BARRACKS, "from_yard")
	for k in 30:
		await process_frame
	var bk := f.room.get_node("Decor") as BarracksDecor
	check(bk.corin.has_meta("seated") and bk.dace.has_meta("seated"), "the squad sat at their cards")
	await _talk(bk.corin)
	await _talk(bk.dace)
	check(said_by("Ciran", "met the King") and said_by("Ciran", "who jumped us"), "Ciran, on the road")
	check(said_by("Dace", "wasn't deep") and said_by("Aurora", "much better company"), "Dace, and Aurora on him")
	await _talk(bk.dace)
	check(said_by("Dace", "win creatively"), "Dace, again")
	# The bunk: free, HP only.
	FieldState.hp[0] = 4
	var marks := FieldState.marks
	FieldState.pouch[Items.POTION] = 0
	await _talk(bk.bunk, [1])
	check(int(FieldState.hp[0]) == 4 and not bk.rested, "\"Not now\": nothing")
	await _talk(bk.bunk, [0])
	check(bk.rested and int(FieldState.hp[0]) == -1, "rested: HP healed")
	check(FieldState.marks == marks and int(FieldState.pouch[Items.POTION]) == 0, "free, and the pouch isn't refilled (the Inn's)")
	check(said_by("Aurora", "talk in your sleep"), "Aurora, the first time")
	check(not bk.bunk.has_meta("save_terminal"), "no saving in the bunk")
	print("FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)
