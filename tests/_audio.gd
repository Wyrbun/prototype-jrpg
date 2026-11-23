extends SceneTree
# Music and sounds (Thiago, 22 Nov): the opening plays Town Theme until the
# transport, inside it only the engine and the road; the camp plays
# Military Base, both mine floors Tha'el Mines (the same track carries on
# through doors); field fights Battle Theme A, a boss Encounter With The
# Witches; footsteps for everyone, faint, by the ground, lower for bigger
# walkers.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var intro: Node
var small: Node3D
var big: Node3D
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	# The tracks are there.
	for track in ["opening", "round_select", "mines", "battle", "living_armor"]:
		var found := false
		for ext in ["ogg", "mp3"]:
			if ResourceLoader.exists("res://audio/music/%s.%s" % [track, ext]):
				found = true
		check(found, "the %s track is in the game" % track)
	check(FieldFightDirector.MUSIC == "battle" and FieldFightDirector.BOSS_MUSIC == "living_armor", "field fights: Battle Theme A; a boss: Encounter With The Witches")
	# Rooms.
	var camp: FieldRoom = load("res://scenes/field/rooms/outskirts.tscn").instantiate()
	check(camp.music == "round_select" and camp.ground == "grass", "the camp: Military Base, on grass")
	camp.free()
	for nm in ["mine_tunnel", "mine_cave", "mine_passage", "mine2_arrival", "mine2_hall", "mine2_puzzle", "mine2_hunters"]:
		var r: FieldRoom = load("res://scenes/field/rooms/%s.tscn" % nm).instantiate()
		check(r.music == "mines" and r.ground == ("stone" if nm.begins_with("mine2") else "dirt"), "%s: Tha'el Mines, on %s" % [nm, r.ground])
		r.free()
	var bus := Ambience.bus_loop()
	check(bus.loop_mode == AudioStreamWAV.LOOP_FORWARD and bus.get_length() > 6.0, "the transport's sound loops (%.0f s)" % bus.get_length())
	small = Node3D.new()
	big = Node3D.new()
	root.add_child(small)
	root.add_child(big)
	# The opening.
	IntroCutscene.start_at = 1
	intro = load(IntroCutscene.SCENE).instantiate()
	root.add_child(intro)
func _process(d) -> bool:
	t += d
	match step:
		0:
			if t < 1.0: return false
			print("sound volume ", Settings.sound_volume(), " master ", Settings.master_volume())
			# Footsteps: lower and a little louder for bigger walkers.
			var lows := []
			var highs := []
			for i in 6:
				Footsteps.step(small, 1.0, 1.0)
				Footsteps.step(big, 1.0, 2.0)
				highs.append(small.get_node("Footsteps").pitch_scale)
				lows.append(big.get_node("Footsteps").pitch_scale)
			check(lows.max() < highs.min(), "a bigger walker's steps sound lower (%.2f..%.2f vs %.2f..%.2f)" % [lows.min(), lows.max(), highs.min(), highs.max()])
			check(big.get_node("Footsteps").volume_db > small.get_node("Footsteps").volume_db, "and a little heavier")
			check((small.get_node("Footsteps") as AudioStreamPlayer3D).max_distance <= 20.0, "from where they walk (faint, nearby)")
			for g in ["grass", "dirt", "stone", "wood", "metal"]:
				check(Footsteps.sounds(g).size() == Footsteps.VARIANTS, "steps on %s, a few kinds" % g)
			check(Sfx.current_music() == "opening", "the opening plays Town Theme")
			intro.queue_free()
			IntroCutscene.start_at = 8
			intro = load(IntroCutscene.SCENE).instantiate()
			root.add_child(intro)
			step = 1
			t = 0.0
		1:
			if t < 1.0: return false
			check(Sfx.current_music() == "" and intro.engine != null and intro.engine.playing, "inside the transport: no music, its engine and the road")
			check(Footsteps.ground == "metal", "footsteps on its metal floor")
			intro.queue_free()
			IntroCutscene.start_at = 1
			FieldScene.fights_on = false
			OutskirtsDecor.arrival = false
			FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
			FieldScene.start_room = FieldScene.OUTSKIRTS
			FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
			FieldScene.start_party = FieldScene.PROLOGUE_PARTY
			f = load(FieldScene.SCENE).instantiate()
			root.add_child(f)
			step = 2
			t = 0.0
		2:
			if t < 1.5 or f.changing: return false
			check(Sfx.current_music() == "round_select" and Footsteps.ground == "grass", "the camp: Military Base; footsteps on grass")
			# Walk a little: footsteps.
			Input.action_press("move_forward")
			step = 3
			t = 0.0
		3:
			if t < 1.2: return false
			Input.action_release("move_forward")
			var steps := f.leader.figure.get_node_or_null("Footsteps") as AudioStreamPlayer3D
			check(steps != null, "walking, Wyr's footsteps")
			var follower := f.party[1].figure.get_node_or_null("Footsteps")
			check(follower != null, "and the others' following")
			f.go_to("res://scenes/field/rooms/mine_tunnel.tscn", "from_camp")
			step = 4
			t = 0.0
		4:
			if t < 1.5 or f.changing: return false
			check(Sfx.current_music() == "mines" and Footsteps.ground == "dirt", "into the mine: Tha'el Mines; footsteps on dirt")
			f.go_to("res://scenes/field/rooms/mine2_arrival.tscn", "from_above")
			step = 5
			t = 0.0
		5:
			if t < 1.5 or f.changing: return false
			check(Sfx.current_music() == "mines" and Footsteps.ground == "stone", "Floor 2: the same track carries on; footsteps on stone")
			print("FAILS: ", fails)
			quit()
			return true
	return false
