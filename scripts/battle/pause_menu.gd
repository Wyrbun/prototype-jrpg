class_name PauseMenu
extends Control
## Esc during a fight: the whole fight freezes and this menu opens.
## Resume (or Esc / K again), Command List, Options (sub-menus: Display,
## Sound, Camera, Battle, then Change Keys and Debug; the same as on the
## title screen), Restart fight, or Quit to title. Pressing Esc
## by accident can't throw a fight away any more: quitting has to be chosen.
## (Boss Rush progress saves itself at the start of every fight.)
##
## On the field (field_mode) it's the field menu's Options page (Quick
## Save and Quit to title are on the field menu itself since 7 Dec) and
## its Load page (the three slots and the Quick Save). Backing out goes
## back to the field menu (backed_out).

signal restart_requested
signal quit_requested
## An option changed (the fight re-applies the screen filter).
signal options_changed
## field_mode: backed out of Options or Load (the field menu shows again).
signal backed_out

const OPTIONS_BACK := "Back"
const RESET_KEYS := "Reset all keys to default"
## Row height on the Change Keys page (many short rows).
const KEY_ROW := 28.0

const GOLD := Color(0.95, 0.78, 0.35)

var index := 0
## True in a Boss Rush: quitting keeps your progress (Continue restarts
## this fight), and the menu says so.
var progress_saved := false
## A line under the title.
var message := ""
## Quit to title chosen once: the next press quits (Thiago, 7 Dec). Moving
## off the row takes it back.
var quit_armed := false
const QUIT_ASK := "Press again to quit to the title"
## Exploring instead of fighting: no Command List, no Restart.
var field_mode := false
## A fight on the field (the Prologue): no Restart.
var field_fight := false
var _style: StyleBoxFlat
## The Command List (set up by the fight) and who's in the party.
var command_list: CommandList = null
var party: Array = []
## Showing the Options page instead of the main list.
var in_options := false
## Showing the Load page (the field): the Prologue's save slots.
var in_load := false
## The field scene (for Quick Save: whether it can save now).
var field: FieldScene = null
## Showing the Change Keys page; _capturing: the row waiting for its new key.
var in_keys := false
## field_mode: Load was opened on its own (backing out leaves the menu).
var _load_only := false
## Options: the sub-menu open (an index into Settings.GROUPS), -1 for the
## first page.
var group := -1
const KEYS_ROW := "Change Keys"
var _capturing := -1
var _key_message := ""


func _ready() -> void:
	MenuRepeat.ensure(self)  # (hold a direction: the cursor keeps going)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps working while the fight is paused
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_style = StyleBoxFlat.new()
	_style.bg_color = Color(0.06, 0.07, 0.11, 0.95)
	_style.border_color = GOLD
	_style.set_border_width_all(2)
	_style.set_corner_radius_all(6)


func items() -> Array:
	if in_keys:
		var keys: Array = []
		for entry in Keybinds.ACTIONS:
			keys.append(entry[1])
		keys.append_array([RESET_KEYS, OPTIONS_BACK])
		return keys
	if in_settings():
		if group >= 0:
			var rows: Array = Settings.group_ids(group).map(func(id): return Settings.row_text(id))
			rows.append(OPTIONS_BACK)
			return rows
		return settings_top()
	if in_load:
		var slots: Array = []
		for slot in PrologueSave.SLOTS + [PrologueSave.QUICK]:
			slots.append(PrologueSave.label(slot))
		slots.append(OPTIONS_BACK)
		return slots
	if field_fight:
		return ["Resume", "Command List", "Options", "Quit to title"]
	return ["Resume", "Command List", "Options", "Restart fight", "Quit to title"]


## On an Options page (the first one or a sub-menu).
func in_settings() -> bool:
	return not in_keys and not in_load and (in_options or field_mode)


## The first Options page: the sub-menus, Change Keys, Debug, Back.
func settings_top() -> Array:
	var rows: Array = Settings.group_names()
	rows.append_array([KEYS_ROW, Settings.row_text("debug"), OPTIONS_BACK])
	return rows


