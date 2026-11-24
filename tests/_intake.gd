extends SceneTree
# The Compound, stage 2: the intake hall. Two round automatons roll their
# circuit on the track (on their own, whatever the party does); they never
# fight. The first time in: the scene (Merlowe and Albert remark on them,
# one comes at the party), Wyr throws a marble that knocks it back and
# stuns it (its sight goes out), it sounds the alarm, the alcove's panel
# slides up and the Defective Sentry steps out: a set fight (one weak
# swipe, low HP, no Defend; before Aurora). Beaten: Victory, back in the
# hall, the party's lines, the alcove open and empty. Later: a marble on a
# round automaton stuns it; a swing at one knocks it back (no fight); one
# that sees the party beeps, but nothing's left to answer.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var b: BattleArena
var lines_seen: Array = []
var start_pos: Array = []
var stunned_seen := false
var knocked := 0.0
var round_at := Vector3.ZERO
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_door_open", "hunters_left", "compound_stairs_seen"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_intake.tscn"
	FieldScene.start_entry = "from_stairs"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func next():
	step += 1
	t = 0.0
func said(part: String) -> bool:
	return lines_seen.any(func(l): return String(l[1]).contains(part))
func decor():
	return f.room.get_node("Decor")
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f) and f.talk_ui.waiting:
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		f.talk_ui.advance()
	if t > 40.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.3 or f.changing: return false
			var dec = decor()
			check(dec.automatons.size() == 2 and dec.automatons.all(func(a): return a.alarm_only and a.fighter_scene == null), "two round automatons, which never fight")
			check(dec.sentry != null and not dec.sentry.visible, "a sentry waits behind the alcove's panel")
			start_pos = dec.automatons.map(func(a): return a.global_position)
			next()
		1:
			if t < 1.0: return false
			var dec = decor()
			check(FieldState.flag("compound_intake_seen") and f.in_scene, "coming in: the scene, straight away (Wyr can't walk off)")
			var still: bool = dec.automatons.all(func(a): return a.process_mode == Node.PROCESS_MODE_DISABLED or a.global_position.distance_to(start_pos[dec.automatons.find(a)]) < 3.6)
			check(still, "the automatons hold still for it (none leaves the track)")
			next()
		2:
			if not f.in_scene and t < 2.0: return false
			check(FieldState.flag("compound_intake_seen"), "the scene")
			next()
		3:
			var dec = decor() if is_instance_valid(f) and f.room else null
			for a in (dec.automatons if dec else []):
				if a.is_stunned():
					if not stunned_seen:
						round_at = a.global_position
					stunned_seen = true
					knocked = maxf(knocked, a.global_position.distance_to(round_at))
			b = find(BattleArena)
			if b == null: return false
			check(said("moving. On their own") and said("still on duty") and said("looking right at us"), "Merlowe and Albert see them; one stops and looks at them")
			check(stunned_seen and knocked < 0.1, "Wyr's marble stuns it, and it stays on its track (moved %.2f)" % knocked)
			check(said("You hit it") and said("more than plates"), "the party sees the marble can do that")
			check(said("coming out of it") and said("called for help"), "it calls a sentry out of the wall")
			next()
		4:
			if t < 1.0: return false
			check(b.enemies.size() == 1 and b.enemies[0].display_name == "Defective Sentry", "the fight: the Defective Sentry")
			var e: Combatant = b.enemies[0]
			check(e.max_hp <= 120 and e.skills.size() == 1 and e.skills[0].damage <= 10, "it goes down fast, hits softly (HP %d, %d skill)" % [e.max_hp, e.skills.size()])
			check(not e.skills.any(func(k): return k.kind == 2 or k.kind == 3), "no Defend or Parry")
			check(not b.field_director.fight.can_escape and b.timeline_bar.simple, "no escaping; before Aurora (the plain bar)")
			for x in b.enemies:
				x.take_damage(x.max_hp * 3, false)
			b._check_party()
			b._check_enemies()
			next()
		5:
			if b.field_director._panel == null and t < 10.0: return false
			check(b.field_director._panel != null and b.field_director._panel.won, "Victory")
			if b.field_director._panel:
				b.field_director._panel.close()
			next()
		6:
			f = find(FieldScene)
			if f == null or f.changing or t < 1.0: return false
			check(FieldState.flag("won_intake_sentry"), "beaten")
			var dec = decor()
			check(dec.sentry == null and dec.alcove_panel.position.y < -2.0, "back in the hall: the alcove's open and empty")
			next()
		7:
			if not FieldState.flag("compound_intake_after") or t < 9.0:
				if t < 12.0: return false
			check(FieldState.flag("compound_intake_after"), "the party's few words after")
			# A marble at a round automaton (no scene): stunned, no fight.
			var a: RoundAutomaton = decor().automatons[0]
			a.calm_left = 0.0
			f.leader.place(a.global_position + Vector3(0, 0, 3.0), 0.0)
			var from: Vector3 = a.global_position + Vector3(0, 0.06, 1.2)
			round_at = a.global_position
			f.tools.throw_marble(from, Vector3(0, 0, -1))
			next()
		8:
			var a: RoundAutomaton = decor().automatons[0]
			if not a.is_stunned() and t < 1.0: return false
			check(a.is_stunned() and not a._cone.visible, "a marble stuns a round automaton (its sight goes out)")
			check(find(BattleArena) == null and not f.in_scene, "and no fight")
			next()
		9:
			var a: RoundAutomaton = decor().automatons[0]
			if a.is_stunned() and t < 4.0: return false
			check(not a.is_stunned(), "it comes round after a moment")
			# It sees the party: beeps, but nothing's left to answer.
			a.calm_left = 0.0
			a._alarm_wait = 0.0
			a._sound_alarm()
			next()
		10:
			if t < 0.5: return false
			check(FieldState.flag("compound_alarm_empty") and find(BattleArena) == null, "a later alarm: nothing left to answer it")
			print("FAILS: ", fails)
			quit()
			return true
	return false
