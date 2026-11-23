extends SceneTree
# Screenshots: the opening's digging (shot 3) or prying (shot 6) at a few
# moments, close up. SHOT_<n>.png; FROM picks the shot.
var t := 0.0
var c: IntroCutscene
var n := 0
const TIMES := [1.6, 2.0, 2.3, 2.7, 3.1, 3.5]
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.PROLOGUE_ROOM, FieldScene.PROLOGUE_ENTRY)
	IntroCutscene.start_at = int(OS.get_environment("FROM"))
	c = load(IntroCutscene.SCENE).instantiate()
	c.next_scene = ""
	root.add_child(c)
func _process(d):
	t += d
	if t > 0.9 and t < 1.0:
		# A close look, holding still.
		if c._move: c._move.kill()
		if c.shot == 3:
			c.camera_to(Vector3(6.5, 2.6, 7.5), Vector3(1.8, 0.8, 1.6))
		else:
			c.camera_to(Vector3(3.4, 1.6, -2.6), Vector3(0.0, 1.1, -4.3))
	if n < TIMES.size() and t > TIMES[n]:
		n += 1
		root.get_texture().get_image().save_png("%s_%d.png" % [OS.get_environment("SHOT"), n])
	return n >= TIMES.size()
