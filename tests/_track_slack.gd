extends SceneTree
# The round automatons keep to their track (Thiago, 6 Dec: one was knocked
# clean off its groove): a marble pushes one onto the plates beside the
# groove at most (FieldEnemy.TRACK_SLACK), never off it, and it rolls back
# onto the groove before going on round.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var a: RoundAutomaton
var worst := 0.0
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	# (The intake's intro seen and its fight won't start: just the room.)
	for n in ["compound_intake_seen", "marble_bag"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "compound_intake.tscn"
	FieldScene.start_entry = "from_stairs"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func off_track() -> float:
	var near := a.track_nearest(a.global_position)
	return Vector2(a.global_position.x - near.x, a.global_position.z - near.z).length()
func _process(d) -> bool:
	t += d
	if t > 20.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	if f == null:
		for c in root.get_children():
			if c is FieldScene:
				f = c
		return false
	match step:
		0:
			if t < 1.0 or f.changing: return false
			for e in f.room.find_children("*", "RoundAutomaton", true, false):
				a = e
				break
			check(a != null and a.on_track, "a round automaton, on its track")
			if a == null:
				print("FAILS: ", fails)
				quit()
				return true
			a.calm_left = 9999.0
			a.blind = true
			check(off_track() < 0.1, "rolling on its groove (%.2f m off)" % off_track())
			# A marble square across the groove, from close by.
			var p0 := a.track_nearest(a.global_position)
			var ax := a.track_nearest(a.global_position + Vector3(0.3, 0, 0)) - p0
			var az := a.track_nearest(a.global_position + Vector3(0, 0, 0.3)) - p0
			var along := ax if ax.length() > az.length() else az
			var across := Vector3(-along.z, 0, along.x).normalized() if along.length() > 0.01 else Vector3(0, 0, 1)
			a.marble_hit(across)
			step = 1
			t = 0.0
		1:
			worst = maxf(worst, off_track())
			if a.is_stunned(): return false
			check(worst > 0.2 and worst <= FieldEnemy.TRACK_SLACK + 0.02, "knocked aside onto the plates, no further (%.2f m, at most %.2f)" % [worst, FieldEnemy.TRACK_SLACK])
			step = 2
			t = 0.0
		2:
			if off_track() > 0.08 and t < 3.0: return false
			check(off_track() <= 0.08, "it rolls back onto its groove (%.2f m off)" % off_track())
			print("FAILS: ", fails)
			quit()
			return true
	return false
