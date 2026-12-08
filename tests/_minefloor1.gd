extends SceneTree
# Geldast's Coal Mines, Floor 1 (from Thiago's map): the camp's mine door
# leads into the tunnel; every door goes to a room that has the entry it
# names, and every way back lands somewhere you can stand; no enemies (it's
# strangely quiet, and the party says so); the cave's side way is jammed
# by a cart (you can look at it), the sign up in the old workings can be
# read, the old terminal by the way down is the save point (it hums so
# you can find it; it heals, not the pouch), an old air shaft with a cut rope can be looked at, and from the
# passage side Wyr pushes the cart through, which opens
# the side way for good. Walls lining the winding rooms carry their own
# "out" for the cutaway. Played fast.
var f: FieldScene
var t := 0.0
var step := 0
var fails := 0
var lines_seen: Array = []
var remarks_seen: Array = []
var sign_box := Rect2()
const ROOMS := ["res://scenes/field/rooms/mine_tunnel.tscn", "res://scenes/field/rooms/mine_cave.tscn", "res://scenes/field/rooms/mine_passage.tscn"]
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	PrologueSave.folder = "user://test_"  # (never the player's own saves)
	Engine.time_scale = 3.0
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = ROOMS[0]
	FieldScene.start_entry = "from_camp"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func decor() -> MineDecor:
	return f.room.get_node("Decor") as MineDecor
func spot(n: String) -> Vector3:
	return decor().spot(n).global_position
func walk_to(p: Vector3, facing := 0.0) -> void:
	f.leader.place(p, facing)
	f.place_party(p, facing)
func watch() -> void:
	if f.talk_ui.remark and f.talk_ui.text != "" and (remarks_seen.is_empty() or remarks_seen.back()[1] != f.talk_ui.text):
		remarks_seen.append([f.talk_ui.speaker, f.talk_ui.text])
	if f.talk_ui.waiting and f.talk_ui.text.contains("humming") and not has_meta("cam_on_screen"):
		var cam: Camera3D = f.camera
		var to: Vector3 = (decor().screen_middle() - cam.global_position).normalized()
		set_meta("cam_on_screen", cam.shot_on and (-cam.global_basis.z).dot(to) > 0.98 and cam.global_position.distance_to(decor().screen_middle()) < 2.2)
	if f.talk_ui.waiting and f.talk_ui.text.contains("NORTH WORKINGS") and sign_box == Rect2():
		var ui := f.talk_ui
		var fs := int(clampf(ui.size.y * 0.026, 15.0, 28.0))
		sign_box = ui.bottom_box(2, fs, ui.size.y * CutsceneUI.BAR_SHARE * ui.bars)
		sign_box = sign_box if sign_box.size.y > 0.0 else Rect2(0, 0, 1, 1)
		sign_box = Rect2(sign_box.position, sign_box.size) if ui.anchor == null else Rect2(-1, -1, 1, 1)
		set_meta("ui_size", ui.size)
	if f.talk_ui.waiting:
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		f.talk_ui.advance()
	if f.talk_ui.options.size() > 0:  # the terminal: save in slot 1 (over it, if asked)
		f.talk_ui.pick(0)
func said(part: String) -> bool:
	return lines_seen.any(func(l): return String(l[1]).contains(part))
func remarked(part: String) -> bool:
	return remarks_seen.any(func(l): return String(l[1]).contains(part))
func floor_under(p: Vector3) -> float:
	var space := f.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.3, 0), p + Vector3(0, -2.0, 0)))
	return float(hit["position"].y) if not hit.is_empty() else -99.0
func blocked_between(a: Vector3, b: Vector3) -> bool:
	var space := f.get_world_3d().direct_space_state
	return not space.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3(0, 0.8, 0), b + Vector3(0, 0.8, 0))).is_empty()
