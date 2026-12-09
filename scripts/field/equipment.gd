class_name Equipment
extends RefCounted
## Equipment (Thiago, 6 Dec): a Weapon, Armour and Accessories. Weapons
## and armour are mostly stats (passives on them, later, weaker than the
## Skill Paths' and accessories'); accessories are the big customisation,
## each a passive that isn't on any Skill Path. Everyone has one accessory
## slot; each Skill Path has an Accessory Slot node on its main line, and up
## to two of those count (three slots at most).
##
## The Prologue's gear is stats only: Wyr's own sword and plate, one armour
## and one accessory, both from chests. Only Wyr equips anything (Albert and
## Merlowe are the Prologue's own).
##
## An item: {"name", "slot" ("weapon" / "armour" / "accessory"), "class"
## (who can wear it, "" anyone), "stats": {"str", "mag", "def", "res",
## "spd", "luck", "hp", "ap"} (hp: flat max HP), "desc", "passive" ("" none)}.

const SLOTS := ["weapon", "armour", "accessory"]
const SLOT_NAMES := {"weapon": "Weapon", "armour": "Armour", "accessory": "Accessory"}
## Accessory slots: one, plus one for each Accessory Slot node taken (two
## at most).
const BASE_ACCESSORIES := 1
const MAX_EXTRA_ACCESSORIES := 2

const ITEMS := {
	# Wyr's own: the Kingdom's issue (their stats are the class's own).
	"imperial_sword": {"name": "Imperial Sword", "slot": "weapon", "class": "knight", "stats": {},
		"desc": "The Kingdom's issue blade. Well kept."},
	"imperial_plate": {"name": "Imperial Plate", "slot": "armour", "class": "knight", "stats": {},
		"desc": "The Kingdom's issue plate and mail, in its blue."},
	# The Prologue's finds (chests).
	"salvaged_plating": {"name": "Salvaged Plating", "slot": "armour", "class": "knight",
		"stats": {"def": 4, "res": 3, "hp": 12},
		"desc": "Plates off an old machine, strapped over mail. Heavier, and it turns sparks."},
	"miners_token": {"name": "Miner's Token", "slot": "accessory", "class": "",
		"stats": {"luck": 3, "spd": 0.4},
		"desc": "A worn brass shift token on a cord. Miners swore it brought them home."},
}

## Wyr's gear at the start of the Prologue.
const START_EQUIPPED := {"weapon": "imperial_sword", "armour": "imperial_plate", "accessory": []}
const START_OWNED := ["imperial_sword", "imperial_plate"]


static func item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


static func item_name(id: String) -> String:
	return String(item(id).get("name", id))


## How many accessory slots a character has, from the Skill Paths taken.
static func accessory_slots(class_id: String, taken: Array) -> int:
	var extra := 0
	for n in SkillPaths.NODES.get(class_id, []):
		if n.get("accessory_slot", false) and SkillPaths.is_taken(n, taken):
			extra += 1
	return BASE_ACCESSORIES + mini(extra, MAX_EXTRA_ACCESSORIES)


## What the equipped items add: {"str", "mag", "def", "res", "spd", "luck",
## "hp", "ap"}.
static func bonuses(equipped: Dictionary) -> Dictionary:
	var out := {"str": 0, "mag": 0, "def": 0, "res": 0, "spd": 0.0, "luck": 0, "hp": 0, "ap": 0}
	var ids: Array = [equipped.get("weapon", ""), equipped.get("armour", "")]
	ids.append_array(equipped.get("accessory", []))
	for id in ids:
		var stats: Dictionary = item(String(id)).get("stats", {})
		for key in stats:
			out[key] += stats[key]
	return out


## Items owned that fit a slot (for a class).
static func owned_for(slot: String, class_id: String, owned: Array) -> Array:
	return owned.filter(func(id):
		var it := item(String(id))
		return String(it.get("slot", "")) == slot and (String(it.get("class", "")) == "" or String(it["class"]) == class_id))


## "Def +4, Res +3, HP +12" for an item's stats.
static func stats_text(id: String) -> String:
	var stats: Dictionary = item(id).get("stats", {})
	if stats.is_empty():
		return "No bonus"
	var names := {"str": "Str", "mag": "Mag", "def": "Def", "res": "Res", "spd": "Spd", "luck": "Luck", "hp": "HP", "ap": "AP"}
	var parts: PackedStringArray = []
	for key in ["hp", "ap", "str", "mag", "def", "res", "spd", "luck"]:
		if stats.has(key):
			var v = stats[key]
			parts.append("%s %s%s" % [names[key], "+" if float(v) >= 0 else "", ("%.1f" % v) if typeof(v) == TYPE_FLOAT else str(v)])
	return ", ".join(parts)
