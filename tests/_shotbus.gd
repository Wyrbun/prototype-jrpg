extends SceneTree
# Screenshots: the bus scene (shots 8-10). BUS_<name>.png at chosen lines,
# the Yes/No box, the camp arrival, the Captain's orders. SHOT (environment)
# is the path prefix. PICK=1 answers No.
var t := 0.0
var c: IntroCutscene
var taken := {}
var line_t := 0.0
var shot9_t := 0.0
var out_t := 0.0
# Take a picture while this many lines have been said (mid-line).
var at_line := {}
const AT_LINE := {2: "talk", 6: "wyr", 9: "merlowe", 12: "look", 13: "stop", 15: "assignments", 17: "nonlethal", 19: "keep_safe", 20: "restock"}
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	IntroCutscene.start_at = int(OS.get_environment("FROM")) if OS.get_environment("FROM") != "" else 8
	if IntroCutscene.start_at == 10:
		at_line = {1: "front", 2: "listen", 3: "wait", 4: "youthree", 6: "yessir", 8: "restock"}
	c = load(IntroCutscene.SCENE).instantiate()
	c.next_scene = ""
	root.add_child(c)
func shot(n: String):
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
	taken[n] = true
func _process(d):
	t += d
	if c.ui.options.size() > 0:
		line_t += d
		if line_t > 1.0 and not taken.has("choice"):
			shot("choice")
			c.ui.pick(int(OS.get_environment("PICK")) if OS.get_environment("PICK") != "" else 0)
			line_t = 0.0
		return false
	if c.shot == 9:
		shot9_t += d
		if shot9_t > 4.5 and not taken.has("camp"):
			shot("camp")
	if c.shot == 10 and c.said.size() == (2 if not at_line.is_empty() else 15) and not c.ui.typing and not c.ui.waiting:
		out_t += d
		if out_t > 2.5 and not taken.has("fileout"):
			shot("fileout")
	if c.ui.typing or c.ui.waiting:
		line_t += d
		var key: String = (at_line if not at_line.is_empty() else AT_LINE).get(c.said.size(), "")
		if line_t > 2.2 and key != "" and not taken.has(key):
			shot(key)
		if c.ui.waiting and line_t > 2.4:
			c.ui.advance()
			line_t = 0.0
	if (not is_instance_valid(c) or not c.is_inside_tree() or (c.shot == 10 and c.ui.fade > 0.95 and c.said.size() >= (8 if not at_line.is_empty() else 20))) or t > 300.0:
		print("taken: ", taken.keys())
		quit()
		return true
	return false