func _note(row: int, item: String) -> String:
	if in_settings():
		if item == OPTIONS_BACK:
			if group >= 0:
				return "Back to Options"
			return "Back to the menu" if field_mode else "Back to the pause menu"
		if group >= 0:
			return Settings.note_text(Settings.group_ids(group)[row])
		if row < Settings.GROUPS.size():
			return Settings.group_note(row)
		if item == KEYS_ROW:
			return "Set your own keys"
		return Settings.note_text("debug")
	if in_load:
		if item == OPTIONS_BACK:
			return "Back to the menu" if field_mode else "Back to the pause menu"
		var slot: String = (PrologueSave.SLOTS + [PrologueSave.QUICK])[row]
		var i := PrologueSave.info(slot)
		if i.is_empty():
			return "Nothing saved here"
		return "Saved %s; anything since the last save is lost" % i["saved_at"]
	match item:
		"Resume":
			return "Back to exploring" if field_mode else "Back to the fight"
		"Command List":
			return "Attacks, Abilities and found Arts, with a preview"
		"Options":
			return "Display, sound, camera, battle, keys"
		"Load":
			return "Load a saved game"
		"Restart fight":
			return "Start this fight over"
		"Quit to title":
			if field_mode or field_fight:
				return "Leave the Prologue (anything since the last save is lost)"
			return "Progress is saved: Continue starts this fight over" if progress_saved else "Leave the fight (it's lost)"
	return ""


func open() -> void:
	index = 0
	in_options = false
	group = -1
	in_keys = false
	in_load = false
	_load_only = false
	_capturing = -1
	_key_message = ""
	message = ""
	quit_armed = false
	visible = true
	get_tree().paused = true
	Sfx.duck(true)


## field_mode: straight to the Load page.
func open_load() -> void:
	open()
	in_load = true
	_load_only = true


func close() -> void:
	visible = false
	get_tree().paused = false
	Sfx.duck(false)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _capturing >= 0:
		_capture_key(event)
		return
	Sfx.menu_keys(event)
	var handled := true
	if event is InputEventMouseMotion:
		var hovered := _row_at(event.position)
		if hovered >= 0:
			if hovered != index:
				_disarm()
			index = hovered
		handled = false
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var clicked := _row_at(event.position)
		if clicked >= 0:
			index = clicked
			_select()
	elif event.is_action_pressed("move_forward") or event.is_action_pressed("ui_up"):
		_disarm()
		index = (index - 1 + items().size()) % items().size()
	elif event.is_action_pressed("move_back") or event.is_action_pressed("ui_down"):
		_disarm()
		index = (index + 1) % items().size()
	elif event.is_action_pressed("confirm") or event.is_action_pressed("ui_accept"):
		_select()
	elif event.is_action_pressed("menu") or event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
		if in_load:
			_leave_load()
		elif in_keys or (in_settings() and group >= 0):
			_leave_options()
		elif in_settings():
			_leave_settings()
		else:
			close()
	elif event is InputEventKey:
		pass  # swallow other keys while paused
	else:
		handled = false
	# Choosing Quit / Restart / Start can switch scenes: by then this menu
	# has left the tree and has no viewport.
	if handled and is_inside_tree():
		get_viewport().set_input_as_handled()


