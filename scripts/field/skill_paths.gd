class_name SkillPaths
extends RefCounted
## Skill Paths (Thiago, 5 Dec): each character has three paths, Damage,
## Defense and Support, more "paths" than a tree. Every step costs Skill
## Points; a fork asks for one of two sides. Points come from levels (often
## early, further apart later), bosses and, later, Hard dungeons: 51 in a
## whole game against about 66 for all three paths, so nobody gets
## everything (66 + an Accessory Slot node on each path, 69). Respec is
## free, any time. Each character starts with one
## point spent in the path of their role (Wyr: Defense).
##
## The paths give stats and AP per turn, new Abilities and changes to the
## moves they have: things a clever player can build around ("break the
## game"), with caps so it isn't easy. Only Wyr has paths for now (Albert
## and Merlowe are the Prologue's own and won't get any).
##
## A node: {"id", "path", "name", "cost", "desc"}, plus any of
##   "stats": {"str": 2, ...} (added to PartyStats), "hp_pct": 0.05 (max HP),
##   "ap": 5 (AP per turn), "ability": "Rampart" (a new Ability),
##   "options": [{"id", "name", "desc"}, ...] (a fork: one side only),
##   "start": true (taken from the start, can't be refunded).
## Every node's effect works in fights (the last of them 7 Dec).
## The taken list holds node ids, and for a fork the side's id.

const PATHS := ["damage", "defense", "support"]
const PATH_NAMES := {"damage": "Edge", "defense": "Bulwark", "support": "Oath"}
const PATH_KINDS := {"damage": "Damage", "defense": "Defense", "support": "Support"}

## Levels that give a Skill Point: every level to 10, every 2 to 30, every
## 3 to 60, then 70, 80, 90 and 99 (33 in all).
static func level_point_levels() -> Array:
	var out: Array = []
	for lv in range(2, 11):
		out.append(lv)
	for lv in range(12, 31, 2):
		out.append(lv)
	for lv in range(33, 61, 3):
		out.append(lv)
	out.append_array([70, 80, 90, 99])
	return out

## Bosses that give a point when beaten (their "won_" flag).
const BOSS_FLAGS := ["won_haywire"]

