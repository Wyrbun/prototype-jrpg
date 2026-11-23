extends SceneTree
# Screenshot of the Floor 1 sign being read: SHOT_sign.png.
var f: FieldScene
var t := 0.0
var done := false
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
	if t > 1.5 and not done:
		done = true
		f.room.get_node("Decor")._read_sign(f) if f.room.has_node("Decor") else MineDecor.new()._read_sign(f)
	if t > 4.0:
		root.get_texture().get_image().save_png("%s_sign.png" % OS.get_environment("SHOT"))
		quit()
	return false
