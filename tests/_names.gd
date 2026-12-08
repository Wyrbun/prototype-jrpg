extends SceneTree
# Floating names in fights (Thiago, 30 Nov: they cluttered the screen):
# hidden, except for whoever the target marker's on while choosing (an
# item's or an Ability's target, which enemy to go after); gone again once
# chosen.
var a
var t := 0.0
var step := 0
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	BattleArena._round_index = 7
	BattleArena.chosen_for_round = 7
	BattleArena.party_ai_override = 0
	BattleArena.windup_override = 0
	BattleArena.chosen_party.assign(["res://scenes/characters/knight.tscn", "res://scenes/characters/archer.tscn", "res://scenes/characters/mage.tscn"])
	a = load("res://scenes/battle/battle_arena.tscn").instantiate()
	root.add_child(a)
func idx(n):
	for i in a._skills.size():
		if a._skills[i]["name"] == n: return i
	return -1
func shown() -> Array:
	return (a.party + a.enemies).filter(func(c): return (c.get_node("NameLabel") as Label3D).visible)
func turn_for(m):
	a._set_controlled(m); a.active = m; a._command_phase = false; a._skill_used = false
	a._open_commands()
func _process(d):
	t += d
	if t < 0.6: return false
	for c in a.combatants: c.hold = true
	var kn = a.party.filter(func(p): return p.class_id == "knight")[0]
	var ar = a.party.filter(func(p): return p.class_id == "archer")[0]
	match step:
		0:
			check(shown().is_empty(), "a fight: no floating names (%d shown)" % shown().size())
			turn_for(kn)
			ar.hp = 50
			a._open_items()
			a._choose_skill(idx("Potion"))
			step = 1
		1:
			var target: Combatant = a._target_choices[a._target_index]
			check(a._menu_mode == BattleMenu.Mode.TARGET and shown() == [target], "choosing who gets a Potion: only their name shows (%s)" % [shown().map(func(c): return c.display_name)])
			a._use_skill(a._skills[idx("Potion")], ar, kn.global_position)
			step = 2
		2:
			check(shown().is_empty(), "chosen: the name's gone again")
			turn_for(kn)
			a._choosing_attack_target = true
			a._target_choices.assign(a.enemies)
			a._target_index = 0
			a._begin_targeting({"name": "Attack", "target": Moves.Target.ENEMY, "range": 0.0}, "choose")
			step = 3
		3:
			check(shown() == [a.enemies[0]], "choosing an enemy to go after: its name shows")
			a._clear_target_marker()
			a._menu_mode = BattleMenu.Mode.COMMANDS
			step = 4
		4:
			check(shown().is_empty(), "and only then")
			print("FAILS: ", fails)
			quit()
	return false
