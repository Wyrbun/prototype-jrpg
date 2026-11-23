extends SceneTree
# The treasure hunters: SHOT_hunters_room.png (coming in), SHOT_hunters_scene.png
# (their scene), SHOT_hunters_fight.png (the fight before Aurora).
var t := 0.0
var step := 0
var f: FieldScene
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.set_flag("marble_bag")
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_hall"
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
			var dec = f.room.get_node("Decor")
			var c: Vector3 = dec.to_global(dec._at("centre"))
			f.leader.place(c + Vector3(9.0, 0, 0), -PI / 2.0)
			f.place_party(c + Vector3(9.0, 0, 0), -PI / 2.0)
			step = 1
			t = 0.0
		1:
			if t < 1.2: return false
			save("hunters_room")
			var dec = f.room.get_node("Decor")
			var c: Vector3 = dec.to_global(dec._at("centre"))
			f.leader.place(c + Vector3(6.0, 0, 0), -PI / 2.0)
			step = 2
			t = 0.0
		2:
			if t < 2.2: return false
			save("hunters_scene")
			step = 3
			t = 0.0
		3:
			if f and is_instance_valid(f) and f.talk_ui.waiting:
				f.talk_ui.advance()
			var b = find(BattleArena)
			if b == null or t < 0.5: return false
			step = 4
			t = 0.0
		4:
			if t < 4.5: return false
			save("hunters_fight")
			quit()
	return false
