extends SceneTree
## (Thiago, 9 Dec) A speech balloon pushed down onto its speaker (no room
## above their head) drew its tail up through the words. Now the tail is as
## long as the room under the box allows, or not there at all.

var fails := 0


func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1


func _initialize():
	_run.call_deferred()


func _run() -> void:
	var r := Node3D.new()
	root.add_child(r)
	var cam := Camera3D.new()
	r.add_child(cam)
	cam.position = Vector3(0, 1.5, 6)
	cam.current = true
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var ui := CutsceneUI.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)
	ui.camera = cam
	var who := Node3D.new()
	r.add_child(who)
	ui.anchor = who
	await process_frame
	# Low in the frame: room above the head for the box and a full tail.
	who.position = Vector3(0, 0.0, 0)
	ui.say("A line with plenty of room above it.", "default", "Captain")
	for k in 90: await process_frame
	check(ui.last_tail_len >= CutsceneUI.TAIL_MAX - 0.5, "room above the speaker: the full tail (%.1f)" % ui.last_tail_len)
	# Right at the top: the box can't go higher, so it sits over them.
	who.global_position = cam.project_position(Vector2(ui.size.x / 2.0, 70.0), 6.0) - Vector3(0, ui.anchor_lift, 0)
	ui.last_tail_len = -1.0
	ui.say("They wrote to the Academy last night. Pages of it. Mostly about you.", "default", "Captain")
	for k in 90: await process_frame
	check(ui.last_tail_len == 0.0, "no room above the speaker: no tail pointing up through the words (%.1f)" % ui.last_tail_len)
	print("FAILS: %d" % fails)
	quit(1 if fails > 0 else 0)
