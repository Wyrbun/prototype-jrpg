extends SceneTree
# The Outskirts camp's goings-on (field): arriving, the driver goes to the
# transport, the Captain walks to the plane and the soldiers he passes
# salute (not the guards or patrols), the transport leaves; heading north,
# the quartermaster gives the pouch (talking to him refills it); at the
# mine the guards stop the party and brief it, two soldiers come in from
# the road (one wounded), those off duty run to them and two go out to
# look; then everyone has new lines and the mine is open. Played fast.
var f: FieldScene
var decor: OutskirtsDecor
var t := 0.0
var step := 0
var fails := 0
var lines_seen: Array = []
var saluted := {}
var talk_marker_seen := false
var balloon_story := false
var balloon_chat := false
var shout_bottom := false
var walked_into := {}
var off_screen := {}
var pressed_talk := false
var small_seen := false
var fire_talk_seen := false
var group_untalkable := false
var pouch_meet := {}
var pouch_heads: Array = []
var guards_facing := {}
var helped_steps := 0
var alone_steps := 0
var wounded_yaw := 0.0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	Engine.time_scale = 4.0
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = FieldScene.OUTSKIRTS
	FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func advance_lines() -> void:
	if f.talk_ui.waiting:
		var ui := f.talk_ui
		for key in ["say-so", "came in on"]:
			if ui.text.contains(key) and not guards_facing.has(key):
				var middle := Vector3.ZERO
				for w in f.party:
					middle += w.global_position
				middle /= f.party.size()
				var worst := 1.0
				for g in [decor.soldiers["guard_w"], decor.soldiers["guard_e"]]:
					var to: Vector3 = middle - g.global_position
					to.y = 0.0
					var fwd: Vector3 = -g.global_transform.basis.z
					fwd.y = 0.0
					worst = minf(worst, fwd.normalized().dot(to.normalized()))
				guards_facing[key] = worst
		if ui.text.contains("Use what you must") and pouch_heads.is_empty():
			pouch_heads = f.party.map(func(w): return absf(float(w.figure.anim.extra.get("Head", Vector3.ZERO).y)))
		if ui.text.contains("field pouch") and pouch_meet.is_empty():
			var qm: Node3D = decor.soldiers["quartermaster"]
			var to_qm: Vector3 = qm.global_position - f.leader.global_position
			to_qm.y = 0.0
			var qm_fwd := -qm.global_transform.basis.z
			pouch_meet = {
				"qm_moved": qm.global_position.distance_to(OutskirtsDecor.SOLDIER_SPOTS["quartermaster"][0]),
				"apart": to_qm.length(),
				"wyr_faces": f.leader.flat_forward().dot(to_qm.normalized()),
				"qm_faces": Vector3(qm_fwd.x, 0, qm_fwd.z).normalized().dot(-to_qm.normalized()),
			}
		if ui.text.contains("field pouch") and ui.anchor != null and ui.bars > 0.9 and not f.camera.is_position_behind(ui.anchor.global_position):
			balloon_story = true
		if ui.text.contains("Topped up") and ui.anchor != null and ui.bars < 0.01:
			balloon_chat = true
		if ui.anchor and f.in_scene:
			var head: Vector3 = ui.anchor.global_position + Vector3(0, ui.anchor_lift, 0)
			var on := not f.camera.is_position_behind(head)
			var tip := f.camera.unproject_position(head) if on else Vector2(-999, -999)
			var vp := f.get_viewport().get_visible_rect().size
			if not (on and tip.x > 0 and tip.x < vp.x and tip.y > 0 and tip.y < vp.y):
				off_screen[ui.speaker] = tip
		if ui.speaker == "???" and ui.anchor == null:
			shout_bottom = true
		var who: String = f.talk_ui.speaker
		lines_seen.append([who, f.talk_ui.text])
		f.talk_ui.advance()
func walk_to(p: Vector3) -> void:
	f.leader.place(p, 0.0)
	f.place_party(p, 0.0)
