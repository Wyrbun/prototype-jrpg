extends SceneTree
# Geldast's Coal Mines, Floor 2 (from Thiago's drawing), so far: the way
# down from Floor 1 arrives here and goes back up; every door leads to a
# room with the entry it names; walls each know which way is out; no
# enemies; floor under every arrival; the party remarks on the cut stone;
# the rubble with the body and the backpack (the Bottomless Marble Bag);
# the hall's west door is shut (it can be looked at) until the puzzle opens
# it; the marble puzzle (the Use Tool button throws; Confirm stays the
# sword; people can't pass the bars or the hole; holding Use Tool shows
# the aim line, and a throw roughly at the hole goes straight in; one
# plate behind the hole, one fed by the groove all the way round the room,
# one on the party's side to step on;
# the room twice the drawn size;
# all three open the hall's door); the Mysterious Door in the hunters'
# room. Played fast.
var f: FieldScene
var t := 0.0
var step := 0
var fails := 0
var lines_seen: Array = []
var remarks_seen: Array = []
const R := "res://scenes/field/rooms/"
const ROOMS := ["mine2_arrival", "mine2_hall", "mine2_puzzle", "mine2_hunters"]
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	Engine.time_scale = 3.0
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = R + "mine2_arrival.tscn"
	FieldScene.start_entry = "from_above"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func decor() -> Mine2Decor:
	return f.room.get_node("Decor") as Mine2Decor
func spot(n: String) -> Vector3:
	return decor().spot(n).global_position
func walk_to(p: Vector3, facing := 0.0) -> void:
	f.leader.place(p, facing)
	f.place_party(p, facing)
## (6 Dec) How close any two of the party came in the bag scene.
var closest_in_scene := INF
func watch() -> void:
	if step == 2 and f.in_scene:
		for i in f.party.size():
			for j in range(i + 1, f.party.size()):
				var a: Vector3 = f.party[i].global_position
				var b: Vector3 = f.party[j].global_position
				closest_in_scene = minf(closest_in_scene, Vector2(a.x - b.x, a.z - b.z).length())
	if f.talk_ui.remark and f.talk_ui.text != "" and (remarks_seen.is_empty() or remarks_seen.back()[1] != f.talk_ui.text):
		remarks_seen.append([f.talk_ui.speaker, f.talk_ui.text])
	if f.talk_ui.waiting:
		lines_seen.append([f.talk_ui.speaker, f.talk_ui.text])
		f.talk_ui.advance()
func said(part: String) -> bool:
	return lines_seen.any(func(l): return String(l[1]).contains(part))
func remarked(part: String) -> bool:
	return remarks_seen.any(func(l): return String(l[1]).contains(part))
func floor_under(p: Vector3) -> float:
	var hit := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.3, 0), p + Vector3(0, -2.0, 0)))
	return float(hit["position"].y) if not hit.is_empty() else -99.0
func blocked_between(a: Vector3, b: Vector3) -> bool:
	return not f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3(0, 0.8, 0), b + Vector3(0, 0.8, 0))).is_empty()
func talkable(action: Callable) -> Node3D:
	for n in root.get_tree().get_nodes_in_group("talkable"):
		if f.room.is_ancestor_of(n) and n.get_meta("on_talk") == action:
			return n
	return null