const NODES := {
	"knight": [
		# --- Defense: "Bulwark" (Wyr's role: the starting point is here) ---
		{"id": "steadfast", "path": "defense", "name": "Steadfast", "cost": 1, "start": true,
			"desc": "Defence +2, max HP +5%.", "stats": {"def": 2}, "hp_pct": 0.05},
		{"id": "hold_the_line", "path": "defense", "name": "Hold the Line", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "thick_hide", "path": "defense", "name": "Thick Hide", "cost": 1, "desc": "Defence +2, Resistance +2.", "stats": {"def": 2, "res": 2}},
		{"id": "defense_fork_1", "path": "defense", "name": "Brace or guard", "cost": 1, "options": [
			{"id": "iron_brace", "name": "Iron Brace", "desc": "While Wyr is Braced, allies within 3 m take 25% less damage too."},
			{"id": "unshaken", "name": "Unshaken", "desc": "Defending against a Smash lets through 25% of the damage instead of 60%."},
		]},
		{"id": "rampart", "path": "defense", "name": "Rampart", "cost": 2, "ability": "Rampart",
			"desc": "New Ability (35 AP): Wyr plants their shield. For 2 of their turns, allies behind them (a 120° cone at their back) take 30% less damage."},
		{"id": "hold_the_line_2", "path": "defense", "name": "Hold the Line II", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "sturdy", "path": "defense", "name": "Sturdy", "cost": 1, "desc": "Max HP +8%.", "hp_pct": 0.08},
		{"id": "defense_fork_2", "path": "defense", "name": "Answer or wall", "cost": 1, "options": [
			{"id": "retaliate", "name": "Retaliate", "desc": "A Parry while Braced makes Wyr's next Slash cost 0 AP (once per turn)."},
			{"id": "shield_wall_plus", "name": "Shield Wall+", "desc": "Shield Wall's barrier goes from 10% to 20% of max HP."},
		]},
		{"id": "guardians_poise", "path": "defense", "name": "Guardian's Poise", "cost": 1, "desc": "Brace costs 10 AP instead of 20."},
		{"id": "defense_slot", "path": "defense", "name": "Accessory Slot", "cost": 1, "accessory_slot": true,
			"desc": "One more accessory slot. (Every path has one; two of them count at most.)"},
		{"id": "hold_the_line_3", "path": "defense", "name": "Hold the Line III", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "martyrs_call", "path": "defense", "name": "Martyr's Call", "cost": 2,
			"desc": "While Taunt is up, each strike Wyr takes raises the party's max AP by 3 (at most +30 per Taunt)."},
		{"id": "iron_will", "path": "defense", "name": "Iron Will", "cost": 1, "desc": "Defence +3, Resistance +3.", "stats": {"def": 3, "res": 3}},
		{"id": "defense_fork_3", "path": "defense", "name": "Halt or hold", "cost": 1, "options": [
			{"id": "holdfast", "name": "Holdfast", "desc": "Guard Strike's halt goes from 0.5 s to 0.8 s."},
			{"id": "provoking_blow", "name": "Provoking Blow", "desc": "Guard Strike draws aggro for 2 turns instead of 1."},
		]},
		{"id": "bedrock", "path": "defense", "name": "Bedrock", "cost": 1, "desc": "Defence +3. While Braced, Wyr can't be knocked back.", "stats": {"def": 3}},
		{"id": "hold_the_line_4", "path": "defense", "name": "Hold the Line IV", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "unyielding", "path": "defense", "name": "Unyielding", "cost": 2,
			"desc": "Once per fight, a hit that would knock Wyr down from above 25% HP leaves them at 1 HP."},
		{"id": "last_bastion", "path": "defense", "name": "Last Bastion", "cost": 3,
			"desc": "Capstone. Once per fight, when an ally would be knocked down, Wyr steps in and takes the hit at half damage."},
		# --- Damage: "Edge" ---
		{"id": "honed", "path": "damage", "name": "Honed", "cost": 1, "desc": "Strength +2.", "stats": {"str": 2}},
		{"id": "quick_hands", "path": "damage", "name": "Quick Hands", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "keen_edge", "path": "damage", "name": "Keen Edge", "cost": 1, "desc": "Perfect hits do 10% more damage (on top of Luck's bonus)."},
		{"id": "damage_fork_1", "path": "damage", "name": "Flow or rend", "cost": 1, "options": [
			{"id": "follow_through", "name": "Follow Through", "desc": "A Thrust straight after a Slash on the Command Bar costs 10 AP instead of 15."},
			{"id": "rending_thrust", "name": "Rending Thrust", "desc": "Thrust leaves the target Rent for 2 of its turns: the party's hits on it do 5% more damage per Rent (stacks 3 times)."},
		]},
		{"id": "quick_hands_2", "path": "damage", "name": "Quick Hands II", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "momentum", "path": "damage", "name": "Momentum", "cost": 2,
			"desc": "Each Perfect in a combo adds 5% damage to the rest of that combo (at most +40%)."},
		{"id": "honed_2", "path": "damage", "name": "Honed II", "cost": 1, "desc": "Strength +3.", "stats": {"str": 3}},
		{"id": "damage_fork_2", "path": "damage", "name": "Finish or break", "cost": 1, "options": [
			{"id": "executioner", "name": "Executioner", "desc": "30% more damage to enemies under 30% HP."},
			{"id": "sunder", "name": "Sunder", "desc": "Smash and Crusader's Edge also fill 25% of a Stagger bar."},
		]},
		{"id": "swift_feet", "path": "damage", "name": "Swift Feet", "cost": 1, "desc": "Speed +0.5.", "stats": {"spd": 0.5}},
		{"id": "damage_slot", "path": "damage", "name": "Accessory Slot", "cost": 1, "accessory_slot": true,
			"desc": "One more accessory slot. (Every path has one; two of them count at most.)"},
		{"id": "quick_hands_3", "path": "damage", "name": "Quick Hands III", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "blade_oath", "path": "damage", "name": "Blade Oath", "cost": 2, "ability": "Blade Oath",
			"desc": "New Ability (30 AP): the next Art Wyr plays this turn costs 10 AP less and can't be Countered."},
		{"id": "unbroken_line", "path": "damage", "name": "Unbroken Line", "cost": 1,
			"desc": "If every hit of Crusader's Edge is Perfect, 20 AP comes back (once per turn)."},
		{"id": "damage_fork_3", "path": "damage", "name": "Weight or speed", "cost": 1, "options": [
			{"id": "heavy_hand", "name": "Heavy Hand", "desc": "Smash always knocks back, 6 m instead of 4."},
			{"id": "clean_cuts", "name": "Clean Cuts", "desc": "Double Slash gets a third, lighter hit (0.6x)."},
		]},
		{"id": "honed_3", "path": "damage", "name": "Honed III", "cost": 1, "desc": "Strength +3, Luck +1.", "stats": {"str": 3, "luck": 1}},
		{"id": "quick_hands_4", "path": "damage", "name": "Quick Hands IV", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "battle_rhythm", "path": "damage", "name": "Battle Rhythm", "cost": 2,
			"desc": "A Parry makes the first hit of Wyr's next combo Perfect by itself (once per turn)."},
		{"id": "relentless", "path": "damage", "name": "Relentless", "cost": 3,
			"desc": "Capstone. After a combo where every hit was Perfect, Wyr's next turn comes 25% sooner (with Haste, at most 40% sooner)."},
		# --- Support: "Oath" ---
		{"id": "kind_heart", "path": "support", "name": "Kind Heart", "cost": 1, "desc": "Magic +2 (Light Heal grows with Magic).", "stats": {"mag": 2}},
		{"id": "shared_breath", "path": "support", "name": "Shared Breath", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "guarding_light", "path": "support", "name": "Guarding Light", "cost": 1,
			"desc": "Light Heal also heals the ally with the lowest HP by 50% of what it healed Wyr."},
		{"id": "support_fork_1", "path": "support", "name": "Reach or cover", "cost": 1, "options": [
			{"id": "wide_guard", "name": "Wide Guard", "desc": "Taunt's guard covers allies within 4.5 m instead of 3 m."},
			{"id": "cover", "name": "Cover", "desc": "Wyr's Block and Parry cover an ally within 2 m even without Taunt."},
		]},
		{"id": "shared_breath_2", "path": "support", "name": "Shared Breath II", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "rally", "path": "support", "name": "Rally", "cost": 2, "ability": "Rally",
			"desc": "New Ability (30 AP): allies within 6 m get 10 more AP on their next turn."},
		{"id": "steady_soul", "path": "support", "name": "Steady Soul", "cost": 1, "desc": "Resistance +3, Magic +2.", "stats": {"res": 3, "mag": 2}},
		{"id": "support_fork_2", "path": "support", "name": "Lift or share", "cost": 1, "options": [
			{"id": "vigil", "name": "Vigil", "desc": "Light Heal lifts a downed ally within 3 m back up at 10% HP (once per fight for each ally)."},
			{"id": "shared_brace", "name": "Shared Brace", "desc": "Brace also lands on the nearest ally."},
		]},
		{"id": "warm_hands", "path": "support", "name": "Warm Hands", "cost": 1, "desc": "Light Heal heals 25% of max HP instead of 20%."},
		{"id": "support_slot", "path": "support", "name": "Accessory Slot", "cost": 1, "accessory_slot": true,
			"desc": "One more accessory slot. (Every path has one; two of them count at most.)"},
		{"id": "shared_breath_3", "path": "support", "name": "Shared Breath III", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "banner", "path": "support", "name": "Banner", "cost": 2,
			"desc": "While Wyr is standing, the party's Perfects raise max AP by 2 more."},
		{"id": "support_fork_3", "path": "support", "name": "Mend or last", "cost": 1, "options": [
			{"id": "mending_wall", "name": "Mending Wall", "desc": "Shield Wall's barrier also clears one ailment."},
			{"id": "lasting_wall", "name": "Lasting Wall", "desc": "Shield Wall's barrier stays until it's broken."},
		]},
		{"id": "watchful", "path": "support", "name": "Watchful", "cost": 1, "desc": "Resistance +3. Taunt lasts 1 more turn.", "stats": {"res": 3}},
		{"id": "shared_breath_4", "path": "support", "name": "Shared Breath IV", "cost": 1, "desc": "AP per turn +5.", "ap": 5},
		{"id": "second_oath", "path": "support", "name": "Second Oath", "cost": 2,
			"desc": "A Potion Wyr gives an ally also heals Wyr by half as much."},
		{"id": "steady_soul_2", "path": "support", "name": "Steady Soul II", "cost": 1, "desc": "Resistance +3, Magic +3.", "stats": {"res": 3, "mag": 3}},
		{"id": "sworn_shield", "path": "support", "name": "Sworn Shield", "cost": 3,
			"desc": "Capstone. Allies within 3 m of Wyr always take 15% less damage."},
	],
}


