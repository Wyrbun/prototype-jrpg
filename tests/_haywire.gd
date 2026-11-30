extends SceneTree
# The Compound, stage 7: the Haywire Automaton. Wyr comes to in the lower
# chamber (helmet cracked, plume gone, the shield in pieces on the floor),
# the machine climbs out of the heap, Wyr dares it. First part: no Command
# Bar, a glitching HUD, no turns, no guarding, very slow, HP draining, the
# machine only Crushes; HP can't go under a tenth. Then: thrown near the
# wall, Aurora's space (a choice), everything back, Aurora on Wyr's arm (a
# bracer, blue eyes), the machine's own four moves. Win: back in the
# chamber, the machine down, Aurora speaks. A loss with Aurora: black, four
# lines, the second part again.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var b: BattleArena
var dir: FieldFightDirector
var lines_seen: Array = []
var up_checked := false
var after_gap := 0.0
var after_facing := 0.0
var press_checked_at := 0.0
var held_seen := false
var grab_top := 0.0
var grab_jump := 0.0
var grab_last := Vector3.INF
var grab_end := Vector3.ZERO
var tossed_seen := false
var vision_lines: Array = []
var saw_vision := false
var lowest := 9999
var floor_hp := 0
var _seen := {}
var lost: Array = []
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.keep_party(1)
	for n in ["marble_bag", "compound_broke_in", "compound_fell"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "compound_lower.tscn"
	FieldScene.start_entry = "from_fall"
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
func hidden_box(fig: Node, size: Vector3) -> bool:
	for mi in fig.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh is BoxMesh and mi.mesh.size.is_equal_approx(size) and mi.is_visible_in_tree():
			return false
	return true
func _process(d) -> bool:
	t += d
	if f and is_instance_valid(f) and f.talk_ui.waiting:
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		f.talk_ui.advance()
	if dir and is_instance_valid(dir) and dir.vision and is_instance_valid(dir.vision):
		saw_vision = true
		var ui: CutsceneUI = dir.vision.ui
		if not ui.options.is_empty():
			ui.pick(1)
		elif ui.waiting:
			vision_lines.append([ui.speaker, ui.text])
			ui.advance()
	if t > 90.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	if dir and is_instance_valid(dir) and dir.haywire_turning and dir.vision == null and b and not b.party.is_empty():
		var wp: Vector3 = b.party[0].global_position
		grab_top = maxf(grab_top, wp.y)
		if grab_last != Vector3.INF:
			grab_jump = maxf(grab_jump, Vector2(wp.x - grab_last.x, wp.z - grab_last.z).length())
		grab_last = wp
		grab_end = wp
	if after_gap == 0.0 and FieldState.flag("haywire_beaten"):
		var ff := find(FieldScene) as FieldScene
		if ff and ff.in_scene and ff.talk_ui.text.contains("Is it"):
			var m: Node3D = ff.room.get_node("Decor").machine
			var to_m := m.global_position - ff.leader.global_position
			to_m.y = 0.0
			after_gap = to_m.length()
			after_facing = ff.leader.flat_forward().dot(to_m.normalized())
	if f and is_instance_valid(f) and not tossed_seen:
		var hh := f.find_child("WyrHelmet", true, false) as Node3D
		if hh and hh.get_parent() and hh.get_parent().name == "HelmGrip":
			held_seen = true
		elif hh and held_seen and hh.get_parent() is CompoundDecor:
			tossed_seen = true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.5 or f.changing: return false
			check(f.party.size() == 1, "Wyr, alone")
			f.room.get_node("Decor").landing(f)
			next()
		1:
			if t < 1.0: return false
			var wyr := f.leader.figure
			check(hidden_box(wyr, Vector3(0.07, 0.14, 0.18)) and hidden_box(wyr, Vector3(0.07, 0.62, 0.44)), "the fall: the plume and the shield gone")
			check(FieldState.respawn_room.ends_with("compound_lower.tscn"), "the respawn point moves here")
			check(wyr.rotation.x > 1.2 and not said("Ow"), "Wyr lies flat on their back, saying nothing yet")
			# J (Confirm) while they get up: nothing (no swing).
			var swung_before := f.leader.swing_left
			var ev := InputEventAction.new()
			ev.action = "confirm"
			ev.pressed = true
			Input.parse_input_event(ev)
			press_checked_at = f.leader.swing_left
			check(f.in_scene and swung_before <= 0.0, "a scene from the landing on: input's locked")
			next()
		2 when not up_checked:
			var wyr := f.leader.figure
			if said("Ow") and not up_checked:
				check(f.leader.swing_left <= 0.0 and press_checked_at <= 0.0, "J did nothing while Wyr got up (no swing)")
				check(absf(wyr.rotation.x) < 0.05 and t > 4.0, "then slowly up (%.1f s), standing before \"...Ow.\"" % t)
				up_checked = true
			return false
		2:
			b = find(BattleArena)
			if b == null: return false
			check(said("My arm") and said("shield's in pieces") and said("you too?") and said("Come at me"), "Wyr comes to, hurt; the machine climbs out; Wyr dares it")
			check(FieldState.flag("helmet_off"), "the helmet comes off before the fight")
			check(held_seen and tossed_seen, "held in Wyr's hand, then tossed to the floor (not floating off)")
			next()
		3:
			if t < 1.0: return false
			dir = b.field_director
			var wyr: Combatant = b.party[0]
			var boss: Combatant = b.enemies[0]
			check(boss.display_name == "Haywire Automaton" and boss.boss, "the fight: the Haywire Automaton (a boss)")
			check(dir.haywire_part == 1 and not b.timeline_bar.visible, "first part: no Command Bar")
			check(dir._glitch != null, "the HUD glitches")
			check(dir.glitch_sound != null and dir.glitch_sound.playing and (dir.glitch_sound.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and dir._burst_sound != null, "and sounds it: a droning, static loop, static bursts with the jolts")
			check(dir.no_guard(), "no Parry or Defend (no shield)")
			check(wyr.move_speed < 2.0, "Wyr moves very slowly (%.1f)" % wyr.move_speed)
			check(boss.skills.size() == 1 and boss.skills[0].skill_name == "Crush", "the machine only Crushes")
			check(boss.skills[0].launch >= b.knockdown_push, "a Crush that lands throws Wyr down like a rag doll (%.1f m)" % boss.skills[0].launch)
			check(not dir.fight.can_escape, "no escaping")
			floor_hp = wyr.hp_floor
			check(floor_hp == int(ceil(wyr.max_hp * 0.1)), "HP floor at a tenth (%d)" % floor_hp)
			wyr.take_damage(wyr.max_hp * 5, false)
			check(wyr.hp == floor_hp and not wyr.is_down, "a huge hit leaves Wyr at the floor, standing")
			check(hidden_box(wyr, Vector3(0.07, 0.14, 0.18)) and WyrGear._helm(wyr).size() >= 2 and WyrGear._helm(wyr).all(func(mi): return not mi.visible), "in the fight: no helmet (dome, rim)")
			var dome: MeshInstance3D = WyrGear._helm(wyr).filter(func(mi): return mi.mesh.get_meta("wyr_helm") == "dome")[0]
			var hair_mi := wyr.find_child("WyrHairTop", true, false) as MeshInstance3D
			var db: AABB = dome.transform * dome.get_aabb()
			var hb2: AABB = hair_mi.transform * hair_mi.get_aabb()
			check(absf(db.size.x - hb2.size.x) < 0.05 and absf(db.end.y - hb2.end.y) < 0.04, "the helmet's the hair's shape a size up: no jump when it comes off (width %.2f / %.2f, top %.2f / %.2f)" % [db.size.x, hb2.size.x, db.end.y, hb2.end.y])
			var hair_top := wyr.find_child("WyrHairTop", true, false) as MeshInstance3D
			check(hair_top != null, "Wyr's hair, bare-headed")
			var hb: AABB = hair_top.get_aabb() if hair_top else AABB()
			check(hair_top and hair_top.mesh is ArrayMesh and hb.end.y > 0.47 and hb.position.y < 0.15 and hb.size.x > 0.34, "one faceted shell from the crown down over the head (%.2f to %.2f)" % [hb.position.y, hb.end.y])
			wyr.hp = floor_hp + 6
			wyr.set_meta("knocked", 0.05)  # (knocked down: struggling up after)
			next()
		4:
			var wyr: Combatant = b.party[0]
			lowest = mini(lowest, wyr.hp)
			if t < 0.05:
				check(wyr.timeline_pos == 0.0, "no turns for Wyr")
			if t > 0.4 and not _seen.has("struggle"):
				_seen["struggle"] = true
				check(dir._struggle > 0.0 and wyr.move_speed == 0.0 and wyr.anim.extra.has("LegR"), "knocked down: Wyr struggles up, unable to move")
			if not saw_vision: return false
			check(lowest >= floor_hp, "the drain stops at the floor")
			# The limp (walking): the bad leg taking the weight slows and dips Wyr.
			var w2: Combatant = b.party[0]
			var keep := [dir._struggle, dir.haywire_part]
			dir._struggle = 0.0
			dir.haywire_part = 1
			w2.anim._walk = 1.0
			w2.anim._walk_phase = PI / 2.0
			dir._tick_hurt(w2, 0.0)
			var on_bad := [w2.move_speed, Vector3(w2.anim.extra.get("step", Vector3.ZERO)).y]
			w2.anim._walk_phase = PI * 1.5
			dir._tick_hurt(w2, 0.0)
			check(on_bad[0] < w2.move_speed * 0.5 and on_bad[1] < -0.05 and w2.anim.extra.has("ArmL"), "the limp: slower and dipping on the bad leg, the arm hanging")
			dir._struggle = keep[0]
			check(dir.haywire_turning, "thrown near the wall: the turn")
			next()
		5:
			if dir.haywire_turning:
				return false
			check(grab_top > 0.7, "the last hit's a grab: Wyr lifted off their feet (%.2f m)" % grab_top)
			check(grab_jump < 0.7, "then thrown, not snapped across (biggest step %.2f m)" % grab_jump)
			check(absf(grab_end.x) > b.fighting_area().size.x / 2.0 - 1.5 if b.has_method("fighting_area") else absf(grab_end.x) > 2.0, "against the side wall (x %.1f)" % grab_end.x)
			check(vision_lines.any(func(l): return String(l[1]).contains("still fight")), "Aurora asks if Wyr can still fight")
			check(dir.glitch_sound == null, "the drone and static stop in Aurora's space")
			check(vision_lines.any(func(l): return String(l[1]).contains("They're counting on me")), "Wyr's answer (the choice)")
			check(vision_lines.any(func(l): return String(l[1]).contains("goddess")), "Wyr takes her for a goddess")
			check(vision_lines.any(func(l): return String(l[0]) == "Aurora"), "she names herself")
			var wyr: Combatant = b.party[0]
			var boss: Combatant = b.enemies[0]
			check(dir.haywire_part == 2 and FieldState.flag("aurora") and dir.fight.aurora, "second part: Aurora's with Wyr")
			check(b.timeline_bar.visible and not b.timeline_bar.simple, "the full Command Bar")
			check(boss.attack_range == null or boss.attack_range.visible, "the enemy's areas on the ground again")
			check(wyr.hp == wyr.max_hp and wyr.hp_floor == 0 and wyr.move_speed > 3.0, "HP full, normal speed")
			check(not dir.no_guard(), "guarding again")
			check(wyr.find_child("AuroraBracer", true, false) != null, "the bracer on Wyr's arm")
			check(hidden_box(wyr, Vector3(0.07, 0.62, 0.44)), "no shield")
			var glow := false
			for mi in wyr.find_children("*", "MeshInstance3D", true, false):
				if mi.mesh is BoxMesh and mi.mesh.size.is_equal_approx(Vector3(0.05, 0.055, 0.02)) and mi.material_override == Figure.material(WyrGear.EYES_GLOW):
					glow = true
			check(glow, "Wyr's eyes glow blue")
			check(boss.skills.size() == 4 and not boss.skills.any(func(k): return k.skill_name == "Crush"), "the machine's four moves")
			check(dir._glitch == null and b.get_node("UI").offset == Vector2.ZERO, "the HUD's steady")
			dir.guard_flash()
			next()
		6:
			if t < 0.3: return false
			var wyr: Combatant = b.party[0]
			check(wyr.find_child("AuroraBracer", true, false).get_child(0).scale.y > 2.0, "the plates fan out on Defend")
			# Losing with Aurora.
			wyr.take_damage(wyr.max_hp * 5, false)
			b._check_party()
			next()
		7:
			if is_instance_valid(dir):
				lost = dir.lost_lines.duplicate()
				if dir.lost_ui and is_instance_valid(dir.lost_ui) and dir.lost_ui.waiting:
					dir.lost_ui.advance()
				if t > 0.5 and not _seen.has("nopanel"):
					_seen["nopanel"] = true
					check(dir._panel == null, "a loss: no defeat panel")
			var again := find(BattleArena) as BattleArena
			if again == null or again == b or t < 1.0: return false
			check(lost == ["...", "No.", "This is a mistake.", "Try again."], "the black screen and the voice's four lines")
			b = again
			next()
		8:
			if t < 1.0: return false
			dir = b.field_director
			var wyr: Combatant = b.party[0]
			check(dir.haywire_part == 2 and b.timeline_bar.visible and wyr.hp == wyr.max_hp, "the fight starts again: the second part, HP full")
			check(wyr.find_child("AuroraBracer", true, false) != null, "Aurora still on Wyr's arm")
			for x in b.enemies:
				x.take_damage(x.max_hp * 3, false)
			b._check_party()
			b._check_enemies()
			next()
		9:
			if dir._panel == null and t < 15.0: return false
			check(dir._panel != null and dir._panel.won, "Victory")
			if dir._panel:
				dir._panel.close()
			next()
		10:
			f = find(FieldScene)
			if f == null or f.changing or t < 1.0: return false
			check(FieldState.flag("won_haywire"), "beaten")
			var wyr := f.leader.figure
			check(wyr.find_child("AuroraBracer", true, false) != null and hidden_box(wyr, Vector3(0.07, 0.14, 0.18)), "on the field: the bracer, no plume")
			next()
		11:
			if not FieldState.flag("haywire_beaten") or f.in_scene:
				if t < 20.0: return false
			check(said("Is it... done") and said("Goddess") and said("way back up"), "Aurora speaks after (the way up)")
			check(after_gap > 0.0 and absf(after_gap - CompoundDecor.AFTER_GAP) < 0.3 and after_facing > 0.9, "after the fight Wyr stands by the machine, facing it (%.1f m, %.2f)" % [after_gap, after_facing])
			check(not f.in_scene, "the scene ends")
			print("FAILS: ", fails)
			quit()
			return true
	return false
