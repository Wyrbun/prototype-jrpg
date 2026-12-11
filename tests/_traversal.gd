extends SceneTree
## Verifies FieldLedge (two-way hops & one-way drop-downs) and FieldLadder
## (climbing up & down, vertical target disambiguation, prompt labels, and
## clean state/pose/collision restoration).

const ROOM := "res://scenes/field/rooms/geldast_town.tscn"
const Ledge := preload("res://scripts/field/field_ledge.gd")
const Ladder := preload("res://scripts/field/field_ladder.gd")

var _phase := 0
var _t := 0.0
var _fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("OK   ", msg)
	else:
		_fails += 1
		print("FAIL ", msg)


func _initialize() -> void:
	Keybinds.apply_saved()
	FieldState.new_game([FieldScene.PROLOGUE_PARTY[0]], ROOM, "from_south")
	FieldState.set_flag("geldast_arrival")
	FieldState.set_flag("geldast_audience")
	FieldState.set_flag("geldast_goodbye")
	FieldScene.start_room = ROOM
	FieldScene.start_entry = "from_south"
	change_scene_to_file(FieldScene.SCENE)


func _process(delta: float) -> bool:
	_t += delta
	var f := current_scene as FieldScene
	if f == null or f.room == null or f.changing:
		return false
	if _phase == 0 and _t >= 0.25:
		_phase = -1
		_run_checks(f)
	return false


func _add_platform(parent: Node3D, top_center: Vector3, size_xz: Vector2) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(size_xz.x, 0.2, size_xz.y)
	col.shape = box
	col.position = top_center + Vector3(0.0, -0.1, 0.0)
	body.add_child(col)
	parent.add_child(body)


func _run_checks(f: FieldScene) -> void:
	var host := Props.node(f.room)
	host.name = "TraversalTestHost"

	# 1. Two-way ledge hop
	var a := Vector3(0.0, 0.0, 12.0)
	var b := Vector3(3.2, 0.0, 12.0)
	var landed: Array = []
	var ledge: Node3D = Ledge.make(host, a, b, true, 0.9, {
		"on_land": func(_ff: FieldScene, to_b: bool): landed.append(to_b)
	})
	var trig_a: Node3D = ledge.get_meta("trigger_a")
	var trig_b: Node3D = ledge.get_meta("trigger_b")
	check(trig_a != null and trig_b != null, "two-way ledge exposes both triggers")
	check(String(trig_a.get_meta("examine", "")) == "Jump", "ledge prompt verb is Jump")

	f.leader.place(a + Vector3(-0.3, 0.0, 0.0), atan2(-1.0, 0.0))
	await process_frame
	await process_frame
	check(f.talk_target == trig_a, "standing at A targets JumpA")
	check(f._talk_hint != null and f._talk_hint.text.ends_with(": Jump"), "HUD hint shows ': Jump'")

	var saved_layer := f.leader.collision_layer
	var saved_mask := f.leader.collision_mask
	await f._talk_to(trig_a)
	await process_frame
	check(f.leader.global_position.distance_to(b) < 0.25, "hopped A -> B cleanly (%s)" % [f.leader.global_position])
	check(not f.in_scene and not f.leader.traversing, "state unlocked after hop A -> B")
	check(f.leader.collision_layer == saved_layer and f.leader.collision_mask == saved_mask, "collision restored after hop")
	check(Ledge.POSE_KEYS.all(func(k): return not f.leader.figure.anim.extra.has(k)), "hop pose cleared after landing")
	check(landed == [true], "on_land fired with to_b=true")

	await f._talk_to(trig_b)
	await process_frame
	check(f.leader.global_position.distance_to(a) < 0.25, "hopped B -> A cleanly (%s)" % [f.leader.global_position])
	check(landed == [true, false], "on_land fired with to_b=false")

	# 2. One-way drop-down ledge
	var high := Vector3(-4.0, 2.4, 12.0)
	var low := Vector3(-4.0, 0.0, 14.2)
	_add_platform(host, high, Vector2(2.4, 2.4))
	var drop: Node3D = Ledge.make(host, high, low, false, 0.6)
	check(drop.has_meta("trigger_a") and not drop.has_meta("trigger_b"), "one-way drop-down has only top trigger")
	f.leader.place(high, 0.0)
	await f._talk_to(drop.get_meta("trigger_a"))
	await process_frame
	check(f.leader.global_position.distance_to(low) < 0.25, "one-way drop-down landed at low spot (%s)" % [f.leader.global_position])

	# 3. Ladder climb up & down + vertical disambiguation
	var lad_base := Vector3(0.0, 0.0, 7.0)
	var lad_h := 3.0
	_add_platform(host, lad_base + Vector3(0.0, lad_h, -1.2), Vector2(3.0, 2.4))
	var climbed: Array = []
	var ladder: Node3D = Ladder.make(host, lad_base, lad_h, 0.0, "steel", {
		"on_finish": func(_ff: FieldScene, up: bool): climbed.append(up)
	})
	var bot_t: Node3D = ladder.get_meta("trigger_bottom")
	var top_t: Node3D = ladder.get_meta("trigger_top")
	check(String(bot_t.get_meta("examine", "")) == "Climb", "ladder prompt verb is Climb")

	# Stand at bottom facing the ladder (-Z when yaw=0 -> facing = 0.0).
	f.leader.place(lad_base + Vector3(0.0, 0.0, 0.9), 0.0)
	await process_frame
	await process_frame
	check(f.talk_target == bot_t, "standing at bottom targets ClimbBottom (not ClimbTop)")
	check(f._talk_hint != null and f._talk_hint.text.ends_with(": Climb"), "HUD hint shows ': Climb'")

	await f._talk_to(bot_t)
	await process_frame
	check(absf(f.leader.global_position.y - lad_h) < 0.25, "climbed to top elevation (y=%.2f)" % f.leader.global_position.y)
	check(not f.in_scene and not f.leader.traversing, "state unlocked after climb up")
	check(Ladder.POSE_KEYS.all(func(k): return not f.leader.figure.anim.extra.has(k)), "climb pose cleared at top")
	check(climbed == [true], "on_finish fired with going_up=true")

	# Stand at top facing the ladder (+Z -> facing = PI).
	f.leader.place(lad_base + Vector3(0.0, lad_h, -0.9), PI)
	await process_frame
	await process_frame
	check(f.talk_target == top_t, "standing at top targets ClimbTop (not ClimbBottom)")

	await f._talk_to(top_t)
	await process_frame
	check(absf(f.leader.global_position.y - 0.0) < 0.25, "climbed back down to ground (y=%.2f)" % f.leader.global_position.y)
	check(f.leader.collision_layer == saved_layer and f.leader.collision_mask == saved_mask, "collision restored after climb")
	check(climbed == [true, false], "on_finish fired with going_up=false")

	print("FAILS: ", _fails)
	quit()
