extends SceneTree
# Story scenes: the others walk over to Wyr (legs going, at a walking pace)
# and the talking only starts once they're there; a tweened move makes a
# walker's legs walk instead of sliding (Thiago, 23 Nov).
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var max_pace := 0.0
var begun := false
var took := 0.0
const R := "res://scenes/field/rooms/"
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = R + "mine_cave.tscn"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func _process(d) -> bool:
	t += d
	if t > 30.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			for c in root.get_children():
				if c is FieldScene: f = c
			if f == null or f.leader == null or t < 1.5: return false
			f.in_scene = false
			# Put Albert well away from his spot, then start a scene.
			var fwd := f.leader.flat_forward()
			var right := Vector3(-fwd.z, 0, fwd.x)
			f.party[1].global_position = f.leader.global_position - right * 0.95 - fwd * 3.0
			f.party[1]._last_pos = f.party[1].global_position
			var go := func():
				await f.scene_begin()
				begun = true
			go.call()
			step = 1
			t = 0.0
		1:
			max_pace = maxf(max_pace, f.party[1].figure.anim.speed_override)
			if not begun: return false
			took = t
			var fwd := f.leader.flat_forward()
			var right := Vector3(-fwd.z, 0, fwd.x)
			var spot := f.leader.global_position - right * 0.95 - fwd * 0.35
			check(Vector2(f.party[1].global_position.x - spot.x, f.party[1].global_position.z - spot.z).length() < 0.2, "Albert walked up beside Wyr before the scene begins")
			check(took > 1.2, "it took him a walk, not a blink (%.2f s)" % took)
			check(max_pace > 1.0 and max_pace < 3.5, "his legs walked while he moved (pace %.2f)" % max_pace)
			print("FAILS: ", fails)
			quit()
	return false
