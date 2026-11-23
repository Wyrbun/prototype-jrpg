extends SceneTree
# Stage 6: SHOT_breakin.png, SHOT_overhere.png, SHOT_chase.png, SHOT_cornered.png.
var t := 0.0
var f: FieldScene
var hold := 0.0
var saved := {}
var chase_t := 0.0
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.set_flag("marble_bag")
	FieldState.add_tool("marble_bag")
	FieldScene.start_room = R + "compound_assembly.tscn"
	FieldScene.start_entry = "from_terminal"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func save(n: String) -> void:
	if saved.has(n): return
	saved[n] = true
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
func _process(d):
	t += d
	if f == null:
		for c in root.get_children():
			if c is FieldScene: f = c
		return false
	if t < 2.0: return false
	if t < 2.1:
		f.leader.place(f.room.to_global(Vector3(3.0, 0, 0)), PI / 2.0)
	if f.talk_ui.typing:
		f.talk_ui.advance()
	if f.talk_ui.waiting:
		if f.talk_ui.text.contains("going for us"):
			save("breakin")
		if f.talk_ui.text.contains("Back to the camp"):
			save("overhere")
		hold += d
		if hold > 0.7:
			hold = 0.0
			f.talk_ui.advance()
	var dec = f.room.get_node_or_null("Decor")
	if dec and f.room_path.ends_with("compound_corridor.tscn"):
		if dec.chasing:
			chase_t += d
			if chase_t > 2.8:
				save("chase")
		elif chase_t > 0.0 and dec.machine and t > 0:
			chase_t = -99.0
			set_meta("corner_t", t)
	if has_meta("corner_t") and t > float(get_meta("corner_t")) + 1.2:
		save("cornered")
		remove_meta("corner_t")
	if FieldState.flag("compound_fell") and saved.has("cornered"):
		quit()
	if t > 200.0:
		quit()
	return false