func _process(d) -> bool:
	t += d
	watch()
	match step:
		0:
			if t < 1.0 or f.changing: return false
			# Doors: every one leads to a room with its entry.
			var all_ok := true
			var bad := []
			var paths: Array = ROOMS + ["res://scenes/field/rooms/outskirts.tscn"]
			for path in paths:
				var room: Node = load(path).instantiate()
				for door in room.get_node("Doors").get_children():
					var target: Node = load(door.to_room).instantiate()
					if target.get_node("Entries").get_node_or_null(String(door.to_entry)) == null:
						all_ok = false
						bad.append("%s/%s -> %s" % [path.get_file(), door.name, door.to_entry])
					target.free()
				var walls := 0
				var with_out := 0
				for w in room.get_node("Geometry").get_children():
					if w.is_in_group("wall"):
						walls += 1
						if w.has_meta("out"): with_out += 1
				if path != paths.back():
					check(walls > 8 and walls == with_out, "%s: walls along the drawn outline, each knowing which way is out (%d)" % [path.get_file(), walls])
					check(room.get_node("Enemies").get_child_count() == 0, "%s: no enemies (it's strangely quiet)" % path.get_file())
					check(room.dungeon, "%s: a dungeon room (swords out)" % path.get_file())
				room.free()
			check(all_ok, "every door leads to a room with the entry it names %s" % [bad])
			var camp: Node = load("res://scenes/field/rooms/outskirts.tscn").instantiate()
			check(camp.get_node("Doors/Door_mine").to_room == ROOMS[0], "the camp's mine door leads into the tunnel")
			camp.free()
			# Every entry has floor under it.
			check(absf(floor_under(f.leader.global_position)) < 0.1, "arriving from the camp, there's floor underfoot")
			# Into the tunnel a little: Albert remarks.
			walk_to(spot("at_camp") + (spot("line_6") - spot("at_camp")).normalized() * 6.0, 0.0)
			step = 1
			t = 0.0
		1:
			if not remarked("louder") and t < 4.0: return false
			check(remarked("louder"), "a little way in, Albert finds the mine quiet")
			f.go_to(ROOMS[1], "from_tunnel")
			step = 2
			t = 0.0
		2:
			if t < 1.5 or f.changing: return false
			check(absf(floor_under(f.leader.global_position)) < 0.1, "the cave: floor underfoot on arriving")
			walk_to(f.leader.global_position + Vector3(0, 0, -4.0))
			step = 3
			t = 0.0
		3:
			if not remarked("strangely quiet") and t < 9.0: return false
			check(remarked("left where they were dropped") and remarked("strangely quiet"), "the cave: tools left where they fell; \"strangely quiet\"")
			var side := spot("at_cp_left")
			var door := spot("door_cp_left")
			check(blocked_between(side + (side - door).normalized() * 1.5, door + (door - side).normalized() * 0.6), "the side way is jammed by the cart")
			var cart := decor()._cart
			check(cart != null and cart.is_in_group("talkable") and String(cart.get_meta("examine")) == "Look", "the cart can be looked at")
			f._talk_to(cart)
			step = 4
			t = 0.0
		4:
			if f.in_scene or t < 0.3: return false
			check(said("wedged"), "it's wedged from the far side")
			f.go_to(ROOMS[2], "from_cave")
			step = 5
			t = 0.0
		5:
			if t < 1.5 or f.changing: return false
			check(absf(floor_under(f.leader.global_position)) < 0.1, "the passage: floor underfoot on arriving")
			for s in ["sign", "quiet", "lamp_0", "at_next", "at_cp_left"]:
				check(absf(floor_under(spot(s))) < 0.1, "the passage: floor at %s" % s)
			# It can be walked, end to end.
			var area: Rect2 = f.room.battle_area.grow(2.0)
			var nav := FieldNav.build(f.room, Rect2(area.position + Vector2(f.room.global_position.x, f.room.global_position.z), area.size))
			var from := f.leader.global_position
			var to_next := nav.route(from, spot("at_next"))
			var to_side := nav.route(from, spot("at_cp_left") + (spot("at_cp_left") - spot("door_cp_left")).normalized() * 1.5)
			check(not to_next.is_empty() and to_next.back().distance_to(spot("at_next")) < 0.8, "the passage can be walked from the cave's top way round to the way down (%d steps)" % to_next.size())
			check(not to_side.is_empty(), "and to the side way")
			# The sign.
			var sign: Node3D = null
			for n in root.get_tree().get_nodes_in_group("talkable"):
				if f.room.is_ancestor_of(n) and String(n.get_meta("examine", "")) == "Read":
					sign = n
			check(sign != null, "the sign can be read")
			walk_to(spot("sign") + Vector3(0, 0, 1.6), 0.0)
			step = 6
			t = 0.0
			set_meta("sign", sign)
		6:
			if t < 0.4: return false
			check(f.talk_target == get_meta("sign"), "standing at it, Confirm would read it (%s)" % f._talk_hint.text)
			check(f._talk_hint.text.ends_with(": Read"), "the prompt says Read")
			f._talk_to(get_meta("sign"))
			step = 7
			t = 0.0
		7:
			if f.in_scene or t < 0.3: return false
			check(said("NORTH WORKINGS") and said("air shafts"), "it reads in-world, and Albert ties it to the treasure hunters")
			check(lines_seen.any(func(l): return String(l[1]).contains("NORTH WORKINGS") and String(l[0]) == ""), "a sign has no speaker")
			var vp: Vector2 = get_meta("ui_size", Vector2(1600, 900))
			check(sign_box.size.y > 10.0 and sign_box.position.y > vp.y * 0.5 and sign_box.end.y <= vp.y and sign_box.position.x >= 0.0, "its words are in a box on screen, even with no letterbox (%s in %s)" % [sign_box, vp])
			# The air shaft: daylight, a cut rope.
			var shaft: Node3D = null
			for n in root.get_tree().get_nodes_in_group("talkable"):
				if f.room.is_ancestor_of(n) and n.get_meta("on_talk") == decor()._look_at_shaft:
					shaft = n
			check(shaft != null and String(shaft.get_meta("examine")) == "Look", "an old air shaft comes down in the passage, and can be looked at")
			check(shaft != null and absf(floor_under(shaft.global_position)) < 0.1 and shaft.global_position.distance_to(spot("shaft")) < 2.0, "it's in the passage's outer wall, by its spot")
			f._talk_to(shaft)
			step = 70
			t = 0.0
		70:
			if f.in_scene or t < 0.3: return false
			check(said("cut through") and said("didn't want anyone following"), "a rope cut from below: someone came in that way")
			# The save point: the old terminal by the way down.
			var term: Node3D = null
			for n in root.get_tree().get_nodes_in_group("talkable"):
				if f.room.is_ancestor_of(n) and n.get_meta("on_talk") == decor()._use_terminal:
					term = n
			check(term != null and String(term.get_meta("examine")) == "Use", "an old terminal by the way down can be used")
			check(term != null and term.global_position.distance_to(spot("terminal")) < 2.5 and absf(floor_under(term.global_position)) < 0.1, "it stands in the bottom-left chamber, against the wall")
			var hum := decor().hum
			check(hum != null and hum.playing and hum.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and hum.global_position.distance_to(term.global_position) < 1.5, "it hums (a looping sound from where it stands, so you can find it by ear)")
			check(decor().screen.text.begins_with(">"), "a cursor on its screen")
			FieldState.hp = [5, 5, 5]
			FieldState.pouch["Potion"] = 0
			FieldState.respawn_room = ""
			walk_to(term.global_position + Vector3(1.0, 0, 0.8))
			f._talk_to(term)
			step = 71
			t = 0.0
		71:
			if f.in_scene or t < 0.3: return false
			check(said("humming") and said("Stored where"), "the first time, Albert and Merlowe wonder at it")
			check(decor().screen.text.contains("SESSION STORED.\nSLOT 1.") and PrologueSave.exists("1"), "the screen types: SESSION STORED, SLOT 1 (saved in the slot picked)")
			PrologueSave.delete("1")
			check(get_meta("cam_on_screen", false), "the camera turns to the terminal's screen")
			check(not f.camera.shot_on, "and goes back to the party after")
			var sc: Label3D = decor().screen
			var font: Font = sc.font if sc.font else ThemeDB.fallback_font
			var widest := 0.0
			for text in ["> STORE SESSION_", "SESSION STORED.", "SLOT 1.", "STORAGE FAULT.", "> _"]:
				widest = maxf(widest, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sc.font_size).x * sc.pixel_size)
			var tall := font.get_height(sc.font_size) * sc.pixel_size * 3
			check(widest <= MineDecor.SCREEN_W and sc.position.x - 0.0 >= -0.25 and sc.position.x + widest <= 0.25 and sc.position.y - tall >= 0.91, "the screen's words stay on the glass (%.2f m wide, %.2f m tall)" % [widest, tall])
			check(FieldState.hp.all(func(h): return h == -1), "everyone's HP is restored")
			check(int(FieldState.pouch["Potion"]) == 0, "the pouch isn't refilled (not for now)")
			check(FieldState.respawn_room == ROOMS[2] and FieldState.respawn_entry == "from_below", "a lost fight comes back here")
			walk_to(spot("quiet"))
			step = 8
			t = 0.0
		8:
			if not remarked("rat") and t < 6.0: return false
			check(remarked("Not even a rat"), "the old workings: not even a rat")
			# The cart from behind: stuck this way too (Thiago, 23 Nov).
			var cart := decor()._cart
			check(cart != null and String(cart.get_meta("examine")) == "Look", "from the passage side, the cart's stuck too")
			f._talk_to(cart)
			step = 9
			t = 0.0
		9:
			if f.in_scene or t < 0.3: return false
			check(not FieldState.flag("mine_cart_pushed") and said("Not even a wobble"), "it won't budge: no way through")
			var side := spot("at_cp_left")
			var door := spot("door_cp_left")
			check(blocked_between(side, door + (door - side).normalized() * 0.4), "the side way stays blocked")
			f.go_to(ROOMS[1], "from_passage")
			step = 10
			t = 0.0
		10:
			if t < 1.5 or f.changing: return false
			check(f.room.scene_file_path == ROOMS[1], "back into the cave")
			check(decor()._cart != null and not decor()._solids.is_empty(), "the cart still blocks the side way")
			check(absf(floor_under(f.leader.global_position)) < 0.1, "floor underfoot")
			# Coming back down from Floor 2 (for now the test hall stands in).
			var room: Node = load(ROOMS[2]).instantiate()
			check(room.get_node("Entries/from_below") != null, "the way down has an arrival point for coming back up")
			room.free()
			print("FAILS: ", fails)
			quit()
			return true
	return false
