extends SceneTree
# Weapons away while exploring, drawn for a fight or a swing, put away after
# (Thiago, 5 Dec): Wyr's sword in the scabbard at the left hip and the shield
# on their back, Albert's book on his belt, Merlowe's staff across her back.
# Drawing and putting away are moves you see (the hand goes to where it's
# carried), and figures lying or sitting keep still (no standing sway).
var t := 0.0
var rest0 := Vector3.ZERO
var step := 0
var upper_before := Vector3.ZERO
var upper_piece: Node3D = null
var fails := 0
var f: FieldScene
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func next():
	step += 1
	t = 0.0

func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = "res://scenes/field/rooms/compound_terminal.tscn"
	FieldScene.start_entry = "from_storage"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)

func weapon(c: Combatant) -> Node3D:
	return c.get_node("Body").find_child("WeapR", true, false) as Node3D

func _process(d):
	t += d
	match step:
		0:
			if t < 0.8: return false
			var wyr: Combatant = f.party[0].figure
			var al: Combatant = f.party[1].figure
			var me: Combatant = f.party[2].figure
			check(f.room.dungeon and f.party.all(func(w): return Actor.is_sheathed(w.figure)), "exploring a dungeon: everyone's weapon away")
			var pivot := wyr.get_node("Body").find_child("ShieldPivot", true, false) as Node3D
			check(pivot != null and pivot.get_parent() == wyr.get_node("Body") and pivot.position.z > 0.25, "Wyr's shield on their back")
			# (6 Dec) The Kingdom's crest: the kite, the star's two squares and
			# stud, the ring's 12 pieces, all on the shield and moved with it.
			var pieces := WyrGear._shield(wyr)
			check(pieces.size() == 16 and pieces.all(func(p): return pivot.is_ancestor_of(p)), "the shield's 16 pieces (kite, star, ring) all on the back together (%d)" % pieces.size())
			check(weapon(wyr).position.is_equal_approx(Npc.SWORD_AT_HIP[0]), "Wyr's sword in the scabbard at the left hip")
			check(weapon(al).position.is_equal_approx(Npc.BOOK_STOWED[0]), "Albert's book on his belt")
			check(weapon(me).position.is_equal_approx(Actor.SHORT_STAFF_ON_BACK[0]) and weapon(me).position.z > 0.2, "Merlowe's staff across her back")
			# A swing: drawn first, a quick move, then the blow.
			f.swing()
			next()
		1:
			var wyr: Combatant = f.party[0].figure
			if t < 0.08:
				check(Actor.is_sheathed(wyr) and wyr.anim.extra.has("ArmR"), "a swing with the sword away: the hand goes to the hip first")
				return false
			if t < 0.6: return false
			check(not Actor.is_sheathed(wyr), "then it's out")
			check(not wyr.anim.extra.has("ArmL") or float(wyr.anim.extra["ArmL"].x) <= 0.0, "(the left arm never swings back with the shield)")
			rest0 = wyr.anim.rest["WeapR"]
			# (Thiago, 6 Dec) Put away mid-swing, drawn again, many times:
			# the sword always comes back to the same angle in the hand.
			var drift := 0.0
			for k in 6:
				var weap := wyr.get_node("Body").find_child("WeapR", true, false) as Node3D
				weap.rotation_degrees = rest0 + Vector3(35.0 * (k + 1), -20.0 * k, 50.0)  # mid-swing
				Actor.sheathe(wyr, true)
				Actor.sheathe(wyr, false)
				drift = maxf(drift, (wyr.anim.rest["WeapR"] - rest0).length())
			check(drift < 0.5, "put away mid-swing and drawn again: the sword's angle in the hand never drifts (%.2f°)" % drift)
			var pivot := wyr.get_node("Body").find_child("ShieldPivot", true, false) as Node3D
			check(pivot.get_parent() != wyr.get_node("Body"), "and the shield back on the arm")
			check(f.party.slice(1).all(func(w): return Actor.is_sheathed(w.figure)), "(the others keep theirs away)")
			next()
		2:
			if t < FieldScene.KEEP_DRAWN + 1.0: return false
			check(Actor.is_sheathed(f.party[0].figure), "a few seconds after the last swing, it's put away again")
			# Back from a fight won: out, then put away after a breath.
			f._put_away_after_fight()
			next()
		3:
			if t < 0.2: return false
			if t < 0.25:
				check(f.party.all(func(w): return not Actor.is_sheathed(w.figure)), "back from a fight: weapons still out")
				return false
			if t < 2.2: return false
			check(f.party.all(func(w): return Actor.is_sheathed(w.figure)), "then each puts theirs away")
			# Lying and sitting: no standing sway, no walking swing.
			var wyr: Combatant = f.party[0].figure
			# (6 Dec) The sword arm hangs straight with the sword away, and
			# goes back to its grip when it's drawn.
			Actor.sheathe(wyr, true)
			# (9 Dec: by laying its pieces out as the left arm's, not an offset.)
			var hanging: bool = wyr.has_meta("sword_arm_built") and not wyr.anim.relax.has("ArmR")
			Actor.sheathe(wyr, false)
			check(hanging and not wyr.has_meta("sword_arm_built"), "Wyr's sword arm: hanging straight with the sword away, back to the grip drawn")
			Actor.lie(wyr)
			check(wyr.anim.still and not wyr.anim._base_pose().has("ArmL"), "lying down: the arms don't sway as if standing")
			var rng := RandomNumberGenerator.new()
			var none := true
			for k in 20:
				none = none and IdlePoses.play_random(wyr, rng).is_empty()
			Actor.gesture(wyr, Actor.TALK)
			check(none and wyr.anim._seq.is_empty(), "lying down: no idle poses, no talking gestures (6 Dec: hands behind the head)")
			Actor.lie(wyr, false)
			check(not wyr.anim.still, "(and back to normal)")
			Actor.sit(wyr, true, 0.12)
			var l: Vector3 = wyr.anim.extra.get("ShinL", Vector3.ZERO)
			check(wyr.anim.still and l.x > 60.0, "sitting on the floor: knees drawn up (shin bent %.0f°)" % l.x)
			Actor.sit(wyr, false)
			# A scene straight after the fight: they still put them away
			# (6 Dec), unless it says there's danger.
			for w in f.party:
				Actor.sheathe(w.figure, false)
			f.in_scene = true
			f._put_away_after_fight()
			# Albert and Merlowe as scene figures (the bus, the mine, the
			# camp at night): weapons put away too.
			next()
		4:
			if t < 2.2: return false
			check(f.party.all(func(w): return Actor.is_sheathed(w.figure)), "a scene straight after a fight: weapons put away all the same")
			# A scene that drew them (the chase) ends with no fight after:
			# put away again.
			for w in f.party:
				Actor.draw_weapon(w.figure, true, 0.1)
			f.scene_end()
			next()
		5:
			if t < 2.4: return false
			check(f.party.all(func(w): return Actor.is_sheathed(w.figure)), "a scene that drew them ends, no fight after: Albert and Merlowe (and Wyr) put theirs away")
			f.in_scene = false
			# (9 Dec) Wyr's sword arm is built bent round the sword: put away,
			# its pieces hang like the left arm's (mirrored); drawn, back.
			var wf: Combatant = f.party[0].figure
			var right := Actor._arm_parts(wf.anim.joints["ArmR"], wf.anim.joints["ForearmR"])
			var left := Actor._arm_parts(wf.anim.joints["ArmL"], wf.anim.joints["ForearmL"])
			var mirrored := right.size() == 5 and left.size() == 5
			for i in right.size():
				var rp: Vector3 = right[i].position
				var lp: Vector3 = left[i].position
				mirrored = mirrored and rp.distance_to(Vector3(-lp.x, lp.y, lp.z)) < 0.001
			check(mirrored and wf.has_meta("sword_arm_built"), "sword away: Wyr's right arm hangs like the left (its pieces mirrored)")
			upper_before = (wf.get_meta("sword_arm_built") as Array)[0].origin
			upper_piece = right[0]
			Actor.draw_weapon(wf, true, 0.0)
			next()
		6:
			if t < 1.0: return false
			var wf: Combatant = f.party[0].figure
			check(not wf.has_meta("sword_arm_built") and upper_piece.position.distance_to(upper_before) < 0.001, "drawn: the sword arm built round the sword again")
			f.in_scene = false
			print("FAILS: %d" % fails)
			quit()
	return false
