extends SceneTree
# Nobody walks through anybody in scenes (Thiago, 6 Dec): ScenePaths plans
# walks round people (moving or standing); with no room round someone
# walking, the walker waits for them to go by; someone standing with no
# room round them steps aside. Also: a line in the talk box keeps the form
# it opened in (a balloon or the bottom bar) when the camera moves.
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1


func _initialize():
	# Two crossing: one walks straight through where the other is going.
	var a := {"from": Vector3(0, 0, 0), "points": [Vector3(4, 0, 0)], "speed": 2.0, "delay": 0.0}
	var b := {"from": Vector3(2, 0, -2), "points": [Vector3(2, 0, 2)], "speed": 2.0, "delay": 0.0}
	var before: float = ScenePaths.closest([a, b], [])[0]
	ScenePaths.plan([a, b])
	var after: float = ScenePaths.closest([a, b], [])[0]
	check(before < 0.3 and after >= ScenePaths.GAP - 0.01, "two crossing paths: one goes round the other (%.2f m -> %.2f m)" % [before, after])
	check((b["points"] as Array).size() > 1 and (a["points"] as Array).size() == 1, "the later one gives way, the first keeps its line")
	# Albert walking to the far side of Wyr, who stands in the way.
	var al := {"from": Vector3(0, 0, 0), "points": [Vector3(0, 0, -3)], "speed": 2.0, "delay": 0.0}
	var still := [Vector3(0.1, 0, -1.5)]
	ScenePaths.plan([al], still)
	var c: Array = ScenePaths.closest([al], still)
	check(c[0] >= ScenePaths.GAP - 0.01, "round someone standing in the way (%.2f m at closest)" % c[0])
	# Walking up to someone: stopping near them is fine (not "through" them).
	var up := {"from": Vector3(0, 0, 0), "points": [Vector3(0, 0, -2.2)], "speed": 2.0, "delay": 0.0}
	ScenePaths.plan([up], [Vector3(0, 0, -2.8)])
	check((up["points"] as Array).size() == 1, "walking up to someone: straight there")
	# A narrow way (walls either side): no room round them, so the one
	# standing steps aside.
	var narrow := func(p: Vector3) -> bool: return absf(p.x) < 0.5
	var walker := {"from": Vector3(0, 0, 0), "points": [Vector3(0, 0, -4)], "speed": 2.0, "delay": 0.0}
	var blocking := [Vector3(0, 0, -2)]
	var aside: Array = ScenePaths.plan([walker], blocking, narrow)
	check(aside.size() == 1 and Vector3(aside[0][1]).distance_to(Vector3(0, 0, -2)) > 0.5, "no room round someone standing: they step aside (%s)" % [aside])
	# Two in a corridor head-on, no room: the second waits.
	var w1 := {"from": Vector3(0, 0, 0), "points": [Vector3(0, 0, -3)], "speed": 2.0, "delay": 0.0}
	var w2 := {"from": Vector3(0, 0, -1), "points": [Vector3(0, 0, -4)], "speed": 2.0, "delay": 0.0}
	ScenePaths.plan([w1, w2], [], narrow)
	check(ScenePaths.closest([w1, w2], [])[0] >= ScenePaths.GAP - 0.05, "one behind the other down a narrow way: no catching up through them")
	_ui_setup()


var ui: CutsceneUI
var cam: Camera3D
var who: Node3D
var frames := 0
func _ui_setup() -> void:
	ui = CutsceneUI.new()
	root.add_child(ui)
	cam = Camera3D.new()
	root.add_child(cam)
	cam.current = true
	ui.camera = cam
	who = Node3D.new()
	root.add_child(who)
	who.global_position = Vector3(0, 0, 6)  # behind the camera (it looks down -Z)
	ui.anchor = who


func _process(_d) -> bool:
	frames += 1
	if frames < 3:
		return false
	ui.size = Vector2(root.size)
	# The talk box: a line opened with the speaker out of frame stays in the
	# bottom bar when the camera swings round to them, and one opened as a
	# balloon stays a balloon when they go behind the camera.
	ui.text = "A line opened off screen."
	ui._draw_form_check()
	check(not ui._form_balloon, "a line opened with the speaker behind the camera: the bottom bar")
	who.global_position = Vector3(0, 0, -6)  # now in front
	ui._draw_form_check()
	check(not ui._form_balloon, "the camera comes round to them: still the bottom bar, the whole line")
	ui.text = "A new line, them in view."
	ui._draw_form_check()
	check(ui._form_balloon, "the next line, them in view: a balloon")
	who.global_position = Vector3(0, 0, 6)
	ui._draw_form_check()
	check(ui._form_balloon, "and it stays a balloon as they go behind the camera")
	print("FAILS: %d" % fails)
	quit()
	return true
