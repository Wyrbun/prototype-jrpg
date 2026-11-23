extends SceneTree
# Wyr's choice about the treasure hunters: SHOT_hunterchoice.png.
var t := 0.0
var f: FieldScene
var started := false
var shown := 0.0
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for n in ["marble_bag", "hunters_met", "hunters_fought", "hunters_none", "hunters_talked"]:
		FieldState.set_flag(n)
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_ruins"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func _process(d):
	t += d
	if f == null:
		for c in root.get_children():
			if c is FieldScene: f = c
		return false
	if t < 2.0: return false
	if not started:
		started = true
		f._talk_to(f.room.get_node("Decor")._mystery_look)
	if f.talk_ui.typing:
		f.talk_ui.advance()  # (finish typing at once)
	if f.talk_ui.waiting and f.talk_ui.options.is_empty():
		f.talk_ui.advance()
	if not f.talk_ui.options.is_empty():
		shown += d
	if shown > 0.5:
		root.get_texture().get_image().save_png("%s_hunterchoice.png" % OS.get_environment("SHOT"))
		quit()
	return false