func _select() -> void:
	if index >= items().size() or items()[index] != "Quit to title":
		_disarm()
	if in_keys:
		var item: String = items()[index]
		if item == OPTIONS_BACK:
			_leave_options()
		elif item == RESET_KEYS:
			Keybinds.reset_defaults()
			_key_message = "All keys are back to their defaults"
		else:
			_capturing = index
			_key_message = ""
		return
	if in_settings():
		var row: String = items()[index]
		if row == OPTIONS_BACK:
			if group >= 0:
				_leave_options()
			else:
				_leave_settings()
		elif group >= 0:
			Settings.change(Settings.group_ids(group)[index])
			options_changed.emit()
		elif index < Settings.GROUPS.size():
			group = index
			index = 0
		elif row == KEYS_ROW:
			in_keys = true
			index = 0
			_key_message = ""
		else:
			Settings.change("debug")
			options_changed.emit()
		return
	if in_load:
		if items()[index] == OPTIONS_BACK:
			_leave_load()
			return
		var slot: String = (PrologueSave.SLOTS + [PrologueSave.QUICK])[index]
		if not PrologueSave.exists(slot):
			message = "Nothing saved there"
			return
		visible = false
		PrologueSave.load_game(get_tree(), slot)
		return
	match items()[index]:
		"Resume":
			close()
		"Load":
			in_load = true
			index = 0
			message = ""
		"Command List":
			if command_list:
				visible = false  # the fight stays paused underneath
				command_list.open(party)
		"Options":
			in_options = true
			group = -1
			index = 0
		"Restart fight":
			get_tree().paused = false
			Sfx.duck(false)
			restart_requested.emit()
		"Quit to title":
			if not quit_armed:
				quit_armed = true
				message = QUIT_ASK
				Sfx.play("menu_error")
				return
			quit_armed = false
			get_tree().paused = false
			Sfx.duck(false)
			quit_requested.emit()


func _disarm() -> void:
	if quit_armed:
		quit_armed = false
		message = ""


func _leave_load() -> void:
	in_load = false
	if _load_only:
		_back_out()
	else:
		index = items().find("Load")


## field_mode: back to the field menu (still paused).
func _back_out() -> void:
	visible = false
	_load_only = false
	backed_out.emit()


## Out of a sub-menu or Change Keys, back to the first Options page, on
## the row that opened it.
func _leave_options() -> void:
	var was_keys := in_keys
	var was_group := group
	in_keys = false
	group = -1
	_capturing = -1
	if not field_mode:
		in_options = true
	index = settings_top().find(KEYS_ROW) if was_keys else maxi(was_group, 0)


## Out of Options: back to the pause menu (or the field menu).
func _leave_settings() -> void:
	group = -1
	if field_mode:
		_back_out()
		return
	in_options = false
	index = items().find("Options")


