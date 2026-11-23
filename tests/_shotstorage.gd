extends SceneTree
# The storage hall: SHOT_storage.png (from above: shelves, sentries, their
# sight), SHOT_storage_play.png (the party coming in).
var t := 0.0
var step := 0
var f: FieldScene
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_sort_solved", "compound_storage_seen"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_storage.tscn"
	FieldScene.start_entry = "from_junction"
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
			save("storage_play")
			var dec = f.room.get_node("Decor")
			f.camera.hold_shot(dec.to_global(Vector3(0, 20, 6)), dec.to_global(Vector3(0, 0, 0.5)), 0.0)
			step = 1
			t = 0.0
		1:
			if t < 0.5: return false
			save("storage")
			quit()
	return false
