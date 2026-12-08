extends SceneTree
# The treasure hunters (Floor 2): Gritt (Ratkin) and Vessa (Kobold) watch
# over Tamsin (a mole, out cold, lying on a bedroll); coming in starts a
# short scene (Gritt panics, Vessa draws, Merlowe tells Albert to stay
# back), then a set fight: no escaping, Albert and Merlowe hold back, their
# one attack each always misses, they keep their distance, they never
# fall; before Aurora no areas on the ground and a plain Command Bar with
# only Wyr's turn. Wyr stepping into their lamplight: they realise ("none"). One
# small hit: they give up ("small"). A big hit: "big". No Victory screen:
# straight back to the field, the right lines, then the door and the
# "something"; afterwards Gritt and Vessa can be talked to.
var t := 0.0
var step := 0
var fails := 0
var b: BattleArena
var f: FieldScene
var lines_seen: Array = []
var hp_before: Array = []
var enemy_hp: Array = []
var areas_seen := false
var bar_simple := true
var timer_at_end := 0.0
var still_at_14 := false
var lamp_walked := false
var party_hurt := false
var enemies_hurt := false
var misses := 0
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.set_flag("marble_bag")
	FieldState.set_flag("mine2_puzzle_solved")
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_hall"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func next():
	step += 1
	t = 0.0
func decor() -> Mine2Decor:
	return f.room.get_node("Decor") as Mine2Decor
var group_faced := false
func said(part: String) -> bool:
	return lines_seen.any(func(l): return String(l[1]).contains(part))
func advance_lines() -> void:
	if f and is_instance_valid(f) and f.talk_ui.waiting:
		if f.talk_ui.text.contains("It's back") and lines_seen.is_empty():
			# Everyone in view of everyone: each of the party faces the
			# group, a talking distance away, nobody on top of anyone.
			var dec = f.room.get_node("Decor")
			var mid: Vector3 = (dec.gritt.global_position + dec.vessa.global_position + dec.tamsin.global_position) / 3.0
			var ok := true
			for w in f.party:
				var d: float = Vector2(w.global_position.x - mid.x, w.global_position.z - mid.z).length()
				ok = ok and facing_toward(w.figure, mid) > 0.7 and d > 1.4 and d < 4.5
			group_faced = ok
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		f.talk_ui.advance()
func facing_toward(c: Node3D, at: Vector3) -> float:
	var to := at - c.global_position
	to.y = 0.0
	var fwd := -c.global_basis.z
	fwd.y = 0.0
	return fwd.normalized().dot(to.normalized())
## In the battle: Wyr waits whenever their turn comes; watch for areas and
## the bar.
var last_pos := {}
var enemy_turns := 0
var in_fight_lines: Array = []
func battle_tick() -> void:
	if not is_instance_valid(b):
		return
	# Their realisation, said in the fight itself.
	var ui = b.field_director.hunters_ui if b.field_director else null
	if ui and is_instance_valid(ui) and ui.waiting:
		lines_seen.append([ui.speaker, ui.text])
		in_fight_lines.append(ui.text)
		ui.advance()
	for e in b.enemies:
		if last_pos.has(e) and e.timeline_pos < float(last_pos[e]) - 40.0:
			enemy_turns += 1
		last_pos[e] = e.timeline_pos
	if b.active != null and b.active == b.controlled and b._command_phase:
		b._wait_command()
	for e in b.enemies:
		if e.attack_range and e.attack_range.is_visible_in_tree():
			areas_seen = true
		for a in e.extra_areas:
			if is_instance_valid(a) and a.is_visible_in_tree():
				areas_seen = true
	if not b.timeline_bar.simple:
		bar_simple = false
	for i in b.party.size():
		if i < hp_before.size() and b.party[i].hp < int(hp_before[i]):
			party_hurt = true
	for i in b.enemies.size():
		if i < enemy_hp.size() and b.enemies[i].hp < int(enemy_hp[i]):
			enemies_hurt = true
func away() -> void:
	var c: Vector3 = decor().to_global(decor()._at("centre"))
	f.leader.place(c + Vector3(6.0, 0, 0), -PI / 2.0)
	f.place_party(c + Vector3(6.0, 0, 0), -PI / 2.0)
func start_battle_checks() -> void:
	hp_before = b.party.map(func(m): return m.hp)
	enemy_hp = b.enemies.map(func(e): return e.hp)
	areas_seen = false
	bar_simple = true
