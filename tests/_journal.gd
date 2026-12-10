extends SceneTree
## The Journal (Thiago, 9 Dec): Albert's notebook, a page in the field
## menu once Wyr has it. Three tabs: Goals (from the story flags), Reports
## for the Queen (one per ruin, in Wyr's words) and the story so far
## (Albert's notes, one per chapter reached).

var fails := 0


func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1


func _initialize():
	_run.call_deferred()


func _run() -> void:
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	check(Journal.TABS == ["Goals", "Reports", "Story so far"], "three tabs")
	check(not Journal.owned(), "a new game: no Journal")
	check(Journal.entries(1).is_empty() and Journal.entries(2).is_empty(), "nothing in it yet")
	# Notes come as the chapters are reached.
	FieldState.set_flag("camp_arrival")
	check(Journal.entries(2).size() == 1 and String(Journal.entries(2)[0][0]) == "The coal mines", "the first note: the coal mines")
	for f in ["hunters_left", "compound_stairs_seen", "compound_fell", "aurora", "reunion", "prologue_morning"]:
		FieldState.set_flag(f)
	check(Journal.entries(2).size() == 7, "a note a chapter (%d)" % Journal.entries(2).size())
	check(String(Journal.goals()[0][0]) == "To the Castle", "before the audience: to the Castle")
	FieldState.set_flag("geldast_audience")
	check(Journal.entries(2).size() == 8 and String(Journal.entries(2).back()[0]) == "Geldast", "the audience: Albert's last note")
	check(Journal.entries(1).size() == 1 and String(Journal.entries(1)[0][0]) == "The Coal Mines of Geldast", "the first report: the coal mines")
	check(String(Journal.goals()[0][0]) == "South, to the Fields", "after: south, to the Fields")
	check(Journal.goals().any(func(g): return String(g[1]).contains("Pell")), "the shops and the Inn in the goals")
	# Words: Wyr is always "they"; nothing about Pandora.
	var all: Array = []
	for t in 3:
		all += Journal.entries(t)
	check(not all.any(func(e): return String(e[1]).contains("Pandora")), "nothing about Pandora")
	check(not all.any(func(e): return String(e[1]).contains("Wyr's he") or String(e[1]).contains(" his arm") or String(e[1]).contains("Wyr, he")), "no \"he\" for Wyr")
	# The menu: the row only once owned; the page's tabs and entries.
	var m := FieldMenu.new()
	root.add_child(m)
	check(not m.rows().has("Journal"), "no Journal row before the goodbye")
	FieldState.set_flag(Journal.FLAG)
	check(m.rows().has("Journal") and m.rows().find("Journal") == m.rows().find("Status") + 1, "the Journal row, under Status")
	check(m.note("Journal").contains("Albert's notebook"), "its line under the list")
	m.visible = true
	m.choose("Journal")
	check(m.mode == "journal" and m.journal_tab == 0, "opens on Goals")
	_key(m, "move_right")
	check(m.journal_tab == 1, "right: Reports")
	_key(m, "move_right")
	_key(m, "move_back")
	check(m.journal_tab == 2 and m.journal_index == 1, "right, down: the story so far, the second note")
	_key(m, "move_right")
	check(m.journal_tab == 0 and m.journal_index == 0, "round to Goals again, back to the top")
	_key(m, "cancel")
	check(m.mode == "list", "back: the list")
	m.queue_free()
	print("FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)


func _key(m: FieldMenu, action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	m._unhandled_input(e)