func _process(d) -> bool:
	t += d
	watch()
	match step:
		0:
			if t < 1.0 or f.changing: return false
			var bad := []
			for nm in ROOMS:
				var room: Node = load(R + nm + ".tscn").instantiate()
				for door in room.get_node("Doors").get_children():
					var target: Node = load(door.to_room).instantiate()
					if target.get_node("Entries").get_node_or_null(String(door.to_entry)) == null:
						bad.append("%s/%s" % [nm, door.name])
					target.free()
				var walls := 0
				var with_out := 0
				for w in room.get_node("Geometry").get_children():
					if w.is_in_group("wall"):
						walls += 1
						if w.has_meta("out"): with_out += 1
				check(walls > 4 and walls == with_out, "%s: walls along the drawn outline, each knowing which way is out (%d)" % [nm, walls])
				check(room.get_node("Enemies").get_child_count() == 0 and room.dungeon, "%s: a dungeon room, no enemies" % nm)
				room.free()
			check(bad.is_empty(), "every door leads to a room with the entry it names %s" % [bad])
			var passage: Node = load(R + "mine_passage.tscn").instantiate()
			check(passage.get_node("Doors/Door_next").to_room == R + "mine2_arrival.tscn", "Floor 1's way down arrives on Floor 2")
			passage.free()
			check(absf(floor_under(f.leader.global_position)) < 0.1, "arriving from Floor 1: floor underfoot")
			# It can be walked: to the cave-in and up to the hall.
			var area: Rect2 = f.room.battle_area.grow(2.0)
			var nav := FieldNav.build(f.room, area)
			var to_pack := nav.route(f.leader.global_position, spot("backpack") + Vector3(-1.0, 0, 0))
			var to_hall := nav.route(f.leader.global_position, spot("at_south"))
			var walkable := func(a: Vector3, b: Vector3, route: Array) -> bool:
				return route.back().distance_to(b) < 1.0 and (route.size() > 1 or nav.clear(a, b))
			check(walkable.call(f.leader.global_position, spot("backpack") + Vector3(-1.0, 0, 0), to_pack), "the arrival room can be walked to the cave-in")
			check(walkable.call(f.leader.global_position, spot("at_south"), to_hall), "and up the corridor to the hall")
			walk_to(f.leader.global_position + Vector3(0, 0, -4.0))
			step = 1
			t = 0.0
		1:
			if not remarked("Or the way into them") and t < 16.0: return false
			check(remarked("someone cut these") and remarked("opened up recently"), "the party sees the stone's been cut, and opened recently")
			# Walking up to the dead hunter's pack starts the scene (Thiago,
			# 5 Dec: a scene, and a jingle as the bag's picked up).
			check(decor()._pack != null and decor()._bag != null and decor()._bag.visible, "the pack by the rubble, the marble bag beside it")
			walk_to(decor()._pack.global_position + Vector3(-1.8, 0, 0))
			# (Behind Wyr, not all on one spot as a teleport leaves them.)
			f.party[1].place(f.leader.global_position + Vector3(-1.0, 0, 0.7), 0.0)
			f.party[2].place(f.leader.global_position + Vector3(-1.0, 0, -0.7), 0.0)
			step = 2
			t = 0.0
		2:
			if not f.in_scene and not FieldState.flag("marble_bag") and t < 12.0: return false
			if f.in_scene or t < 0.3: return false
			check(not decor()._bag.visible and Sfx.recent.has("item_get"), "the bag's picked up, and the jingle plays")
			check(said("Got the Bottomless Marble Bag."), "told in the text box (6 Dec), waiting for a press")
			# (Thiago, 5 Dec) Albert picks it up first, in hand as he talks
			# about taking a marble out, then hands it to Wyr.
			check(closest_in_scene > 0.5, "nobody walks through anybody in the scene (closest %.2f m)" % closest_in_scene)
			check(decor().bag_picked_by == "albert" and decor().bag_held_for_line, "Albert picks it up and holds it for his line, then hands it to Wyr")
			var al_line := lines_seen.find(lines_seen.filter(func(l): return String(l[1]).contains("still full"))[0])
			var bag_line := lines_seen.find(lines_seen.filter(func(l): return String(l[1]).contains("bag of marbles"))[0])
			check(bag_line >= 0 and al_line == bag_line + 1, "his line comes right after Merlowe spots the bag")
			check(said("someone under the rocks") and said("can't tell much from a hand"), "someone under the rubble; they can't tell who from a hand")
			check(FieldState.flag("marble_bag") and said("still full"), "the Bottomless Marble Bag")
			check(FieldState.tools.is_empty(), "not of use yet (it comes up in the puzzle room)")
			check(decor()._pack != null and not f.in_scene, "and the scene's over")
			f.go_to(R + "mine2_hall.tscn", "from_south")
			step = 3
			t = 0.0
		3:
			if t < 1.5 or f.changing: return false
			check(absf(floor_under(f.leader.global_position)) < 0.1, "the hall: floor underfoot")
			var west := spot("at_west")
			var door := spot("door_west")
			check(blocked_between(west + (west - door).normalized() * 1.5, door + (door - west).normalized() * 0.6), "the hall's west door is shut")
			var slab := talkable(decor()._door_shut)
			check(slab != null and String(slab.get_meta("examine")) == "Look", "it can be looked at")
			f._talk_to(slab)
			step = 4
			t = 0.0
		4:
			if f.in_scene or t < 0.3: return false
			check(said("grooves") and said("something over there"), "no handle, no keyhole: grooves running east")
			decor().open_door()
			step = 5
			t = 0.0
		5:
			if t < 2.5: return false
			var west := spot("at_west")
			var door := spot("door_west")
			check(FieldState.flag("mine2_puzzle_solved") and not blocked_between(west, door + (door - west).normalized() * 0.4), "solving the puzzle sinks it into the floor: the way west is open")
			check(talkable(decor()._door_shut) == null, "nothing to look at there now")
			f.go_to(R + "mine2_hunters.tscn", "from_hall")
			step = 6
			t = 0.0
		6:
			if t < 1.5 or f.changing: return false
			check(absf(floor_under(f.leader.global_position)) < 0.1, "the hunters' room: floor underfoot")
			var door_found := false
			for m in decor().find_children("*", "MeshInstance3D", true, false):
				if (m as Node3D).global_position.distance_to(spot("mystery_door")) < 3.5 and (m as MeshInstance3D).mesh is CylinderMesh and ((m as MeshInstance3D).mesh as CylinderMesh).radial_segments == 12:
					door_found = true
			check(door_found, "the Mysterious Door, with its round seal, in the west wall")
			f.go_to(R + "mine2_hall.tscn", "from_west")
			step = 7
			t = 0.0
		7:
			if t < 1.5 or f.changing: return false
			check(decor()._door != null and decor()._door.position.y < -2.0, "back in the hall, the door's still open")
			# (Unsolve it, to play the puzzle for real.)
			FieldState.set_flag("mine2_puzzle_solved", false)
			f.go_to(R + "mine2_puzzle.tscn", "from_hall")
			step = 8
			t = 0.0
		8:
			if t < 1.5 or f.changing: return false
			check(absf(floor_under(f.leader.global_position)) < 0.1, "the puzzle room: floor underfoot")
			var dec := decor()
			check(dec.plates.size() == 3 and not dec.plates.any(func(p): return p[2]), "three plates, none pressed")
			check(f.room.battle_area.size.y > 26.0, "the puzzle room is twice the drawn size (%.0f m deep)" % f.room.battle_area.size.y)
			check(f._room_confirm_verb() == "" and not f._talk_hint.visible, "Confirm stays the sword here")
			# People can't get through the bars.
			var area: Rect2 = f.room.battle_area.grow(2.0)
			var nav := FieldNav.build(f.room, area)
			var c := spot("centre")
			check(nav.grid.get_id_path(nav._cell(c + Vector3(-3, 0, 0)), nav._cell(c + Vector3(9.0, 0, 0))).is_empty(), "nobody walks through the bars to the plates")
			# (8 Dec) A wire mesh behind the bars: a marble rolled straight
			# between two posts meets it.
			var gap_ray := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
					f.room.to_global(c + Vector3(0.0, 0.06, 0.0)), f.room.to_global(c + Vector3(5.0, 0.06, 0.0))))
			check(not gap_ray.is_empty() and String(gap_ray["collider"].name) == "BarsMesh", "a mesh behind the bars stops a marble between them")
			# (8 Dec) And a grate over the groove all the way round: the funnel's
			# the only way in.
			var grates: Array = f.room.find_children("GrooveGrate*", "", true, false)
			var funnel_at: Vector3 = f.room.to_global(c + Mine2Decor.GROOVE[0])
			check(grates.size() == Mine2Decor.GROOVE.size() - 1 and grates.all(func(g): return Vector2(g.global_position.x - funnel_at.x, g.global_position.z - funnel_at.z).length() > 0.5),
				"a grate over every stretch of the groove, the funnel left open (%d)" % grates.size())
			check(nav.grid.get_id_path(nav._cell(c + Vector3(1.5, 0, 5.0)), nav._cell(c + Vector3(6.5, 0, 5.0))).is_empty(), "or through the hole")
			check(not get_nodes_in_group("marble_plate").any(func(p): return (p.global_position - (f.room.global_position + c + Vector3(-4, 0, -6))).length() < 1.0), "the plate on our side isn't a marble's")
			# Standing a little off the line to the hole, facing east.
			walk_to(c + Vector3(0, 0, 4.0), -PI / 2.0)
			step = 80
			t = 0.0
		80:
			if t < 0.6 or f.in_scene: return false
			if not said("A marble might"):
				if t < 8.0: return false
			check(said("A marble might"), "the party sees the plates are out of reach (but not for a marble)")
			# (Thiago, 5 Dec) A small scene: the camera to the hole and round
			# the groove, then back.
			check(decor().groove_tour_done and not f.in_scene and not f.camera.shot_on, "a small scene: the camera follows the groove round the floor, then back to the party")
			if not FieldState.tools.has("marble_bag") or f.tools._panel.text == "":
				if t < 25.0: return false
			check(FieldState.tools == ["marble_bag"] and f.tools.held() == "marble_bag" and said("never runs out"), "then the bag comes up: now it's a tool, in hand")
			check(f.tools._panel.visible and f.tools._panel.text.contains("Marble Bag") and f.tools._panel.text.begins_with(Keybinds.fill("{tool}")), "the tool panel shows the bag and its button (%s)" % f.tools._panel.text)
			# Use Tool (the button itself), held: the aim line.
			var ev := InputEventAction.new()
			ev.action = "use_tool"
			ev.pressed = true
			Input.parse_input_event(ev)
			step = 81
			t = 0.0
		81:
			if t < 0.3: return false
			var dots: Array = f.tools._dots.filter(func(d): return d.visible)
			check(f.tools.aiming and dots.size() > 8, "holding Use Tool shows the aim line (%d dots)" % dots.size())
			var past := dots.any(func(d): return d.global_position.x > f.room.global_position.x + spot("centre").x + 4.0)
			check(past, "it goes in at the hole and on through, though Wyr faces a little off")
			check(f.tools.marbles.is_empty(), "nothing thrown while it's held")
			var up := InputEventAction.new()
			up.action = "use_tool"
			up.pressed = false
			Input.parse_input_event(up)
			step = 82
			t = 0.0
		82:
			if t < 0.2: return false
			if not has_meta("let_go"):
				set_meta("let_go", true)
				check(not f.tools.aiming and not f.tools._dots.any(func(d): return d.visible), "letting go throws, and the line's gone")
			if not decor().plates[1][2] and t < 4.0: return false
			check(decor().plates[1][2] and not decor().plates[2][2], "through the hole: its plate goes down")
			# Into the groove's funnel (roughly north of here), round the room.
			var c := spot("centre")
			var from: Vector3 = f.room.global_position + c + Vector3(0.8, 0.06, -9.5)
			f.tools.throw_marble(from, f.tools.aim_dir(from, Vector3(0.15, 0, -1)))
			step = 85
			t = 0.0
		85:
			if not decor().plates[2][2] and t < 16.0: return false
			check(decor().plates[2][2] and t > 6.0, "the groove takes it all the way round the room to the third plate (%.1f s)" % t)
			check(not FieldState.flag("mine2_puzzle_solved"), "two down, not yet solved")
			# And the one on our side: stood on.
			walk_to(spot("centre") + Vector3(-4.0, 0, -6.0), 0.0)
			step = 86
			t = 0.0
		86:
			if not FieldState.flag("mine2_puzzle_solved") and t < 3.0: return false
			check(decor().plates[0][2], "standing on the near plate presses it (and it stays down)")
			check(FieldState.flag("mine2_puzzle_solved"), "all three: solved")
			step = 83
			t = 0.0
		83:
			if (f.in_scene or not said("Something moved")) and t < 8.0: return false
			check(said("That's all three") and said("Something moved"), "they hear something move back in the hall")
			f.go_to(R + "mine2_hall.tscn", "from_east")
			step = 84
			t = 0.0
		84:
			if t < 1.5 or f.changing: return false
			var west := spot("at_west")
			var door := spot("door_west")
			check(decor()._door.position.y < -2.0 and not blocked_between(west, door + (door - west).normalized() * 0.4), "and in the hall, the west door's sunk into the floor: open")
			f.go_to(R + "mine2_arrival.tscn", "from_hall")
			step = 9
			t = 0.0
		9:
			if t < 1.5 or f.changing: return false
			check(decor()._bag == null and not f.in_scene, "the bag's gone from beside the pack, and no scene again")
			print("FAILS: ", fails)
			quit()
			return true
	return false
