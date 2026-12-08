extends SceneTree
# The Defective Sentry's moves (Thiago, 6 Dec): Swipe; Sight Beam (a thin
# magic line, picked when you're 3 m or more away); Lurch Charge (a line it
# dashes down, knocking down whoever it hits; middle range); Spin Sweep
# (all round, picked when two or more of you are in reach); and after any
# move a 1-in-5 chance it malfunctions, frozen 2 s. And the Haywire's
# second part: enraged below half HP (quicker wind-ups, moves back to
# back, a red eye), and Scrap Hurl (a circle on whoever's furthest; the
# chunk stays as a rock).
var a: BattleArena
var t := 0.0
var step := 0
var fails := 0
var s: Combatant
var wyr: Combatant
var dash_from := Vector3.ZERO
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func skill(e, nm) -> EnemySkill:
	for k in e.skills:
		if k.skill_name == nm: return k
	return null
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.set_flag("aurora")
	var f := FieldFight.new()
	f.room_path = "res://scenes/field/rooms/compound_junction.tscn"
	f.area = Rect2(-8, -6, 16, 12)
	f.can_escape = false
	for i in 3:
		f.party.append({"scene": FieldState.party[i], "pos": Vector3(-3 + i * 1.5, 0, 3), "facing": 0.0,
				"hp": -1, "look": FieldState.look(i), "name": FieldState.member_name(i)})
	f.enemies.append({"scene": "res://scenes/characters/defective_sentry.tscn", "pos": Vector3(0, 0, -2), "facing": PI, "name": "Sentry1"})
	BattleArena.field_fight = f
	a = load("res://scenes/battle/battle_arena.tscn").instantiate()
	root.add_child(a)
func choose_counts(n: int) -> Dictionary:
	var out := {}
	for i in n:
		var k: EnemySkill = a._choose_enemy_skill(s)
		out[k.skill_name] = out.get(k.skill_name, 0) + 1
		s.last_skill = null
	return out
func place(c: Combatant, p: Vector3) -> void:
	c.global_position = Vector3(p.x, c.global_position.y, p.z)
