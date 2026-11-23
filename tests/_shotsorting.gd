extends SceneTree
# Stage 3: SHOT_junction.png, SHOT_sorting.png (overhead), SHOT_sorting_bank.png
# (the aim line banking off the east wall to the far track).
var t := 0.0
var step := 0
var f: FieldScene
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_junction_seen", "compound_sorting_seen", "sort_plate_0", "sort_plate_1"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_junction.tscn"
	FieldScene.start_entry = "from_intake"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func save(n: String) -> void:
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
func _process(d):
	t += d
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 2.0: return false
			f.leader.place(Vector3(1.0, 0, 0.5), PI / 2.0)
			step = 1
			t = 0.0
		1:
			if t < 1.0: return false
			save("junction")
			f.go_to(R + "compound_sorting.tscn", "from_junction")
			step = 2
			t = 0.0
		2:
			if t < 2.0: return false
			var dec = f.room.get_node("Decor")
			f.camera.hold_shot(dec.to_global(Vector3(0, 22, 4)), dec.to_global(Vector3(0, 0, -0.5)), 0.0)
			step = 3
			t = 0.0
		3:
			if t < 0.5: return false
			save("sorting")
			f.camera.release_shot()
			var dec = f.room.get_node("Decor")
			f.leader.place(dec.to_global(Vector3(-4.0, 0, 3.4)), 0.0)
			f.place_party(dec.to_global(Vector3(-4.0, 0, 4.4)), 0.0)
			step = 4
			t = 0.0
		4:
			if t < 0.5: return false
			var dec = f.room.get_node("Decor")
			var from: Vector3 = dec.to_local(f.tools.throw_from())
			var aim := Vector3(18.0, 0, -6.0) - from
			aim.y = 0.0
			f.leader.facing = atan2(-aim.x, -aim.z)
			f.leader.figure.rotation.y = f.leader.facing
			f.tools.aiming = true
			step = 5
			t = 0.0
		5:
			if t < 1.0: return false
			var dec = f.room.get_node("Decor")
			f.camera.hold_shot(dec.to_global(Vector3(2, 20, 6)), dec.to_global(Vector3(2, 0, -1)), 0.0)
			step = 6
			t = 0.0
		6:
			if t < 0.5: return false
			save("sorting_bank")
			quit()
	return false
