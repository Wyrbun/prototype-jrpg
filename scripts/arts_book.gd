class_name ArtsBook
extends RefCounted
## Which Arts the player has discovered (performed at least once), per class.
## Undiscovered Arts stay hidden (the Arts list only counts them) until they
## are revealed mid-combo. Saved in user://arts.cfg.
##
## Two books (Thiago, 23 Nov): the Boss Rush's and the Prologue's, kept
## apart so the Prologue's Arts are found again in the story (sections
## "prologue.<class>"). A new Prologue game starts its book empty.

const PATH := "user://arts.cfg"

static var _file: ConfigFile = null
## "" (the Boss Rush, the tutorial) or "prologue." (fights on the field).
static var book := ""


static func _load() -> ConfigFile:
	if _file == null:
		_file = ConfigFile.new()
		_file.load(PATH)  # missing file: nothing discovered yet
	return _file


static func known(class_id: String, art_name: String) -> bool:
	return bool(_load().get_value(book + class_id, art_name, false))


## Marks an Art as discovered. Returns true if it's new.
static func discover(class_id: String, art_name: String) -> bool:
	if known(class_id, art_name):
		return false
	_load().set_value(book + class_id, art_name, true)
	_file.save(PATH)
	return true


## Partial hints for hidden Arts: the recipe with only the moves the player
## has already got right in place ("" where unknown). Kept in a "<class>.hints"
## section, so count() doesn't see them.
static func hint(class_id: String, art_name: String) -> Array:
	return _load().get_value(book + class_id + ".hints", art_name, [])


## Adds the moves in `pattern` ("" = not known) to the Art's hint. Returns
## how many recipe moves are now known if the hint grew, else 0.
static func learn_hint(class_id: String, art_name: String, pattern: Array) -> int:
	var old := hint(class_id, art_name)
	var merged: Array = []
	var grew := false
	for i in pattern.size():
		var before: String = old[i] if i < old.size() else ""
		var now: String = pattern[i] if pattern[i] != "" else before
		if now != before:
			grew = true
		merged.append(now)
	if not grew:
		return 0
	_load().set_value(book + class_id + ".hints", art_name, merged)
	_file.save(PATH)
	return merged.filter(func(m): return m != "").size()


## How many Arts have been discovered, across every class (the Boss Rush's
## book: what the title menu offers to hide again).
static func count() -> int:
	var total := 0
	for section in _load().get_sections():
		if section.ends_with(".hints") or section.begins_with("prologue."):
			continue
		for key in _file.get_section_keys(section):
			if bool(_file.get_value(section, key, false)):
				total += 1
	return total


## Forgets everything, so every Art is a surprise again (title menu, tests).
static func reset() -> void:
	_file = ConfigFile.new()
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## A new Prologue game: its book starts empty (the Boss Rush's is kept).
static func reset_prologue() -> void:
	for section in _load().get_sections():
		if section.begins_with("prologue."):
			_file.erase_section(section)
	_file.save(PATH)


## The Prologue's book (its sections, "prologue.<class>" and their hints):
## for a Prologue save.
static func prologue_book() -> Dictionary:
	var out := {}
	for section in _load().get_sections():
		if section.begins_with("prologue."):
			var keys := {}
			for key in _file.get_section_keys(section):
				keys[key] = _file.get_value(section, key)
			out[section] = keys
	return out


## Puts a saved Prologue book back (loading a Prologue save); the Boss
## Rush's book is kept.
static func set_prologue_book(saved: Dictionary) -> void:
	for section in _load().get_sections():
		if section.begins_with("prologue."):
			_file.erase_section(section)
	for section in saved:
		if not String(section).begins_with("prologue."):
			continue
		for key in saved[section]:
			_file.set_value(section, key, saved[section][key])
	_file.save(PATH)
