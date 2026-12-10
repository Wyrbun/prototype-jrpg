class_name PrologueChapters
extends RefCounted
## Debug: jump straight into any part of the Prologue (Thiago, 23 Nov: for
## testing). New Game page, "Jump to a chapter (testing)". Each chapter
## starts a fresh Prologue game with the story flags of everything before
## it set, the right party (all three until the Compound's assembly hall,
## Wyr alone after) and the marble bag where it's had, at a room's entry.

const R := "res://scenes/field/rooms/"

## Flags in story order: a chapter sets every flag up to its own `upto`.
const STORY := [
	"camp_arrival", "pouch_given", "mine_briefing", "mine_entered", "mine_cave_seen", "mine_quiet",
	"mine_terminal_seen", "mine2_entered", "mine2_hall_seen", "marble_bag",
	"mine2_puzzle_seen", "mine2_puzzle_solved",
	"hunters_met", "hunters_fought", "hunters_none", "hunters_talked",
	"compound_door_open", "hunters_to_camp", "hunters_left",
	"compound_stairs_seen", "compound_intake_seen", "won_intake_sentry", "compound_intake_after",
	"compound_junction_seen", "compound_sorting_seen", "sort_plate_0", "sort_plate_1", "sort_plate_2", "compound_sort_solved",
	"compound_storage_seen", "compound_terminal_seen",
	"compound_broke_in", "compound_fell", "compound_landed", "aurora", "helmet_off",
	"won_haywire", "haywire_beaten", "secret_path_open", "shaft_seen", "reunion", "prologue_night", "prologue_morning", "prologue_over",
]

## [name, room, entry, last flag set ("" none), Wyr alone, special]
const CHAPTERS := [
	["The camp (Outskirts)", "outskirts.tscn", "from_transport", "camp_arrival", false, ""],
	["The camp, after the briefing", "outskirts.tscn", "from_mine", "mine_briefing", false, ""],
	["Coal mines, Floor 1", "mine_tunnel.tscn", "from_camp", "mine_briefing", false, ""],
	["Coal mines, Floor 2", "mine2_arrival.tscn", "from_above", "mine_terminal_seen", false, ""],
	["The marble puzzle (bag in hand)", "mine2_puzzle.tscn", "from_hall", "marble_bag", false, ""],
	["The treasure hunters", "mine2_hunters.tscn", "from_hall", "mine2_puzzle_solved", false, ""],
	["The Mysterious Door, open", "mine2_hunters.tscn", "from_hall", "hunters_left", false, ""],
	["Compound: the stairs down", "compound_stairs.tscn", "from_door", "hunters_left", false, ""],
	["Compound: the intake hall", "compound_intake.tscn", "from_stairs", "compound_stairs_seen", false, ""],
	["Compound: the junction", "compound_junction.tscn", "from_intake", "compound_intake_after", false, ""],
	["Compound: the sorting floor", "compound_sorting.tscn", "from_junction", "compound_junction_seen", false, ""],
	["Compound: the storage hall", "compound_storage.tscn", "from_junction", "compound_sort_solved", false, ""],
	["Compound: the terminal room", "compound_terminal.tscn", "from_storage", "compound_storage_seen", false, ""],
	["Compound: the assembly hall", "compound_assembly.tscn", "from_terminal", "compound_terminal_seen", false, ""],
	["The boss: the landing", "compound_lower.tscn", "from_fall", "compound_fell", true, "landing"],
	["The boss: straight to Aurora's part", "compound_lower.tscn", "from_fall", "helmet_off", true, "boss_aurora"],
	["After the boss", "compound_lower.tscn", "from_fall", "won_haywire", true, ""],
	["The way up (service way)", "compound_shaft.tscn", "from_lower", "secret_path_open", true, ""],
	["The reunion (cave)", "mine_cave.tscn", "from_secret", "shaft_seen", true, ""],
	["The camp at night (the end)", "outskirts.tscn", "from_mine", "prologue_night", true, ""],
	["The morning: the debriefing", "outskirts.tscn", "from_mine", "prologue_morning", true, ""],
	# (9 Dec) After the Prologue: Geldast, built a part at a time.
	["Geldast: the Castle Town", "geldast_town.tscn", "from_transport", "prologue_over", true, ""],
]


static func names() -> Array:
	return CHAPTERS.map(func(c): return c[0])


## Starts chapter `i`.
static func start(tree: SceneTree, i: int) -> void:
	var c: Array = CHAPTERS[i]
	FieldScene.start_room = R + String(c[1])
	FieldScene.start_entry = String(c[2])
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.start_room, FieldScene.start_entry)
	var upto := STORY.find(String(c[3]))
	for k in upto + 1:
		FieldState.set_flag(STORY[k])
	if FieldState.flag("marble_bag") and FieldState.flag("mine2_puzzle_seen"):
		FieldState.add_tool("marble_bag")
	if bool(c[4]):
		FieldState.keep_party(1)
	if FieldState.flag("compound_landed"):
		FieldState.respawn_room = R + "compound_lower.tscn"
		FieldState.respawn_entry = "from_fall"
	FieldScene.start_hook = String(c[5])
	tree.change_scene_to_file(FieldScene.SCENE)