func _process(d) -> bool:
	t += d
	advance_lines()
	if t > 40.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 1.5 or f.changing: return false
			var dec := decor()
			check(dec.gritt != null and dec.vessa != null and dec.tamsin != null, "Gritt, Vessa and Tamsin are here")
			check(dec.gritt.display_name.begins_with("Ratkin") and dec.vessa.display_name.begins_with("Kobold"), "a Ratkin and a Kobold")
			check(absf(dec.tamsin.global_basis.y.y) < 0.2, "Tamsin lies on her back")
			check(facing_toward(dec.gritt, dec.tamsin.global_position) > 0.5 and facing_toward(dec.vessa, dec.tamsin.global_position) > 0.5, "Gritt and Vessa watch over her")
			check(not FieldState.flag("hunters_met"), "nothing's happened yet")
			# Walk in.
			var c: Vector3 = dec.to_global(dec._at("centre"))
			f.leader.place(c + Vector3(6.0, 0, 0), -PI / 2.0)
			f.place_party(c + Vector3(6.0, 0, 0), -PI / 2.0)
			next()
		1:
			if not f.in_scene and t < 2.0: return false
			check(FieldState.flag("hunters_met") and f.in_scene, "coming in starts their scene")
			next()
		2:
			b = find(BattleArena)
			if b == null or t < 0.8: return false
			check(said("it's back") and said("Behind me") and said("stay back"), "Gritt panics, Vessa draws, Merlowe tells Albert to stay back")
			check(group_faced, "the party lines up facing all three before the first line (6 Dec)")
			var fight: FieldFight = b.field_director.fight
			check(fight.kind == "hunters" and fight.allies_hold and not fight.can_escape and not fight.aurora, "then the set fight: no escaping, the soldiers hold back, before Aurora")
			check(b.enemies.size() == 2 and b.enemies[0].display_name == "Gritt" and b.enemies[1].display_name == "Vessa", "Gritt and Vessa fight (%s)" % [b.enemies.map(func(e): return e.display_name)])
			check(b.enemies.all(func(e): return e.skills.size() == 1 and e.cannot_fall and e.get_meta("always_miss", false)), "one attack each, always missing, never falling")
			check(b.timeline_bar.simple and b.timeline_bar.only == b.party[0], "the Command Bar shows only Wyr's turn")
			var src := FileAccess.get_file_as_string("res://scripts/battle/timeline_bar.gd")
			var plain := src.substr(src.find("if simple:"), src.find("	else:", src.find("if simple:")) - src.find("if simple:"))
			check(not plain.contains("_draw_zone_label") and not plain.contains("_draw_bar_body"), "the plain bar: no words, notches or cap")
			start_battle_checks()
			next()
		3:
			battle_tick()
			# No timer (Thiago, 5 Dec): well past 12 s away from the lamp,
			# still fighting; then Wyr steps into the lamplight.
			if is_instance_valid(b) and b.field_director and b.field_director.fight.hunters_result == "" and not lamp_walked:
				if b.field_director.hunters_time > 14.0:
					still_at_14 = true
					var dec := b.find_child("Decor", true, false) as Mine2Decor
					b.party[0].global_position = dec.hunters_lamp() + Vector3(1.2, 0, 0)
					lamp_walked = true
			if find(FieldScene) == null:
				if is_instance_valid(b):
					timer_at_end = b.field_director.hunters_time
				return false
			f = find(FieldScene)
			check(not areas_seen, "no areas on the ground before Aurora")
			check(not party_hurt and enemy_turns >= 1, "they attack (%d turns), and every attack misses" % enemy_turns)
			check(not enemies_hurt, "Albert and Merlowe hold back")
			check(bar_simple, "the plain bar the whole fight")
			check(still_at_14 and FieldState.flag("hunters_none"), "nobody hit them: no timer (still going at 14 s); stepping into their lamplight, they stop")
			next()
		4:
			if t < 1.0 or f.changing: return false
			if (f.in_scene or not FieldState.flag("hunters_talked")) and t < 30.0: return false
			check(in_fight_lines.any(func(l): return String(l).contains("you're not it")), "in the fight, as dialogue: \"you're not it\"; then the field (no Victory screen)")
			check(said("only saw it for a moment") and said("right by that door") and said("No handle, no lock"), "then the something, Tamsin, and the door")
			var dec := decor()
			check(dec.gritt.is_in_group("talkable") and dec.vessa.is_in_group("talkable"), "afterwards they can be talked to")
			check(Actor.is_sheathed(dec.gritt) and Actor.is_sheathed(dec.vessa), "and their weapons are put away (8 Dec)")
			# A small hit, this time.
			for n in ["hunters_none", "hunters_small", "hunters_big", "hunters_fought", "hunters_talked"]:
				FieldState.set_flag(n, false)
			lines_seen.clear()
			away()  # (out of the lamplight first)
			f.start_set_fight(dec.hunters_fight(), {"kind": "hunters", "allies_hold": true})
			next()
		5:
			b = find(BattleArena)
			if b == null or t < 1.0: return false
			start_battle_checks()
			var g: Combatant = b.enemies[0]
			g.take_damage(maxi(int(g.max_hp * 0.1), 1), false)
			next()
		6:
			battle_tick()
			if find(FieldScene) == null: return false
			f = find(FieldScene)
			check(FieldState.flag("hunters_small"), "one small hit: they give up")
			next()
		7:
			if t < 1.0 or f.changing: return false
			if (f.in_scene or not FieldState.flag("hunters_talked")) and t < 30.0: return false
			check(in_fight_lines.any(func(l): return String(l).contains("we give up")), "\"Alright, alright, we give up!\" (in the fight)")
			for n in ["hunters_none", "hunters_small", "hunters_big", "hunters_fought", "hunters_talked"]:
				FieldState.set_flag(n, false)
			lines_seen.clear()
			away()
			f.start_set_fight(decor().hunters_fight(), {"kind": "hunters", "allies_hold": true})
			next()
		8:
			b = find(BattleArena)
			if b == null or t < 1.0: return false
			var g: Combatant = b.enemies[0]
			g.take_damage(int(g.max_hp * 0.6), false)
			check(g.hp >= 1 and not g.is_down, "a big hit doesn't fell him")
			next()
		9:
			battle_tick()
			if find(FieldScene) == null: return false
			f = find(FieldScene)
			check(FieldState.flag("hunters_big"), "too much: they're indignant")
			next()
		10:
			if t < 1.0 or f.changing: return false
			if (f.in_scene or not FieldState.flag("hunters_talked")) and t < 30.0: return false
			check(in_fight_lines.any(func(l): return String(l).contains("really necessary")), "\"Was that really necessary?\" (in the fight)")
			print("FAILS: ", fails)
			quit()
			return true
	return false
