extends SceneTree
# Standing about on the field (Thiago, 6 Dec): a moment still and the party
# pops up at the top left (name, Lv, HP), gone again on moving; a while
# still and they play idle poses (the shared set: brushing off dust,
# looking round, thinking, a stretch; and one each: Wyr checks the shield
# strap, Albert reads his book, Merlowe licks a paw), stopped as soon as
# you move. Walking where there's room, the others spread out behind Wyr
# (one back either side); against a wall, single file again.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var idle_seen := {}
var first_checked := false
var moving_checked := false
var wall: CSGBox3D = null
var boxes: Array = []
var al_before := 0
var holder: Combatant
var turn_to := 0.0
var sword_checked := false
var book_out_checked := false
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["camp_arrival", "pouch_given"]:
		FieldState.set_flag(n)
	FieldScene.start_room = FieldScene.OUTSKIRTS
	FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func next():
	step += 1
	t = 0.0
func any_idle() -> bool:
	return f.party.any(func(w): return IdlePoses.playing(w.figure))
func _process(d) -> bool:
	t += d
	if t > 60.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	if f and f.party.size() == 3:
		for w in f.party:
			if IdlePoses.playing(w.figure):
				idle_seen[w.figure.get_meta("idle_pose")] = true
	match step:
		0:
			if t < 1.0 or f.changing or f.in_scene: return false
			if not first_checked:
				first_checked = true
				check(f.peek != null and f.peek.shown == 0.0, "no pop-up straight away (the room's name is up)")
			if f._banner.modulate.a > 0.05 and t < 10.0: return false
			next()
		1:
			if t < PartyPeek.WAIT + PartyPeek.SLIDE + 0.3: return false
			var names: Array = f.peek.rows.map(func(r): return r[0])
			check(f.peek.shown == 1.0 and names == ["Wyr", "Albert", "Merlowe"], "standing still a moment: the party pops up (%s)" % [names])
			if names.is_empty():
				print("FAILS: %d" % fails)
				quit()
				return true
			var r0: Array = f.peek.rows[0]
			check(int(r0[1]) == PartyLevels.now() and int(r0[2]) > 0 and int(r0[2]) <= int(r0[3]), "with Lv and HP (%s)" % [r0])
			next()
		2:
			# A while longer: idle poses.
			if not any_idle() and t < FieldWalker.IDLE_FIRST.y + 1.0: return false
			check(any_idle(), "standing about a while: an idle pose")
			Input.action_press("move_left")
			next()
		3:
			if t < 0.4: return false
			if not moving_checked:
				moving_checked = true
				check(not any_idle(), "moving: it stops at once")
				check(f.peek.shown < 0.1, "and the pop-up slides away")
			if t < 3.0: return false
			# Open ground: spread out, one back either side.
			var lead := f.leader
			check(lead.spread, "walking in the open, the others spread out behind")
			var right := Vector3(-lead._heading.z, 0, lead._heading.x)
			var s1: float = (f.party[1].global_position - lead.global_position).dot(right)
			var s2: float = (f.party[2].global_position - lead.global_position).dot(right)
			check(s1 < -0.5 and s2 > 0.5, "one back on either side (%.2f, %.2f)" % [s1, s2])
			Input.action_release("move_left")
			next()
		4:
			# A wall where a place would be: single file.
			if t < 0.3: return false
			if wall == null:
				var lead := f.leader
				var right := Vector3(-lead._heading.z, 0, lead._heading.x)
				wall = CSGBox3D.new()
				wall.size = Vector3(0.3, 3.0, 4.0)
				wall.use_collision = true
				f.room.add_child(wall)
				wall.global_position = lead.global_position - right * 0.7 + Vector3(0, 1.5, 0)
				wall.rotation.y = atan2(lead._heading.x, lead._heading.z)
				return false
			if t < 0.6: return false
			check(not f.leader.has_room(), "a wall where a place would be: no room")
			wall.queue_free()
			next()
		5:
			# (Everyone settled first: walking up stops an idle pose.)
			if t < 2.0: return false
			# Their own poses.
			var wyr: Combatant = f.party[0].figure
			var al: Combatant = f.party[1].figure
			var me: Combatant = f.party[2].figure
			check(IdlePoses.who(wyr) == "wyr" and IdlePoses.who(al) == "albert" and IdlePoses.who(me) == "merlowe", "Wyr, Albert and Merlowe each have one of their own")
			check(IdlePoses.choices(wyr).has(IdlePoses.SHIELD_CHECK_BACK) and IdlePoses.choices(al).has(IdlePoses.BOOK_FLIP) and IdlePoses.choices(me).has(IdlePoses.PAW_LICK), "(the shield strap, the book, a paw)")
			# (8 Dec) Someone with a part in a cutscene: no fidgets.
			al.set_meta(IdlePoses.STILL, true)
			check(IdlePoses.play_random(al, RandomNumberGenerator.new()).is_empty(), "a speaker in a cutscene doesn't fidget")
			al.remove_meta(IdlePoses.STILL)
			# (9 Dec) The shield gone: no reaching back for its strap.
			wyr.set_meta("gear_broken", true)
			wyr.set_meta("aurora_arm", true)
			check(IdlePoses.own(wyr) == IdlePoses.BRACER_GLANCE and not IdlePoses.choices(wyr).has(IdlePoses.SHIELD_CHECK_BACK) and not IdlePoses.choices(wyr).has(IdlePoses.SHIELD_CHECK), "the shield broken: Wyr glances at Aurora instead of reaching for a strap that isn't there")
			wyr.remove_meta("gear_broken")
			wyr.remove_meta("aurora_arm")
			check(IdlePoses.choices(wyr).has(IdlePoses.BRUSH) and IdlePoses.choices(al).has(IdlePoses.THINK) and IdlePoses.choices(me).has(IdlePoses.STRETCH) and IdlePoses.choices(me).has(IdlePoses.LOOK_AROUND), "and everyone has the shared ones")
			var rng := RandomNumberGenerator.new()
			rng.seed = 7
			var counts := {}
			for k in 4000:
				var p := IdlePoses.pick_from(IdlePoses.choices(me), rng)
				counts[p] = counts.get(p, 0) + 1
			var stretch: int = counts.get(IdlePoses.STRETCH, 0)
			var rarest := true
			for p in counts:
				if p != IdlePoses.STRETCH and counts[p] <= stretch:
					rarest = false
			check(rarest and stretch > 0, "the stretch is the rarest (%d of 4000)" % stretch)
			check(not IdlePoses.choices(al, true).has(IdlePoses.STRETCH) and not IdlePoses.choices(al, true).has(IdlePoses.BRUSH), "sitting: only the hand-and-head ones")
			check(Actor.is_sheathed(al), "Albert's book on his belt")
			# Someone with a lantern in hand: no arm-swinging poses (6 Dec).
			holder = Npc.make(f.room, Npc.soldier_look(41, {"hat": "helmet", "tool": "lantern"}), f.leader.global_position + Vector3(3, 0, 3), 0.0)
			# Turning round in a scene: slowly, in place (6 Dec).
			var me_w: FieldWalker = f.party[2]
			var before := me_w.facing
			var behind := me_w.global_position + Vector3(sin(before), 0, cos(before)) * 2.0
			var secs := f.face_toward(me_w.figure, behind)
			check(secs >= 0.6 and absf(wrapf(me_w.facing - before, -PI, PI)) < 0.3, "turning right round takes a moment (%.2f s), not a snap" % secs)
			turn_to = atan2(-(behind - me_w.global_position).x, -(behind - me_w.global_position).z)
			IdlePoses.stop(al)
			IdlePoses.play(al, IdlePoses.BOOK_FLIP)
			next()
		6:
			if t < 1.4: return false
			if not book_out_checked:
				book_out_checked = true
				var me_w: FieldWalker = f.party[2]
				check(absf(wrapf(me_w.facing - turn_to, -PI, PI)) < 0.1, "and ends facing the new way")
				var picks := IdlePoses.choices(holder)
				check(IdlePoses.hands_full(holder) and picks.size() == 2 and picks.has(Actor.SHIFT) and picks.has(IdlePoses.LOOK_AROUND), "a lantern in hand: only shifting weight and looking round")
				Actor.draw_weapon(f.party[0].figure, true, 0.01)
				check(not Actor.is_sheathed(f.party[1].figure), "he takes the book out to read")
			if t < IdlePoses.BOOK_FLIP["len"] + 0.3: return false
			if not sword_checked:
				sword_checked = true
				check(IdlePoses.hands_full(f.party[0].figure) and not IdlePoses.choices(f.party[0].figure).has(Actor.SCRATCH), "Wyr with the sword out: no scratching the head with it")
				Actor.sheathe(f.party[0].figure, true)
			check(Actor.is_sheathed(f.party[1].figure) and not IdlePoses.playing(f.party[1].figure), "and puts it back on his belt")
			IdlePoses.play(f.party[1].figure, IdlePoses.BOOK_FLIP)
			next()
		7:
			if t < 1.4: return false
			IdlePoses.stop(f.party[1].figure)
			check(Actor.is_sheathed(f.party[1].figure), "cut short (you move off): the book goes straight back")
			check(idle_seen.size() >= 1, "(idle poses seen: %d)" % idle_seen.size())
			# Stuck (6 Dec): Merlowe boxed in by the terrain, Wyr walks off.
			var me: FieldWalker = f.party[2]
			al_before = f.party[1].unstuck
			for side in [Vector3(0.7, 0, 0), Vector3(-0.7, 0, 0), Vector3(0, 0, 0.7), Vector3(0, 0, -0.7)]:
				var b := CSGBox3D.new()
				b.size = Vector3(1.6 if side.x == 0.0 else 0.2, 2.0, 1.6 if side.z == 0.0 else 0.2)
				b.use_collision = true
				f.room.add_child(b)
				b.global_position = me.global_position + side + Vector3(0, 1.0, 0)
				boxes.append(b)
			Input.action_press("move_right")
			next()
		8:
			if t < 3.5: return false
			Input.action_release("move_right")
			var me: FieldWalker = f.party[2]
			check(me.unstuck >= 1 and me.global_position.distance_to(f.leader.global_position) < 3.0, "a follower stuck on the terrain turns up just behind Wyr (%.1f m away)" % me.global_position.distance_to(f.leader.global_position))
			check(f.party[1].global_position.distance_to(f.leader.global_position) < 3.5, "and Albert's with them too")
			# Walking on in the open, keeping pace: nobody's moved.
			for b in boxes:
				b.queue_free()
			al_before = f.party[1].unstuck + f.party[2].unstuck
			Input.action_press("move_left")
			next()
		9:
			if t < 4.0: return false
			Input.action_release("move_left")
			check(f.party[1].unstuck + f.party[2].unstuck == al_before, "keeping pace in the open: nobody's moved")
			print("FAILS: %d" % fails)
			quit()
			return true
	return false