var door_open_for_captain := false
var door_shut_behind := false
var door_open_for_driver := false
var door_checked := false
func _process(d) -> bool:
	t += d / Engine.time_scale
	if t > 150.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	advance_lines()
	if f.chatter_ui.text != "" and f.chatter_ui.small and f.chatter_ui.speaker == "" and not f.in_scene:
		small_seen = true
		if f.chatter_ui.text.contains("What happened out there"):
			fire_talk_seen = true
	if decor and decor.wounded and decor.wounded.has_meta("chatting"):
		var tgt := f._find_talk_target()
		group_untalkable = tgt == null or not tgt.has_meta("chatting")
	if decor == null and f and is_instance_valid(f) and f.room and f.room.has_node("Decor"):
		decor = f.room.get_node("Decor") as OutskirtsDecor  # (from the first frame: the door opens at once)
	# The barracks door: open as the driver comes out and as the Captain
	# goes in, shut behind him (6 Dec).
	if decor and decor.door:
		var open: bool = decor.door.rotation_degrees.y < -60.0
		if open and decor.captain and decor.captain.visible and decor.captain.global_position.distance_to(OutskirtsDecor.BARRACKS_DOOR) < 1.5:
			door_open_for_captain = true
		if door_open_for_captain and decor.captain and not decor.captain.visible and absf(decor.door.rotation_degrees.y) < 1.0:
			door_shut_behind = true
		if open and is_instance_valid(decor.driver) and decor.driver.visible and decor.driver.global_position.distance_to(OutskirtsDecor.BARRACKS_DOOR) < 1.5:
			door_open_for_driver = true
	# Nobody walks through anything.
	if decor and decor.nav:
		for c in decor.get_children():
			if c is Combatant and c.visible and not c.has_meta("seated") and not c.has_meta("to_seat") and not c.has_meta("through_door") and decor.nav.inside_obstacle(c.global_position, 0.0):
				walked_into[c.name] = c.global_position
	match step:
		0:
			if t < 0.5: return false
			decor = f.room.get_node("Decor") as OutskirtsDecor
			check(f.room.name == "Outskirts" and decor.field == f, "the camp's decor runs on the field")
			check(f.leader.global_position.distance_to(Vector3(11.2, 0, 14.0)) < 0.3, "the party starts beside the transport")
			check(is_instance_valid(decor.driver) and decor.bus != null, "someone comes out of the plane; the transport is parked")
			step = 1
		1:
			# The Captain's walk: who salutes.
			for key in decor.soldiers:
				var c: Combatant = decor.soldiers[key]
				if c.anim and not c.anim._seq.is_empty() and c.anim._seq == Actor.SALUTE:
					saluted[key] = true
			if decor.captain and decor.captain.visible or decor.bus != null:
				return false
			check(saluted.has("idle_1") and saluted.has("idle_2") and saluted.has("quartermaster"), "soldiers near the Captain stop and salute (%s)" % [saluted.keys()])
			check(not saluted.has("guard_w") and not saluted.has("guard_e") and not saluted.has("patrol_w") and not saluted.has("patrol_e"), "those on guard duty don't")
			check(decor.bus == null, "the transport has left")
			check(not is_instance_valid(decor.driver), "the driver's in the cab, gone with it")
			check(door_open_for_driver, "the barracks door opens for the driver coming out")
			var over_door := false
			for w in decor.barracks.get_children():
				if String(w.name).begins_with("WindowCamp") and absf(w.position.z - (OutskirtsDecor.DOOR_HINGE.z + 0.5)) < 0.75:
					over_door = true
			check(not over_door and decor.barracks.get_children().filter(func(w): return String(w.name).begins_with("WindowCamp")).size() == 4, "no window over the door (four along that side)")
			# The door follows the hull's curve (6 Dec): every strip of it,
			# shut, sits just outside the hull, none hanging off it.
			var worst := 0.0
			for strip in decor.door.get_children():
				var at: Vector3 = (strip as Node3D).position + OutskirtsDecor.DOOR_HINGE  # (as if shut)
				var r := Vector2(at.x, at.y - 1.6).length()
				worst = maxf(worst, absf(r - 1.61))
			check(decor.door.get_child_count() >= OutskirtsDecor.DOOR_STRIPS and worst < 0.08, "the door follows the hull's curve (%.2f m off at most)" % worst)
			check(door_open_for_captain, "and for the Captain going in")
			# Near someone: the talk marker.
			walk_to(decor.soldiers["idle_1"].global_position + Vector3(0, 0, 1.4))
			step = 2
			t = 0.0
		2:
			if t < 0.3: return false
			if not door_checked:
				door_checked = true
				check(door_shut_behind, "the door shuts behind the Captain")
			if f.talk_target != null:
				talk_marker_seen = true
			check(talk_marker_seen and f._talk_marker.visible, "near someone, a marker shows who you'd talk to")
			check(f._talk_hint.visible and f._talk_hint.text.ends_with(": Talk"), "and a prompt says which button talks (%s)" % f._talk_hint.text)
			# Pressing Confirm (the key itself) talks to them.
			set_meta("idle1_yaw", decor.soldiers["idle_1"].rotation.y)
			var ev := InputEventAction.new()
			ev.action = "confirm"
			ev.pressed = true
			Input.parse_input_event(ev)
			step = 20
			t = 0.0
		20:
			if t < 0.2: return false
			var up := InputEventAction.new()
			up.action = "confirm"
			up.pressed = false
			Input.parse_input_event(up)
			if f.in_scene:
				pressed_talk = true
				return false
			check(pressed_talk and lines_seen.any(func(l): return String(l[1]).contains("Fair, but hard")), "pressing Confirm starts the chat")
			step = 24
			t = 0.0
		24:
			if t < 0.8: return false
			var yaw_was: float = get_meta("idle1_yaw")
			var yaw_now: float = decor.soldiers["idle_1"].rotation.y
			check(absf(wrapf(yaw_now - yaw_was, -PI, PI)) < 0.05, "after the chat he turns back the way he was facing")
			var straight := true
			for w in f.party:
				if Face.of(w.figure) and Face.of(w.figure)._look_want != Vector2.ZERO:
					straight = false
			check(straight, "and the party isn't left looking off to the side")
			# Come close to someone: a line of small talk, and they can still
			# be talked to.
			walk_to(decor.soldiers["fire_2"].global_position + Vector3(1.6, 0, 1.6))
			step = 23
			t = 0.0
		23:
			if f.chatter_ui.text == "" and t < 3.0: return false
			check(f.chatter_ui.text != "" and f.chatter_ui.small and f.chatter_ui.speaker == "" and not f.in_scene, "close by, someone says a line of small talk (no name, a small balloon): %s" % f.chatter_ui.text)
			check(not f.talk_ui.waiting and not f.in_scene, "the game goes on")
			# Off towards the edge: walk into the west fence.
			walk_to(Vector3(-16.6, 0, 4.0))
			Input.action_press("move_left")
			step = 21
			t = 0.0
		21:
			if not f.talk_ui.remark and t < 4.0: return false
			Input.action_release("move_left")
			check(f.talk_ui.remark and (f.talk_ui.speaker == "Albert" or f.talk_ui.speaker == "Merlowe") and not f.in_scene, "pushing at the camp's edge, Albert or Merlowe calls Wyr back (%s: %s)" % [f.talk_ui.speaker, f.talk_ui.text])
			check(f.talk_ui.anchor != null and not f.talk_ui.waiting, "in a passing balloon; the game goes on")
			step = 22
			t = 0.0
		22:
			if t < 4.0: return false
			check(not f.talk_ui.remark and f.talk_ui.text == "", "it clears by itself")
			check(f.party.all(func(w): return Face.of(w.figure) == null or Face.of(w.figure)._look_want == Vector2.ZERO), "and the caller looks ahead again")
			# Head north: the quartermaster calls.
			walk_to(Vector3(4.0, 0, 0.2))
			step = 3
			t = 0.0
		3:
			if not FieldState.flag("pouch_given") or f.in_scene or decor.busy:
				return false
			check(lines_seen.any(func(l): return l[0] == "Quartermaster" and String(l[1]).contains("field pouch")), "the quartermaster explains the field pouch")
			check(pouch_meet.get("qm_moved", 9.0) < 0.3, "he stays by his crates (moved %.2f m)" % pouch_meet.get("qm_moved", 9.0))
			check(pouch_meet.get("apart", 9.0) < 2.4 and pouch_meet.get("wyr_faces", -1.0) > 0.8, "the party walks over to him and faces him (%s)" % [pouch_meet])
			check(pouch_meet.get("qm_faces", -1.0) > 0.8, "and he faces them")
			check(not pouch_heads.is_empty() and pouch_heads.max() < 20.0, "looking at him, not off to the side (head turns %s)" % [pouch_heads])
			check(not lines_seen.any(func(l): return String(l[1]).to_lower().contains("press") or String(l[1]).contains("button") or String(l[1]).contains("menu")), "in-world words only")
			FieldState.pouch["Potion"] = 1
			step = 40
			t = 0.0
		40:
			if t < 0.6: return false
			f._talk_to(decor.soldiers["quartermaster"])
			step = 4
			t = 0.0
		4:
			if f.in_scene or t < 0.3: return false
			check(int(FieldState.pouch["Potion"]) == 3 and lines_seen.back()[1].contains("Topped up"), "talking to him again refills the pouch")
			check(balloon_story, "lines pop up in a balloon over the speaker; a story scene has the letterbox")
			check(balloon_chat, "a plain chat: a balloon, no letterbox")
			walk_to(Vector3(0.0, 0, -8.6))
			step = 5
			t = 0.0
		5:
			if not FieldState.flag("mine_briefing"):
				return false
			if decor.wounded and decor.wounded.position.z > 13.5:
				return false
			if f.in_scene or decor.busy:
				return false
			check(lines_seen.any(func(l): return l[0] == "Senior Guard" and String(l[1]).contains("Captain's say-so")), "the guards stop the party at the mine")
			check(guards_facing.get("say-so", -1.0) > 0.85, "both guards face the party as they stop it (%.2f)" % guards_facing.get("say-so", -1.0))
			check(guards_facing.get("came in on", -1.0) > 0.85, "and again after the wounded come in (%.2f)" % guards_facing.get("came in on", -1.0))
			check(lines_seen.any(func(l): return l[0] == "Wounded Soldier"), "the wounded soldier arrives with the other")
			check(shout_bottom, "a shout from someone not on screen shows in the bottom bar")
			check(decor.wounded.get_meta("look").get("wounded"), "he's bandaged")
			step = 50
			t = 0.0
		50:
			# Helped to the fire; you turn round to watch (the talk waits till
			# they're on screen); not talkable till done.
			if t > 1.0 and not get_meta("turned", false):
				set_meta("turned", true)
				walk_to(Vector3(-3.0, 0, 9.0))
				f.leader.facing = 0.0
			# (Thiago, 5 Dec) The helper walks him over, at his side.
			if decor.wounded.has_meta("chatting") and decor.wounded.position.distance_to(OutskirtsDecor.FIRE_SEATS["wounded"][0]) > 1.0 and decor.wounded.position.z < 12.0:
				if decor.helper.position.distance_to(decor.wounded.position) < 0.8:
					helped_steps += 1
				else:
					alone_steps += 1
			if decor.wounded.has_meta("chatting") and t < 120.0:
				return false
			check(helped_steps > 30 and alone_steps == 0, "the other walks the wounded to the fire at his side (%d with, %d alone)" % [helped_steps, alone_steps])
			check(fire_talk_seen, "they talk it over on the way (once you can see them)")
			check(group_untalkable, "while they talk among themselves, they can't be talked to")
			check(decor.wounded.has_meta("seated") and decor.wounded.position.distance_to(OutskirtsDecor.FIRE_SEATS["wounded"][0]) < 0.3, "the wounded sits by the fire")
			check(decor.helper.has_meta("seated"), "the other too")
			walk_to(decor.wounded.global_position + Vector3(0, 0, 1.3))
			wounded_yaw = decor.wounded.rotation.y
			step = 51
			t = 0.0
		51:
			if t < 0.4: return false
			if not get_meta("talked_wounded", false):
				check(f.talk_target == decor.wounded or f.talk_target == decor.helper or f.talk_target in decor.soldiers.values(), "once they're done, they can be talked to")
				# Talking to the wounded: he stays as he sits, only his head
				# turns (and not far).
				set_meta("talked_wounded", true)
				f._talk_to(decor.wounded)
				return false
			if f.in_scene and t < 20.0: return false
			check(absf(wrapf(decor.wounded.rotation.y - wounded_yaw, -PI, PI)) < 0.01 and Face.of(decor.wounded).max_turn <= 40.0,
				"talked to, the wounded doesn't turn round: his head only, not far")
			step = 6
			t = 0.0
		6:
			if t < 4.0: return false
			check(not decor.soldiers["fire_1"].visible and not decor.soldiers["idle_2"].visible, "two went out down the road (faded out)")
			check(decor.soldiers["fire_2"].position.distance_to(decor.wounded.position) < 2.5, "others are round the wounded")
			check(decor.soldiers["guard_w"].visible and decor.soldiers["guard_w"].position.distance_to(OutskirtsDecor.SOLDIER_SPOTS["guard_w"][0]) < 0.3, "the guards are back at their posts")
			check(not (decor.soldiers["fire_2"].get_meta("on_talk") as Callable).is_null(), "people have new things to say")
			f.go_to(FieldScene.PROLOGUE_ROOM, FieldScene.PROLOGUE_ENTRY)
			step = 7
			t = 0.0
		7:
			if t < 2.0: return false
			check(f.room.name == "TestHall", "the mine's open")
			check(walked_into.is_empty(), "nobody walked through anything (%s)" % [walked_into])
			check(off_screen.is_empty(), "everyone who speaks in a scene is on screen, Albert and Merlowe too (off: %s)" % [off_screen])
			Engine.time_scale = 1.0
			print("FAILS: ", fails)
			quit()
			return true
	return false
