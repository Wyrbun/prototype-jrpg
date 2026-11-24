extends SceneTree
# Arriving in a room (Thiago, 23 Nov): the followers stay where they were
# placed until the leader sets off, instead of sliding over to the line;
# then they follow as usual.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var mark := Vector3.ZERO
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
	if t > 20.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			for c in root.get_children():
				if c is FieldScene: f = c
			if f == null or f.leader == null or f.changing or f.in_scene or t < 1.5: return false
			f.place_party(f.leader.global_position, f.leader.facing)
			# Nudge Albert off his place on the line, as a wall might.
			var side := Vector3(-f.leader.flat_forward().z, 0, f.leader.flat_forward().x)
			f.party[1].global_position += side * 0.8
			f.party[1]._last_pos = f.party[1].global_position
			mark = f.party[1].global_position
			step = 1
			t = 0.0
		1:
			if t < 1.2: return false
			check(Vector2(f.party[1].global_position.x - mark.x, f.party[1].global_position.z - mark.z).length() < 0.05, "Albert waits where he was put while Wyr stands still")
			Input.action_press("move_forward")
			step = 2
			t = 0.0
		2:
			if t < 1.0: return false
			Input.action_release("move_forward")
			check(f.party[1].global_position.distance_to(mark) > 0.4 and not f.party[1].hold_till_leader_moves, "once Wyr sets off, he follows")
			print("FAILS: ", fails)
			quit()
			return true
	return false