## Change Keys: the next key pressed becomes the row's new key (a pad
## button: its new pad button). Esc (or the pad's Menu) keeps the old one.
func _capture_key(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and not (event.button_index in Keybinds.MOUSE_BINDABLE):
		_capturing = -1  # a left / right click (or the wheel) cancels
		get_viewport().set_input_as_handled()
		return
	var entry: Array = Keybinds.ACTIONS[_capturing]
	if event is InputEventJoypadButton and event.pressed:
		# A pad button: the action's new pad button. Menu keeps the old one.
		get_viewport().set_input_as_handled()
		if Keybinds.reserved_pad(event.button_index):
			_key_message = "Kept %s" % Keybinds.pad_label(entry[0])
		else:
			var swapped_pad := Keybinds.rebind_pad(entry[0], event.button_index)
			_key_message = "%s: %s on the pad" % [entry[1], Keybinds.pad_label(entry[0])]
			if swapped_pad != "":
				_key_message += "   (swapped: %s)" % swapped_pad
		_capturing = -1
		return
	# A key, or the middle / side mouse buttons.
	var pressed: bool = (event is InputEventKey and event.pressed and not event.echo) \
			or (event is InputEventMouseButton and event.pressed)
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	var code: int = Keybinds.event_code(event)
	if code == KEY_ESCAPE:
		_key_message = "Kept %s" % Keybinds.key_label(entry[0])
	elif Keybinds.reserved(code):
		_key_message = "%s is taken (it opens the play-test reports after a fight)" % Keybinds.code_name(code)
		return  # still waiting for a key
	else:
		var swapped := Keybinds.rebind(entry[0], code)
		_key_message = "%s: %s" % [entry[1], Keybinds.key_label(entry[0])]
		if swapped != "":
			_key_message += "   (swapped: %s)" % swapped
		Sfx.play("menu_confirm")
	_capturing = -1


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _row_step() -> float:
	if in_keys:
		return KEY_ROW
	return 46.0 if field_mode and not in_load else 52.0


func _panel() -> Rect2:
	var width := 640.0 if in_keys else 560.0
	var height := 96.0 + items().size() * _row_step() + (64.0 if in_keys else 40.0)
	return Rect2((size.x - width) / 2.0, maxf((size.y - height) / 2.0, 4.0), width, height)


func _row(i: int) -> Rect2:
	var panel := _panel()
	return Rect2(panel.position.x + 16.0, panel.position.y + 80.0 + i * _row_step(), panel.size.x - 32.0, _row_step() - 6.0)


func _row_at(point: Vector2) -> int:
	for i in items().size():
		if _row(i).has_point(point):
			return i
	return -1


func _draw() -> void:
	if not visible:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var font := ThemeDB.fallback_font
	var panel := _panel()
	HudStyle.draw_panel(self, panel, 0.96)
	var title := "KEYS" if in_keys else ("LOAD" if in_load else ("PAUSED" if not in_settings() else ("OPTIONS" if group < 0 else String(Settings.GROUPS[group][0]).to_upper())))
	HudStyle.draw_header(self, Vector2(panel.get_center().x - HudStyle.header_width(title, 36) / 2.0, panel.position.y + 46.0), title, 36, GOLD)
	if message != "":
		_text(font, message, Vector2(panel.get_center().x, panel.position.y + 70.0), 15, Color(1.0, 0.6, 0.45) if quit_armed else Color(0.5, 0.95, 0.55), true)
	var list := items()
	for i in list.size():
		var row := _row(i)
		var selected := i == index
		if selected:
			HudStyle.draw_selection(self, row, GOLD)
		if in_keys:
			if selected:
				_text(font, ">", row.position + Vector2(12, 17), 17, GOLD, false)
			_text(font, list[i], row.position + Vector2(36, 17), 16, Color.WHITE if selected else Color(0.85, 0.85, 0.9), false)
			if i < Keybinds.ACTIONS.size():
				var waiting := i == _capturing
				var action: String = Keybinds.ACTIONS[i][0]
				if waiting:
					_text(font, "press a key or button...", row.position + Vector2(row.size.x - 220.0, 17), 16, Color(0.5, 0.95, 0.55), false)
				else:
					_text(font, Keybinds.key_label(action), row.position + Vector2(row.size.x - 220.0, 17), 16, GOLD, false)
					var pad := Keybinds.pad_label(action)
					_text(font, pad if pad != "" else "-", row.position + Vector2(row.size.x - 110.0, 17), 16, Color(0.6, 0.85, 1.0), false)
			continue
		var step := _row_step()
		var big := 22 if step >= 52.0 else 19
		if selected:
			_text(font, ">", row.position + Vector2(12, step * 0.6), big, GOLD, false)
		_text(font, list[i], row.position + Vector2(40, step * 0.42), big, Color.WHITE if selected else Color(0.85, 0.85, 0.9), false)
		# The description, made smaller if it wouldn't fit the row.
		var note := _note(i, list[i])
		_text(font, note, row.position + Vector2(40, step * 0.79), mini(Settings.fit_size(font, note, row.size.x - 52.0), 15 if step >= 52.0 else 13), Color(0.6, 0.62, 0.7), false)
	var sub := in_options or in_keys or in_load or field_mode
	var verb := "load" if in_load else ("change" if in_keys or (in_settings() and group >= 0) else "select")
	var hint := Keybinds.fill("{up} / {down}: choose     {confirm} / Enter: %s     Esc / {cancel}: %s" % [verb, "back" if sub else "resume"])
	if _capturing >= 0:
		hint = "Press the new key or pad button     Esc / Menu: keep the old one"
	_text(font, hint, Vector2(panel.get_center().x, panel.end.y - 16.0), 15, Color(0.6, 0.6, 0.65), true)
	if in_keys and _key_message != "":
		_text(font, _key_message, Vector2(panel.get_center().x, panel.end.y - 40.0), 15, Color(0.5, 0.95, 0.55), true)


func _text(font: Font, text: String, pos: Vector2, font_size: int, color: Color, centered: bool) -> void:
	if centered:
		pos.x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x / 2.0
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color.BLACK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