static func has_paths(class_id: String) -> bool:
	return NODES.has(class_id)


## A class's nodes on one path, in order.
static func path_nodes(class_id: String, path: String) -> Array:
	return (NODES.get(class_id, []) as Array).filter(func(n): return n["path"] == path)


static func node(class_id: String, id: String) -> Dictionary:
	for n in NODES.get(class_id, []):
		if n["id"] == id:
			return n
	return {}


## The nodes taken from the start (each class's role).
static func start_taken(class_id: String) -> Array:
	var out: Array = []
	for n in NODES.get(class_id, []):
		if n.get("start", false):
			out.append(n["id"])
	return out


## Whether a node is taken (a fork: either side).
static func is_taken(n: Dictionary, taken: Array) -> bool:
	if taken.has(n["id"]):
		return true
	for o in n.get("options", []):
		if taken.has(o["id"]):
			return true
	return false


## The side of a fork that's taken ("" if none).
static func side_taken(n: Dictionary, taken: Array) -> String:
	for o in n.get("options", []):
		if taken.has(o["id"]):
			return o["id"]
	return ""


## Points spent on the nodes taken.
static func spent(class_id: String, taken: Array) -> int:
	var total := 0
	for n in NODES.get(class_id, []):
		if is_taken(n, taken):
			total += int(n["cost"])
	return total


