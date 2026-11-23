extends SceneTree
# The Compound, stage 1: SHOT_cdoor.png (the Mysterious Door open),
# SHOT_cstairs_top.png and SHOT_cstairs_low.png (the stairs down).
var t := 0.0
var step := 0
var f: FieldScene
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "hunters_met", "hunters_fought", "hunters_none", "hunters_talked", "compound_door_open"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_ruins"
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
			save("cdoor")
			f.go_to(R + "compound_stairs.tscn", "from_door")
			step = 1
			t = 0.0
		1:
			if t < 1.5: return false
			Input.action_press("move_left")
			step = 2
			t = 0.0
		2:
			if f.leader.global_position.x > -5.0: return false
			Input.action_release("move_left")
			save("cstairs_top")
			Input.action_press("move_left")
			step = 3
		3:
			if f.leader.global_position.x > -12.5: return false
			Input.action_release("move_left")
			step = 4
			t = 0.0
		4:
			if t < 1.0: return false
			save("cstairs_low")
			quit()
	return false