func _process(d) -> bool:
	t += d
	if t > 40.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: %d" % fails)
		quit()
		return true
	match step:
		0:
			if t < 1.0 or a.enemies.is_empty(): return false
			s = a.enemies[0]
			wyr = a.party[0]
			for c in a.combatants:
				c.hold = true
			check(s.skills.map(func(k): return k.skill_name) == ["Swipe", "Sight Beam", "Lurch Charge", "Spin Sweep"], "the Sentry: Swipe, Sight Beam, Lurch Charge, Spin Sweep")
			var beam := skill(s, "Sight Beam")
			check(beam.shape == EnemySkill.Shape.LINE and beam.share() >= 0.999 and beam.width <= 0.6 and beam.radius >= 8.0, "Sight Beam: a thin, long line, magic")
			check(skill(s, "Lurch Charge").dash and skill(s, "Lurch Charge").launch >= a.knockdown_push, "Lurch Charge: a dash that knocks down")
			check(skill(s, "Spin Sweep").shape == EnemySkill.Shape.CIRCLE and skill(s, "Spin Sweep").windup >= 1.8, "Spin Sweep: all round, a long wind-up")
			# Choices by where the party is.
			place(s, Vector3(0, 0, 0))
			for i in a.party.size():
				place(a.party[i], Vector3(-6 + i * 0.1, 0, 4 + i))
			s.cast_target = null
			var far := choose_counts(400)
			check(far.get("Sight Beam", 0) > far.get("Spin Sweep", 0) * 4 and far.get("Spin Sweep", 0) < 30, "everyone far: Sight Beam often, Spin Sweep hardly ever (%s)" % [far])
			place(a.party[0], Vector3(0, 0, 1.6))
			place(a.party[1], Vector3(1.6, 0, 0))
			place(a.party[2], Vector3(-1.6, 0, 0))
			var round := choose_counts(400)
			check(round.get("Spin Sweep", 0) > round.get("Sight Beam", 0) * 4, "surrounded: Spin Sweep, hardly a Sight Beam (%s)" % [round])
			# Lurch Charge: dashes down its line, the one in it knocked down.
			for i in a.party.size():
				place(a.party[i], Vector3(5 + i, 0, -4))
			place(wyr, Vector3(0, 0, 3.0))
			s.face_toward(wyr.global_position - s.global_position, 1.0, 100000.0)
			s.forced_skill = skill(s, "Lurch Charge")
			s.malfunction_chance = 0.0
			a._begin_cast(s)
			s.cast_target = wyr
			dash_from = s.global_position
			a._enemy_unleash(s, true)
			step = 1
			t = 0.0
		1:
			if a._strike != null:
				a._strike.time_left = minf(a._strike.time_left, 0.01)
				return false
			if t < 0.6: return false
			var moved := Vector2(s.global_position.x - dash_from.x, s.global_position.z - dash_from.z).length()
			check(moved > 2.0, "Lurch Charge: it dashes down the line (%.1f m)" % moved)
			check(wyr.has_meta("knocked") or wyr.get_node_or_null("Limp") != null, "and knocks down whoever it hits")
			# Malfunction.
			s.malfunction_chance = 1.0
			s.forced_skill = skill(s, "Swipe")
			s.freeze_left = 0.0
			a._begin_cast(s)
			a._enemy_unleash(s, true)
			step = 2
			t = 0.0
		2:
			if a._strike != null:
				a._strike.time_left = minf(a._strike.time_left, 0.01)
				return false
			check(s.freeze_left >= 1.9 and s.has_meta("malfunction"), "after a move it can malfunction: frozen %.1f s" % s.freeze_left)
			var pos := s.global_position
			a._enemy_step(s, 0.5)
			check(s.global_position.distance_to(pos) < 0.01, "and doesn't move while it sparks")
			check(is_equal_approx(load("res://scenes/characters/defective_sentry.tscn").instantiate().malfunction_chance, 0.2), "a 1-in-5 chance")
			# The Haywire's second part.
			var hw: Combatant = load("res://scenes/characters/haywire_automaton.tscn").instantiate()
			var hurl := skill(hw, "Scrap Hurl")
			check(hurl != null and hurl.targets_far and hurl.special == EnemySkill.Special.ON_MARKED and hurl.leaves_rock_seconds >= 10.0, "the Haywire: Scrap Hurl, a circle on whoever's furthest, leaving a rock")
			hw.free()
			check(FieldFightDirector.HAYWIRE_ENRAGE == 0.5, "enraged below half its HP in the second part")
			var boss: Combatant = load("res://scenes/characters/haywire_automaton.tscn").instantiate()
			a.add_child(boss)
			boss.global_position = Vector3(30, 0, 30)
			a._enrage_cue(boss)
			check(int(boss.get_meta("enrage_eyes", 0)) >= 1 and boss.get_node_or_null("EnrageGlow") != null, "the Haywire's cue: its amber lens turns red and glows")
			boss.queue_free()
			s.malfunction_chance = 0.0
			s.enrage_below = 0.5
			s.hp = s.max_hp
			check(not a.enraged(s), "above half: not enraged")
			s.hp = int(s.max_hp * 0.4)
			s.remove_meta("malfunction")
			s.freeze_left = 0.0
			a._enemy_step(s, 0.01)
			check(a.enraged(s) and s.has_meta("enrage_shown"), "below half: enraged, with its cue")
			s.forced_skill = skill(s, "Swipe")
			place(wyr, s.global_position + s.flat_forward() * 1.2)
			wyr.remove_meta("knocked")
			a._begin_cast(s)
			a._enemy_unleash(s, false)
			check(a._strike != null and absf(a._strike.windup - skill(s, "Swipe").windup * s.enrage_windup) < 0.01, "enraged: a quicker wind-up (%.2f s)" % (a._strike.windup if a._strike else -1.0))
			var chained := 0
			for i in 200:
				s.remove_meta("follow_up_at")
				s.set_meta("chained", false)
				a._after_move(s)
				if s.has_meta("follow_up_at"):
					chained += 1
			check(chained > 50 and chained < 110, "and goes straight into its next move about 40%% of the time (%d of 200)" % chained)
			s.remove_meta("follow_up_at")
			s.set_meta("chained", true)
			a._after_move(s)
			check(not s.has_meta("follow_up_at"), "never three in a row")
			# Scrap Hurl's chunk.
			var rocks_before := a._debris.size()
			var hw_skill := skill(load("res://scenes/characters/haywire_automaton.tscn").instantiate(), "Scrap Hurl")
			a._throw_chunk(s, s.global_position + Vector3(4, 0, 0), hw_skill)
			check(a._debris.size() == rocks_before + 1 and float(a._debris[-1]["time_left"]) == 10.0, "the chunk stays as a rock for 10 s")
			print("FAILS: %d" % fails)
			quit()
			return true
	return false
