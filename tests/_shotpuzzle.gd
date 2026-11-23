extends SceneTree
# The marble puzzle: SHOT_puzzle_top.png (overhead), SHOT_puzzle_aim.png
# (Wyr holding Use Tool at the hole), SHOT_puzzle_funnel.png (aiming at the
# groove's funnel).
var f: FieldScene
var t := 0.0
var step := 0
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.add_tool("marble_bag")
	FieldState.set_flag("mine2_puzzle_seen")
	FieldScene.start_room = "res://scenes/field/rooms/mine2_puzzle.tscn"
	FieldScene.start_entry = "from_hall"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func save(n: String) -> void:
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
func centre() -> Vector3:
	return f.room.global_position + f.room.get_node("Spots/centre").position
func _process(d):
	t += d
	match step:
		0:
			if t < 1.5: return false
			f.camera.hold_shot(centre() + Vector3(0, 40, 0.1), centre(), 0.0)
			step = 1
			t = 0.0
		1:
			if t < 0.5: return false
			save("puzzle_top")
			f.camera.release_shot() if f.camera.has_method("release_shot") else null
			f.leader.place(centre() + Vector3(0, 0, 4.0), -PI / 2.0)
			f.place_party(centre() + Vector3(0, 0, 4.0), -PI / 2.0)
			f.tools.aiming = true
			step = 2
			t = 0.0
		2:
			if t < 1.5: return false
			save("puzzle_aim")
			f.leader.place(centre() + Vector3(0.8, 0, -9.5), 0.15)
			f.place_party(centre() + Vector3(0.8, 0, -9.5), 0.15)
			step = 3
			t = 0.0
		3:
			if t < 1.5: return false
			save("puzzle_funnel")
			quit()
	return false
