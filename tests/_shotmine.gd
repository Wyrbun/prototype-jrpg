extends SceneTree
# Screenshots of the hill and the mine's mouth in the Outskirts: SHOT_wide
# (from the camp's south end, low, like the arrival), SHOT_play (the field
# camera by the mine), SHOT_close (the mouth up close).
var f: FieldScene
var t := 0.0
var n := 0
func _initialize():
	FieldScene.fights_on = false
	OutskirtsDecor.arrival = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = FieldScene.OUTSKIRTS
	FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func shot(name: String, from: Vector3, at: Vector3) -> void:
	f.camera.hold_shot(from, at, 0.0)
func _process(d):
	t += d
	var shots := [
		["wide", Vector3(4, 7, 22), Vector3(0, 2.5, -12)],
		["play", Vector3(0, 9.0, -1.5), Vector3(0, 0, -11.5)],
		["close", Vector3(3.5, 2.4, -8.5), Vector3(0, 1.6, -15)],
		["side", Vector3(-12, 4, -6), Vector3(0, 1.5, -15)],
	]
	if t > 1.0 and n < shots.size():
		var s: Array = shots[n]
		if t > 1.0 + n * 0.6 + 0.5:
			root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), s[0]])
			n += 1
			if n < shots.size():
				var s2: Array = shots[n]
				f.camera.hold_shot(s2[1], s2[2], 0.0)
		elif t < 1.0 + n * 0.6 + 0.05:
			f.camera.hold_shot(s[1], s[2], 0.0)
	if n >= shots.size():
		return true
	return false
