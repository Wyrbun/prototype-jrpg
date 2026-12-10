extends SceneTree
## Geldast Castle Town, part 1 (Thiago, 9 Dec): the town, the arrival (the
## transport, the four step down, Aurora on the town and the tower, the
## Captain sends them north), the town closed to Wyr before the audience
## (only the main street; the keepers quiet; the three wait at the north
## gate); and, once the audience is done, the town open (the street walls
## gone, the keepers talk, Warden Osk's three talks and Aurora's line).

const ROOM := "res://scenes/field/rooms/geldast_town.tscn"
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


## Steps frames, collecting and advancing lines, till `done` or `limit` s.
func _step(done: Callable, limit: float) -> bool:
	var t := 0.0
	while t < limit:
		await process_frame
		t += 1.0 / 60.0
		f = null
		for c in root.get_children():
			if c is FieldScene:
				f = c
		if f == null or f.talk_ui == null:
			continue
		if f.talk_ui.text != "" and (lines.is_empty() or lines.back()[1] != f.talk_ui.text):
			lines.append([f.talk_ui.speaker, f.talk_ui.text])
		if f.talk_ui.waiting:
			f.talk_ui.advance()
		if done.call():
			return true
	return false


func decor() -> GeldastDecor:
	return f.room.get_node("Decor") as GeldastDecor if f and f.room and f.room.has_node("Decor") else null


func _run() -> void:
	var ch := PrologueChapters.names().find("Geldast: the Castle Town")
	check(ch >= 0, "the Geldast chapter's in the list")
	PrologueChapters.start(self, ch)
	var at_gate := func() -> bool:
		var d := decor()
		if d == null or d.busy or f.in_scene or d.captain == null:
			return false
		for k in 3:
			var c: Combatant = [d.albert, d.merlowe, d.captain][k]
			if c.position.distance_to(GeldastDecor.AT_THE_GATE[k]) > 0.3:
				return false
		return true
	var ok: bool = await _step(at_gate, 120.0)
	check(ok, "the arrival plays out and the three reach the north gate")
	var d := decor()
	check(FieldState.flag("geldast_arrival"), "the arrival's flagged (it plays once)")
	check(FieldState.party.size() == 1, "Wyr alone")
	check(said_by("Albert", "Mind the step"), "Albert: home, mind the step")
	check(said_by("Aurora", "built from our things"), "Aurora sees what the town's made of")
	check(said_by("Wyr", "Every kingdom did"), "Wyr on the kingdoms")
	check(said_by("Merlowe", "Look up"), "Merlowe: look up (the tower)")
	check(said_by("Aurora", "half in the ground"), "Aurora on the tower")
	check(said_by("Captain", "Don't wander"), "the Captain sends them north")
	check(d.bus != null and d.bus.position.distance_to(GeldastDecor.STOP + Vector3(0, 0.1, 0)) < 0.2, "the transport stopped inside the south gate")
	check(f.leader.global_position.distance_to(GeldastDecor.WYR_DOWN) < 1.0, "Wyr stepped down by the transport")
	# Before the audience: the street only.
	check(d.corridor.size() == 2, "street walls up before the audience")
	for k in ["hedda", "tobin", "mirelle", "pell", "osk"]:
		check(not (d.people[k] as Node).is_in_group("talkable"), "%s is out of reach before the audience" % k)
	for c in [d.captain, d.albert, d.merlowe]:
		check(c.is_in_group("talkable"), "%s waits at the gate to talk" % c.name)
		check(c.is_visible_in_tree() and float(c.get_meta("fade", 1.0)) > 0.99, "%s is seen (faded in, not left hidden)" % c.name)
	check(d.people["gate_n_w"].is_in_group("talkable"), "the north gate's guard talks")
	# Walk Wyr west at the plaza: stopped by the street wall.
	f.leader.global_position = Vector3(0, 0.1, 6.0)
	var walker := f.leader
	var start := walker.global_position
	for k in 90:
		walker.velocity = Vector3(-4.0, 0, 0)
		walker.move_and_slide()
		await physics_frame
	check(walker.global_position.x > -3.8, "the street wall stops Wyr heading for the shops (x %.2f)" % walker.global_position.x)
	# After the audience: back in, the town open.
	FieldState.set_flag("geldast_audience")
	var old_id := d.get_instance_id()
	f._load_room(ROOM, "from_castle")
	ok = await _step(func(): return decor() != null and decor().get_instance_id() != old_id and decor().field != null, 20.0)
	check(ok, "the town loads again")
	d = decor()
	await _step(func(): return false, 0.5)
	check(d.corridor.is_empty(), "no street walls after the audience")
	check(d.captain == null, "the three aren't at the gate once the audience is done")
	for k in ["hedda", "tobin", "mirelle", "pell", "osk"]:
		check((d.people[k] as Node).is_in_group("talkable"), "%s talks after the audience" % k)
	# Each keeper's line, and Osk three times.
	for k in ["hedda", "tobin", "mirelle", "pell"]:
		await _talk(d.people[k])
	check(said_by("Tobin", "can't sell you mine"), "Tobin's line")
	for k in ["hedda", "tobin", "mirelle", "pell"]:
		var c: Node3D = d.people[k]
		var ahead := -c.global_transform.basis.z
		check(ahead.x * -signf(c.global_position.x) > 0.9, "%s faces the street" % k)
	check(String(d.people["tobin"].get_meta("look")["species"]) == "armadillo" and String(d.people["mirelle"].get_meta("look")["species"]) == "fennec", "Tobin's an armadillo, Mirelle a fennec")
	check(said_by("Hedda", "Guard-taught"), "Hedda's line")
	check(said_by("Mirelle", "That's the charm"), "Mirelle's line")
	check(said_by("Pell", "Name in the book"), "Pell's line")
	for k in 3:
		await _talk(d.people["osk"])
	check(said_by("Warden Osk", "Harbor's closed"), "Osk, first: closed")
	check(said_by("Warden Osk", "nobody on it"), "Osk, again: the empty boat")
	check(said_by("Warden Osk", "didn't hear that from me"), "Osk, once more: the slip")
	check(said_by("Aurora", "Lights under the sea"), "Aurora after the slip")
	check(FieldState.flag("osk_slipped"), "the slip's flagged (once)")
	var before := lines.size()
	await _talk(d.people["osk"])
	check(said_by("Warden Osk", "Probably"), "Osk after the slip: still closed")
	check(not lines.slice(before).any(func(l): return String(l[1]).contains("Hold full")), "the slip isn't repeated")
	print("FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)


func _talk(c: Node) -> void:
	var cb: Callable = c.get_meta("on_talk")
	var running := [true]
	(func():
		await cb.call(f)
		running[0] = false).call()
	await _step(func():
		# (A keeper's line opens the shop since part 4: leave it.)
		var d := decor()
		if d and d.shop_window and d.shop_window.visible:
			d.shop_window.close()
		return not running[0], 30.0)
