extends SceneTree
# The Floor 1 terminal in use, from where the camera turns to: SHOT_terminal.png.
var f: FieldScene
var t := 0.0
var step := 0
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = "res://scenes/field/rooms/mine_passage.tscn"
	FieldScene.start_entry = "from_cave"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func _process(d):
	t += d
	var decor = f.room.get_node("Decor")
	if t > 1.5 and step == 0:
		step = 1
		decor._use_terminal(f)
	if t > 3.0 and step == 1:
		# Mid-way through, with the camera where the scene put it.
		step = 2
		decor._screen_busy = true
		decor.screen.text = "> STORE SESSION\nSESSION STORED._"
	if t > 3.3:
		root.get_texture().get_image().save_png("%s_terminal.png" % OS.get_environment("SHOT"))
		quit()
	return false
