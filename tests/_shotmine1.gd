extends SceneTree
# Screenshots of the Coal Mines' Floors 1 and 2: each room from overhead and from
# the field camera at its arrival point. SHOT_<room>_top.png / _play.png;
# then a few places from the field camera: SHOT_<spot>.png.
var f: FieldScene
var t := 0.0
var i := 0
var phase := 0
const VISITS := [
	["mine_tunnel", "from_camp", Vector3(0, 30, 0.1)],
	["mine_cave", "from_tunnel", Vector3(0, 32, 0.1)],
	["mine_passage", "from_cave", Vector3(0, 52, 0.1)],
	["mine2_arrival", "from_above", Vector3(0, 34, 0.1)],
	["mine2_hall", "from_south", Vector3(0, 22, 0.1)],
	["mine2_puzzle", "from_hall", Vector3(0, 50, 0.1)],
	["mine2_hunters", "from_hall", Vector3(0, 36, 0.1)],
]
## [room, spot to stand near (2 m south of it), picture name].
const PLACES := [
	["mine_tunnel", "line_9", "tunnel_mid"],
	["mine_cave", "seam", "cave_seam"],
	["mine_cave", "at_cp_left", "cave_cart"],
	["mine_passage", "sign", "passage_sign"],
	["mine_passage", "shaft", "passage_shaft"],
	["mine_passage", "terminal", "passage_terminal"],
	["mine2_arrival", "rubble", "arrival_rubble"],
	["mine2_hall", "at_west", "hall_door"],
	["mine2_hunters", "mystery_door", "hunters_door"],
	["mine2_puzzle", "centre", "puzzle_bars"],
	["mine_passage", "at_next", "passage_down"],
]
var p := 0
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = "res://scenes/field/rooms/mine_tunnel.tscn"
	FieldScene.start_entry = "from_camp"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func save(n: String) -> void:
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
func _process(d):
	t += d
	if i >= VISITS.size():
		return places(d)
	var v: Array = VISITS[i]
	match phase:
		0:
			if t < 1.0: return false
			f.go_to("res://scenes/field/rooms/%s.tscn" % v[0], v[1])
			phase = 1
			t = 0.0
		1:
			if t < 2.5 or f.changing: return false
			save(v[0] + "_play")
			var c: Vector3 = f.room.global_position
			f.camera.hold_shot(c + v[2], c, 0.0)
			phase = 2
			t = 0.0
		2:
			if t < 0.5: return false
			f.room.cut_away(f.camera.global_position)
			save(v[0] + "_top")
			f.camera.release_shot()
			i += 1
			phase = 0
			t = 0.0
	return false


func places(_d) -> bool:
	if p >= PLACES.size():
		return true
	var v: Array = PLACES[p]
	match phase:
		0:
			if f.room.scene_file_path.get_file() != v[0] + ".tscn":
				f.go_to("res://scenes/field/rooms/%s.tscn" % v[0], f.room.entry("").name if false else (f.room.get_node("Entries").get_child(0).name if f.room.scene_file_path.get_file() == v[0] + ".tscn" else _first_entry(v[0])))
			phase = 1
			t = 0.0
		1:
			if t < 1.5 or f.changing: return false
			var s: Vector3 = f.room.get_node("Spots/" + v[1]).global_position
			var at := s + Vector3(0, 0, 2.2)
			if v[1] == "seam": at = s + Vector3(-3.0, 0, 1.5)
			if v[1] == "at_next": at = s + Vector3(1.0, 0, 2.5)
			if v[1] == "shaft": at = s + Vector3(2.0, 0, 2.6)
			if v[1] == "terminal": at = s + Vector3(2.6, 0, 1.6)
			if v[1] == "rubble": at = s + Vector3(-4.0, 0, 1.5)
			if v[1] == "at_west": at = s + Vector3(2.5, 0, 1.8)
			if v[1] == "mystery_door": at = s + Vector3(4.0, 0, 1.0)
			if v[1] == "centre": at = s + Vector3(-3.5, 0, 2.5)
			f.leader.place(at, 0.0)
			f.place_party(at, 0.0)
			phase = 2
			t = 0.0
		2:
			if t < 1.6: return false
			save(v[2])
			p += 1
			phase = 0
			t = 0.0
	return false


func _first_entry(room: String) -> String:
	var r: Node = load("res://scenes/field/rooms/%s.tscn" % room).instantiate()
	var e := String(r.get_node("Entries").get_child(0).name)
	r.free()
	return e
