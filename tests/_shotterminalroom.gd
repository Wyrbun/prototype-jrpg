extends SceneTree
# The terminal room: SHOT_troom.png (the room), SHOT_troom_use.png (the
# terminal in use, from where the camera turns to).
var t := 0.0
var step := 0
var f: FieldScene
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.set_flag("compound_terminal_seen")
	FieldScene.start_room = R + "compound_terminal.tscn"
	FieldScene.start_entry = "from_storage"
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
			f.leader.place(Vector3(0.5, 0, -1.0), PI)
			step = 1
			t = 0.0
		1:
			if t < 1.0: return false
			save("troom")
			var dec = f.room.get_node("Decor")
			for n in dec.find_children("*", "Node3D", true, false):
				if n.has_meta("examine") and n.get_meta("examine") == "Use":
					f._talk_to(n)
			step = 2
			t = 0.0
		2:
			if t < 2.5: return false
			save("troom_use")
			quit()
	return false