## Points earned: the starting one, levels, and bosses beaten.
static func earned(level: int, flags: Dictionary) -> int:
	var total := 1
	for lv in level_point_levels():
		if level >= lv:
			total += 1
	for f in BOSS_FLAGS:
		if bool(flags.get(f, false)):
			total += 1
	return total


## Why a node can't be taken now ("" if it can). side: a fork's side id.
static func blocked(class_id: String, id: String, side: String, taken: Array, points_left: int) -> String:
	var n := node(class_id, id)
	if n.is_empty():
		return "No such node"
	if is_taken(n, taken) and (side == "" or taken.has(side)):
		return "Already taken"
	var nodes := path_nodes(class_id, n["path"])
	var at := nodes.find(n)
	if at > 0 and not is_taken(nodes[at - 1], taken):
		return "Take %s first" % nodes[at - 1]["name"]
	if n.has("options") and side == "":
		return "Pick a side"
	# Swapping a fork's side is free (its cost is already paid).
	if not is_taken(n, taken) and int(n["cost"]) > points_left:
		return "Needs %d point%s" % [int(n["cost"]), "" if int(n["cost"]) == 1 else "s"]
	return ""


## Takes a node (a fork: that side, swapping the other one out). Returns
## the new taken list.
static func take(class_id: String, id: String, side: String, taken: Array) -> Array:
	var n := node(class_id, id)
	var out := taken.duplicate()
	for o in n.get("options", []):
		out.erase(o["id"])
	out.append(side if n.has("options") else id)
	return out


## Refunds a node and every node after it on its path (free; the starting
## node stays). Returns the new taken list.
static func refund(class_id: String, id: String, taken: Array) -> Array:
	var n := node(class_id, id)
	var nodes := path_nodes(class_id, n["path"])
	var out := taken.duplicate()
	for k in range(nodes.find(n), nodes.size()):
		var m: Dictionary = nodes[k]
		if m.get("start", false):
			continue
		out.erase(m["id"])
		for o in m.get("options", []):
			out.erase(o["id"])
	return out


## What the taken nodes add: {"str", "mag", "def", "res", "spd", "luck",
## "hp_pct", "ap"}.
static func bonuses(class_id: String, taken: Array) -> Dictionary:
	var out := {"str": 0, "mag": 0, "def": 0, "res": 0, "spd": 0.0, "luck": 0, "hp_pct": 0.0, "ap": 0}
	for n in NODES.get(class_id, []):
		if not is_taken(n, taken):
			continue
		for key in n.get("stats", {}):
			out[key] += n["stats"][key]
		out["hp_pct"] += float(n.get("hp_pct", 0.0))
		out["ap"] += int(n.get("ap", 0))
	return out


## The effects (node and fork-side ids) and Abilities the taken nodes give.
static func effects(class_id: String, taken: Array) -> Dictionary:
	var out := {}
	for n in NODES.get(class_id, []):
		if not is_taken(n, taken):
			continue
		out[n["id"]] = true
		var s := side_taken(n, taken)
		if s != "":
			out[s] = true
	return out


static func abilities(class_id: String, taken: Array) -> Array:
	var out: Array = []
	for n in NODES.get(class_id, []):
		if n.has("ability") and is_taken(n, taken):
			out.append(n["ability"])
	return out


## (Fights) Whether a fighter has a path effect (set by the field's fights).
static func has(fighter: Node, effect_id: String) -> bool:
	return fighter != null and (fighter.get_meta("skill_effects", {}) as Dictionary).has(effect_id)


## (Fights) Puts the taken nodes' effects and Abilities on a fighter.
static func equip(fighter: Combatant, taken: Array) -> void:
	fighter.set_meta("skill_effects", effects(fighter.class_id, taken))
	fighter.set_meta("extra_skills", abilities(fighter.class_id, taken))
