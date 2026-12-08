extends SceneTree
# Title screen: New Game opens a page saying the Prologue is a short story
# set piece (Boss Rush and Round Select are for testing fights); Back
# returns to the main list on New Game; Start the Prologue plays the opening
# cutscene, and skipping it (hold Esc) opens the field.
var m
var t := 0.0
var step := 0
var fails := 0
var held := 0.0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	m = load("res://scenes/ui/title_menu.tscn").instantiate()
	root.add_child(m)
func find_intro():
	for c in root.get_children():
		if c is IntroCutscene: return c
	return null
func _process(d) -> bool:
	t += d
	if t < 0.3: return false
	t = 0.0
	match step:
		0:
			var items: Array = m._main_items()
			check(items.has("New Game") and items.find("New Game") < items.find("Boss Rush"), "New Game is on the title screen, above Boss Rush: %s" % [items])
			check(items.has("Tutorial") and items.has("Round Select"), "Boss Rush, Tutorial and Round Select stay")
			check(m._main_note("New Game") != "", "New Game has a note: %s" % m._main_note("New Game"))
			m.index = items.find("New Game")
			m._select()
			check(m.page == m.Page.NEW_GAME, "choosing it opens its page first")
			# The chapter list only with Debug on (Options; off by default).
			var debug_was := Settings.debug()
			Settings.set_debug(false)
			check(m._items() == [m.START_PROLOGUE, m.BACK_ROW], "Debug off: the page offers %s" % [m._items()])
			Settings.set_debug(true)
			check(m._items() == [m.START_PROLOGUE, m.CHAPTERS_ROW, m.BACK_ROW], "Debug on: the chapters too")
			var rows := Settings.option_rows()
			check(rows[Settings.debug_row()] == "Debug: On" and Settings.debug_row() == rows.size() - 1, "Debug is the last Options row")
			Settings.change_option(Settings.debug_row())
			check(not Settings.debug() and m._items().size() == 2, "and its row switches it off again")
			Settings.set_debug(debug_was)
			var lines := " ".join(m.NEW_GAME_LINES)
			check("story" in lines and "Boss Rush" in lines and "Round Select" in lines, "it warns it's a story, and points at Boss Rush / Round Select")
			m.index = m._items().find(m.BACK_ROW)
			m._select()
			check(m.page == m.Page.MAIN and m._main_items()[m.index] == "New Game", "Back returns to the list, on New Game")
			m._select()
			m.index = 0
			m._select()
		1:
			check(find_intro() != null, "Start the Prologue plays the opening cutscene")
			Input.action_press("menu")
		2:
			held += 0.3
			if held < 1.8 and find_intro() != null: return false
			Input.action_release("menu")
		3:
			var field = null
			for c in root.get_children():
				if c is FieldScene: field = c
			check(field != null, "skipping it (hold Esc) opens the field")
			check(field != null and field.room != null and field.room.name == "Outskirts", "in the Prologue's first room, the camp")
			print("FAILS: ", fails)
			quit()
			return true
	step += 1
	return false
