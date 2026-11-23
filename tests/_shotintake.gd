extends SceneTree
# The intake hall: SHOT_intake_room.png, SHOT_intake_knock.png (the marble
# knocks one back), SHOT_intake_sentry.png (it steps out), SHOT_intake_fight.png.
var t := 0.0
var step := 0
var f: FieldScene
var hold := 0.0
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = true
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "compound_door_open", "hunters_left", "compound_stairs_seen"]:
		FieldState.set_flag(n)
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_intake.tscn"
	FieldScene.start_entry = "from_stairs"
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
	if f and is_instance_valid(f) and f.talk_ui.typing:
		f.talk_ui.advance()
	if f and is_instance_valid(f) and f.talk_ui.waiting:
		hold += d
		if hold > 0.6:
			hold = 0.0
			f.talk_ui.advance()
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 2.0: return false
			save("intake_room")
			f.leader.place(Vector3(4.5, 0, 0), PI / 2.0)
			step = 1
			t = 0.0
		1:
			var dec = f.room.get_node("Decor")
			if not dec.automatons.any(func(a): return a.is_stunned()): return false
			if t < 0.15: return false
			save("intake_knock")
			step = 2
			t = 0.0
		2:
			var dec = f.room.get_node("Decor")
			if dec.sentry == null or not dec.sentry.visible: return false
			if t < 99.0 and dec.alcove_panel.position.y > -2.4: return false
			step = 3
			t = 0.0
		3:
			if t < 1.4: return false
			save("intake_sentry")
			step = 4
		4:
			if find(BattleArena) == null: return false
			step = 5
			t = 0.0
		5:
			if t < 3.5: return false
			save("intake_fight")
			quit()
	return false
