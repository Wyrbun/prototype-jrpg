extends SceneTree
# The Options menu: the screen filter (Normal / Light / Off) and the play
# settings, on the title screen and in the pause menu (Esc). The filter
# applies at once and is remembered. SHOTS=folder saves the three looks.
var a
var t := 0.0
var step := 0
var fails := 0
var before := ""
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	before = Settings.screen_filter()
	Settings.set_screen_filter("normal")
	BattleArena._round_index = 1
	BattleArena.chosen_for_round = 1
	a = load("res://scenes/battle/battle_arena.tscn").instantiate()
	root.add_child(a)
func shot(n):
	if OS.get_environment("SHOTS") != "":
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS") + "/filter_%s.png" % n)
func _process(d):
	t += d
	if t < 1.0 + step * 0.4: return false
	var pm: PauseMenu = a.pause_menu
	match step:
		0:
			for c in a.combatants: c.hold = true
			check(a.retro_screen.visible, "Normal: the filter is on")
			check(Figure._materials.values()[0].get_shader_parameter("snap_lines") == 320.0, "Normal: the full wobble")
			shot("normal")
			pm.open()
			check(pm.items() == ["Resume", "Command List", "Options", "Restart fight", "Quit to title"], "pause menu: settings and keys all under Options")
			pm.index = pm.items().find("Options")
			pm._select()
			# Sub-menus (Thiago, 7 Dec).
			check(pm.in_options and pm.items() == ["Display", "Sound", "Camera", "Battle", "Change Keys", "Debug: Off", "Back"], "Options: Display, Sound, Camera, Battle, Change Keys, Debug, Back (%s)" % [pm.items()])
			pm.index = 0
			pm._select()
			check(pm.group == 0 and pm.items()[0] == "Screen filter: Normal" and pm.items().back() == "Back", "Display: the filter first")
			pm.index = 0
			pm._select()
			check(Settings.screen_filter() == "light" and pm.items()[0] == "Screen filter: Light", "it changes to Light")
			pm.group = -1
			pm.index = 1
			pm._select()
			check(pm.group == 1 and pm.items()[0].begins_with("Master volume") and pm.items().size() == 4, "Sound: the three volumes")
			pm.group = 2
			check(pm.items()[0].begins_with("Camera speed") and pm.items()[2].begins_with("Invert camera"), "Camera: speed, mouse, invert")
			pm.group = 3
			check(pm.items()[0].begins_with("Command timing") and pm.items()[1].begins_with("Party AI") and pm.items()[2].begins_with("Move details"), "Battle: timing, Party AI, move details")
			pm.index = pm.items().size() - 1
			pm._select()
			check(pm.group == -1 and pm.items()[pm.index] == "Battle", "Back: to Options, on Battle")
			pm.index = pm.items().find("Change Keys")
			pm._select()
			check(pm.in_keys, "Change Keys from Options")
			pm._leave_options()
			check(not pm.in_keys and pm.in_options and pm.items()[pm.index] == "Change Keys", "Back: to Options, on Change Keys")
			pm._leave_settings()
			# Quit to title asks first (Thiago, 7 Dec).
			var quits := [0]
			pm.quit_requested.connect(func(): quits[0] += 1, CONNECT_ONE_SHOT)
			pm.index = pm.items().find("Quit to title")
			pm._select()
			check(quits[0] == 0 and pm.visible and pm.quit_armed and pm.message == PauseMenu.QUIT_ASK, "Quit to title, once: it asks")
			pm.index = 0
			pm._disarm()
			check(not pm.quit_armed and pm.message == "", "moving off it takes it back")
			pm.close()
			pm.open()
			check(not pm.quit_armed, "and it's never armed when the menu opens")
		1:
			var mat: ShaderMaterial = a.retro_screen.material
			check(a.retro_screen.visible and mat.get_shader_parameter("smooth_pixels") == true and mat.get_shader_parameter("lines") == 540.0, "Light: finer, smooth pixels, at once")
			check(Figure._materials.values()[0].get_shader_parameter("snap_lines") == 720.0, "Light: a gentle wobble")
			shot("light")
			pm.open(); pm.index = 2; pm._select(); pm.index = 0; pm._select(); pm.index = 0; pm._select()
			check(Settings.screen_filter() == "off", "then Off")
			pm.index = pm.items().size() - 1
			pm._select()
			pm.index = pm.items().size() - 1
			pm._select()
			check(not pm.in_options and pm.items()[pm.index] == "Options", "Back, Back: to the pause menu, on Options")
			pm.close()
		2:
			check(not a.retro_screen.visible, "Off: no filter")
			check(Figure._materials.values()[0].get_shader_parameter("snap_lines") == 0.0, "Off: no wobble")
			shot("off")
			var f := ConfigFile.new()
			f.load(Settings.PATH)
			check(f.get_value("video", "screen_filter", "") == "off", "remembered in settings.cfg")
			# the title screen's Options page
			var m = load("res://scenes/ui/title_menu.tscn").instantiate()
			root.add_child(m)
			check(m._main_items().has("Options"), "the title menu has Options")
			m.index = m._main_items().find("Options")
			m._select()
			check(m.page == m.Page.OPTIONS and m._items() == ["Display", "Sound", "Camera", "Battle", "Controls", "Debug: Off", "Back"], "title Options: the same sub-menus, Controls for the keys (%s)" % [m._items()])
			check(not m._main_items().has("Controls") and not m._main_items().has("Change Keys"), "Controls and Change Keys are off the title list now")
			m.index = 0
			m._select()
			check(m.page == m.Page.OPTION_GROUP and m._items()[0] == "Screen filter: Off", "Display")
			m.index = 0
			m._select()
			check(Settings.screen_filter() == "normal", "Off -> Normal from the title screen")
			m._back()
			check(m.page == m.Page.OPTIONS and m.index == 0, "Back: to Options, on Display")
			m.index = m._items().find("Controls")
			m._select()
			check(m.page == m.Page.OPT_CONTROLS and m._items() == ["Show the controls", "Change Keys", "Back"], "Controls: the key table, Change Keys")
			m.index = 1
			m._select()
			check(m.page == m.Page.KEYS, "Change Keys opens")
			m._back()
			check(m.page == m.Page.OPT_CONTROLS and m.index == 1, "Back: to Controls, on Change Keys")
			m.index = 0
			m._select()
			check(m.page == m.Page.CONTROLS, "the key table opens")
			m._back(); m._back()
			check(m.page == m.Page.OPTIONS and m._items()[m.index] == "Controls", "Back, Back: to Options, on Controls")
			m.index = m._items().size() - 1
			m._select()
			check(m.page == m.Page.MAIN and m._main_items()[m.index] == "Options", "Back: to the title menu, on Options")
			m.queue_free()
			# Every description fits the menu's rows at the usual size.
			var font := ThemeDB.fallback_font
			var too_long := []
			for row in Settings.option_rows().size():
				var note := Settings.option_note(row)
				if font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 560.0 - 32.0 - 52.0:
					too_long.append(note)
			check(too_long.is_empty(), "every option's description fits its row (too long: %s)" % [too_long])
			check(Settings.fit_size(font, "x".repeat(200), 300.0) == 10 and Settings.fit_size(font, "short", 300.0) == 14, "a longer one would shrink to fit")
			Settings.set_screen_filter(before)
			print("FAILS: %d" % fails)
			quit()
			return true
	step += 1
	return false
