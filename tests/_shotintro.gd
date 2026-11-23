extends SceneTree
# Screenshots: the opening cutscene, one per shot (mid-line), Confirm
# pressed for it. SHOT_<n>.png. FROM / TO (environment) pick the shots
# (rendering without a graphics card is slow).
var t := 0.0
var c: IntroCutscene
var taken := {}
var line_t := 0.0
var last_to := 8
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.PROLOGUE_ROOM, FieldScene.PROLOGUE_ENTRY)
	IntroCutscene.start_at = int(OS.get_environment("FROM")) if OS.get_environment("FROM") != "" else 1
	last_to = int(OS.get_environment("TO")) if OS.get_environment("TO") != "" else 8
	c = load(IntroCutscene.SCENE).instantiate()
	c.next_scene = ""
	root.add_child(c)
func shot(n: int):
	root.get_texture().get_image().save_png("%s_%d.png" % [OS.get_environment("SHOT"), n])
	taken[n] = true
func _process(d):
	t += d
	if c.ui.typing or c.ui.waiting:
		line_t += d
		# Shot 5: while they charge (it fades as they meet).
		var when := 3.2 if c.shot == 5 else 3.8
		if line_t > when and not taken.has(c.shot):
			shot(c.shot)
		if c.ui.waiting and taken.has(c.shot):
			c.ui.advance()
			line_t = 0.0
	if c.shot == 8 and not taken.has(8):
		line_t += d
		if line_t > 6.5:
			shot(8)
	if taken.has(last_to) or t > 250.0:
		return true
	return false
