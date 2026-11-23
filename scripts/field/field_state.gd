class_name FieldState
extends RefCounted
## The Prologue's progress that outlives a room or a fight: who's in the
## party and their HP, the item pouch, experience, the enemies beaten
## (they stay gone until the party uses a save point), and where a lost
## fight sends the party (the last save point, or the dungeon's entrance).
## Static, so the field and the battle scenes share it. (Saving to disk
## comes with save points.)

## Party members (scene paths), in order: the leader first.
static var party: Array = []
## Each member's look (an Npc look, {} for the fighter's own) and name:
## the Prologue's Mage and Cleric are Albert and Merlowe.
static var looks: Array = []
static var names: Array = []
## HP of each member (same order); -1 = full.
static var hp: Array = []
## The item pouch: Items.POTION / ETHER / REVIVE -> count. It carries over
## between fights (the camp's quartermaster refills it; save points don't,
## for now: Thiago).
static var pouch := {}
## Story flags: things that have happened ("camp_arrival", "pouch_given"...).
static var flags := {}
## Experience earned so far (no levels yet).
static var experience := 0
## Enemies beaten: "room path:enemy name" -> true.
static var beaten := {}
## Where a lost fight sends the party.
static var respawn_room := ""
static var respawn_entry := ""
## The soldiers can be steered in fights. Never in the Prologue (Thiago:
## you play as Wyr only, all the way through).
static var steer_unlocked := false
## Tools the party has ("marble_bag"...), in the order found, and which
## is in hand (FieldTools: Use Tool / Switch Tool).
static var tools: Array = []
static var tool := 0
## A fight that just ended, for the field to pick up (FieldFight), or null.
static var returning: FieldFight = null

## A new Prologue's pouch.
const START_POUCH := {"Potion": 3, "Ether": 2, "Revive": 1}


static func new_game(members: Array, room: String, entry: String) -> void:
	FieldScene.music_hold = ""
	if members == FieldScene.PROLOGUE_PARTY:
		ArtsBook.reset_prologue()
	party = members.duplicate()
	var prologue := members == FieldScene.PROLOGUE_PARTY
	looks = FieldScene.PROLOGUE_LOOKS.duplicate() if prologue else []
	names = FieldScene.PROLOGUE_NAMES.duplicate() if prologue else []
	hp = []
	for m in party:
		hp.append(-1)
	pouch = START_POUCH.duplicate()
	flags = {}
	experience = 0
	beaten = {}
	respawn_room = room
	respawn_entry = entry
	steer_unlocked = false
	tools = []
	tool = 0
	returning = null


static func look(i: int) -> Dictionary:
	return looks[i] if i < looks.size() else {}


static func member_name(i: int) -> String:
	return String(names[i]) if i < names.size() else ""


static func enemy_id(room_path: String, enemy_name: String) -> String:
	return "%s:%s" % [room_path, enemy_name]


static func is_beaten(room_path: String, enemy_name: String) -> bool:
	return beaten.has(enemy_id(room_path, enemy_name))


## Only the first `keep` members stay in the party (the others leave the
## story for now: Albert and Merlowe, sent back to the camp).
static func keep_party(keep: int) -> void:
	party = party.slice(0, keep)
	looks = looks.slice(0, keep)
	names = names.slice(0, keep)
	hp = hp.slice(0, keep)


static func flag(name: String) -> bool:
	return bool(flags.get(name, false))


static func set_flag(name: String, on := true) -> void:
	flags[name] = on


## The camp's quartermaster tops the pouch back up to a full kit. Returns
## true if anything was missing.
static func restock() -> bool:
	var added := false
	for item in START_POUCH:
		if int(pouch.get(item, 0)) < int(START_POUCH[item]):
			pouch[item] = START_POUCH[item]
			added = true
	return added


## A save point: everyone healed, every enemy back, and a lost fight
## comes back here. The pouch isn't refilled (Thiago: not for now).
static func rest(room: String, entry: String) -> void:
	for i in hp.size():
		hp[i] = -1
	beaten = {}
	respawn_room = room
	respawn_entry = entry


## A new tool: it goes in hand.
static func add_tool(tool_id: String) -> void:
	if not tools.has(tool_id):
		tools.append(tool_id)
	tool = tools.find(tool_id)
