class_name Mine2Decor
extends MineDecor
## Dresses a room of Geldast's Coal Mines, Floor 2 (from Thiago's drawing),
## and runs what happens there. Found recently: cut, fitted stone rather
## than dug rock, and the party says so.
##
## kind: "arrival" (in from Floor 1: the corridor north, and the rubble with
## the body and the Bottomless Marble Bag), "hall" (the six-sided hall; its
## west door stays shut until the puzzle's solved), "puzzle" (the marble
## puzzle), "hunters" (the treasure hunters and the Mysterious Door).
##
## Flags: "mine2_entered", "marble_bag", "mine2_puzzle_solved".

const STONE := Color(0.42, 0.41, 0.4)
const STONE_DARK := Color(0.33, 0.32, 0.31)
const MORTAR := Color(0.3, 0.29, 0.28)
const CLOTH := Color(0.4, 0.36, 0.26)
const LEATHER := Color(0.26, 0.19, 0.14)

var _door: Node3D = null  # the hall's west door (shut until the puzzle's solved)
## The marble puzzle: the plates ([position, top mesh, pressed]), where the
## bars stand (x, room space). (Marbles are thrown with the Use Tool
## button: FieldTools.)
var plates: Array = []
var bars_x := 0.0
var _player: AudioStreamPlayer = null
## (The puzzle room, relative to its "centre" spot.) The bars across the
## room, the gap in their middle third, the plates behind them.
const BARS_X := 3.0
const GAP := 1.8  # (the stone starts here; posts every 0.5 m inside, a gap dead centre)
## The plates (from the room's centre): one on the party's side to step on,
## one behind a small hole in the bars' wall, one at the end of the groove.
const PLATES := [Vector3(-4.0, 0, -6.0), Vector3(6.5, 0, 5.0), Vector3(10.0, 0, -6.33)]
## The hole: low in the stone on the far side of the bars (z from the centre).
const HOLE_Z := 5.0
const HOLE_W := 0.4
const HOLE_H := 0.3
## The groove: from its funnel by the bars, all the way round the room
## (under the bars' wall), to the third plate.
const GROOVE := [Vector3(1.8, 0, -14.43), Vector3(-10.9, 0, -14.43), Vector3(-13.05, 0, -11.73),
	Vector3(-13.05, 0, 10.97), Vector3(-10.8, 0, 13.72), Vector3(10.4, 0, 13.72),
	Vector3(12.75, 0, 10.87), Vector3(12.75, 0, -6.33), Vector3(10.0, 0, -6.33)]
const GROOVE_SPEED := 8.0
const GROOVE_DARK := Color(0.11, 0.1, 0.09)
const PLATE_R := 0.42

var _door_solid: CSGBox3D = null


func _ready() -> void:
	_rng.seed = hash(kind) + 977
	match kind:
		"arrival":
			_arrival()
		"hall":
			_hall()
		"puzzle":
			_puzzle()
		"hunters":
			_hunters()
	_stonework()


# --- The rooms -----------------------------------------------------------------

func _arrival() -> void:
	# The miners' lamps, brought down.
	for k in 2:
		if spot("lamp_%d" % k):
			_post_lamp(_at("lamp_%d" % k), true)
	# The way back up: steps rising into the dark.
	var up := spot("door_up")
	if up:
		var w := float(up.get_meta("width", 3.0))
		var out := up.basis.z
		for k in 5:
			Props.box(self, Vector3(w - 0.3, 0.22 + k * 0.22, 0.5), up.position + out * (0.3 + k * 0.48) + Vector3(0, (0.22 + k * 0.22) / 2.0, 0), STONE_DARK.darkened(k * 0.1), Vector3(0, rad_to_deg(up.rotation.y), 0))
	# The cave-in at the end of the side branch: a heap of rock, a hand
	# showing from under it, and a backpack beside it.
	if spot("rubble"):
		var at := _at("rubble")
		for k in 16:
			var s := _rng.randf_range(0.4, 1.1)
			var off := Vector3(_rng.randf_range(-1.6, 1.6), s * 0.35 + _rng.randf_range(0.0, 0.5), _rng.randf_range(-1.3, 1.3))
			Props.box(self, Vector3(s, s * 0.75, s), at + off, ROCK.darkened(_rng.randf_range(0.0, 0.25)), Vector3(_rng.randf_range(-25, 25), _rng.randf_range(0, 90), _rng.randf_range(-25, 25)))
		_solid(Vector3(3.6, 1.6, 3.0), at + Vector3(0, 0.8, 0))
	if spot("hand"):
		# Palm down, limp, out from under the rocks: a sleeve and a glove.
		var h := Props.node(self, _at("hand"), rad_to_deg((_at("hand") - _at("rubble")).normalized().signed_angle_to(Vector3.FORWARD, Vector3.DOWN)))
		Props.box(h, Vector3(0.16, 0.13, 0.42), Vector3(0, 0.08, -0.1), CLOTH.darkened(0.2))
		Props.box(h, Vector3(0.15, 0.06, 0.16), Vector3(0, 0.04, -0.38), LEATHER)
		for f in 3:
			Props.box(h, Vector3(0.035, 0.03, 0.09), Vector3(-0.05 + f * 0.05, 0.02, -0.5), LEATHER, Vector3(-10, 0, 0))
	if spot("backpack"):
		var p := Props.node(self, _at("backpack"), 25.0)
		Props.box(p, Vector3(0.55, 0.6, 0.32), Vector3(0, 0.3, 0), CLOTH, Vector3(0, 0, 8))
		Props.box(p, Vector3(0.56, 0.22, 0.34), Vector3(0.02, 0.56, 0.0), CLOTH.darkened(0.15), Vector3(0, 0, 8))
		Props.box(p, Vector3(0.06, 0.5, 0.36), Vector3(-0.18, 0.32, 0), LEATHER, Vector3(0, 0, 8))
		Props.box(p, Vector3(0.06, 0.5, 0.36), Vector3(0.18, 0.32, 0), LEATHER, Vector3(0, 0, 8))
		if not FieldState.flag("marble_bag"):
			_examine(p, "Look", _the_body)


func _hall() -> void:
	# A pillar in each corner of the six sides, and a six-sided inlay in the
	# floor.
	var c := _at("centre")
	for k in 6:
		var a := deg_to_rad(k * 60.0)  # the corners (the drawing's six sides have flat tops)
		var p := c + Vector3(cos(a), 0, sin(a)) * 4.85
		Props.box(self, Vector3(0.7, 2.8, 0.7), p + Vector3(0, 1.4, 0), STONE_DARK, Vector3(0, -rad_to_deg(a), 0))
		Props.box(self, Vector3(0.9, 0.2, 0.9), p + Vector3(0, 2.8, 0), STONE, Vector3(0, -rad_to_deg(a), 0))
		_solid(Vector3(0.75, 2.0, 0.75), p + Vector3(0, 1.0, 0), -rad_to_deg(a))
	Props.cyl(self, 2.2, 2.2, 0.02, c + Vector3(0, 0.01, 0), STONE_DARK, Vector3(0, 30, 0), 6)
	Props.cyl(self, 1.7, 1.7, 0.03, c + Vector3(0, 0.015, 0), STONE.darkened(0.05), Vector3(0, 30, 0), 6)
	Props.cyl(self, 0.5, 0.5, 0.04, c + Vector3(0, 0.02, 0), MORTAR, Vector3(0, 30, 0), 6)
	# The west doorway: a stone slab, grooves running from it to the east.
	var west := spot("at_west")
	if west:
		var w := float(west.get_meta("width", 3.0))
		var inward := -west.basis.z
		var at := west.position - inward * 1.0
		_door = Props.node(self, at, rad_to_deg(west.rotation.y))
		Props.box(_door, Vector3(w + 0.4, 2.6, 0.4), Vector3(0, 1.3, 0), STONE_DARK)
		for k in 3:
			Props.box(_door, Vector3(w * 0.8, 0.05, 0.05), Vector3(0, 0.8 + k * 0.5, -0.21), MORTAR)
		Props.box(_door, Vector3(0.5, 0.5, 0.06), Vector3(0, 1.4, -0.22), Color(0.36, 0.33, 0.27))
		# The grooves across the floor to the east doorway.
		var east := spot("at_east")
		if east:
			var a := at + inward * 0.4
			var b := east.position
			var d := b - a
			d.y = 0.0
			Props.box(self, Vector3(0.08, 0.03, d.length()), (a + b) / 2.0 + Vector3(0, 0.015, 0), MORTAR, Vector3(0, rad_to_deg(atan2(-d.x, -d.z)), 0))
		if FieldState.flag("mine2_puzzle_solved"):
			_door.position.y = -2.7  # sunk into the floor: open
		else:
			_door_solid = _solid(Vector3(w + 0.6, 2.6, 0.8), at + Vector3(0, 1.3, 0), rad_to_deg(west.rotation.y))
			var look := Props.node(_door, Vector3(0, 0, -0.6))
			_examine(look, "Look", _door_shut)


## The marble puzzle (reworked with Thiago: it was hard to aim): iron bars
## across the room, stone out to the walls, and three plates. One is on the
## party's side, to step on. One is behind a small hole low in the stone:
## a marble into its mouth goes straight through. The last is at the end
## of a groove: a marble into its funnel, by the bars, runs all the way
## round the room, under the wall, onto it.
func _puzzle() -> void:
	var c := _at("centre")
	bars_x = c.x + BARS_X
	var iron := Color(0.24, 0.24, 0.26)
	# The bars: posts with narrow gaps across the middle third.
	for k in 4:
		for side in [-1.0, 1.0]:
			var z: float = side * (0.25 + k * 0.5)
			Props.box(self, Vector3(0.12, 2.4, 0.12), Vector3(bars_x, 1.2, c.z + z), iron)
			var post := _solid(Vector3(0.12, 2.4, 0.12), Vector3(bars_x, 1.2, c.z + z))
			post.add_to_group("puzzle_bars")
	Props.box(self, Vector3(0.16, 0.12, GAP * 2.0 + 0.2), Vector3(bars_x, 2.4, c.z), iron)
	Props.box(self, Vector3(0.16, 0.08, GAP * 2.0 + 0.2), Vector3(bars_x, 0.04, c.z), iron)
	# Stone either side, out to the walls; the south side has the hole.
	var far := GAP + 12.8
	var pieces := [[-far, -GAP], [GAP, HOLE_Z - HOLE_W / 2.0], [HOLE_Z + HOLE_W / 2.0, far]]
	for piece in pieces:
		var length: float = piece[1] - piece[0]
		var mid: float = c.z + (piece[0] + piece[1]) / 2.0
		Props.box(self, Vector3(0.5, 2.6, length), Vector3(bars_x, 1.3, mid), STONE_DARK)
		_solid(Vector3(0.5, 2.6, length), Vector3(bars_x, 1.3, mid))
	# Over the hole.
	var hole := Vector3(bars_x, 0, c.z + HOLE_Z)
	Props.box(self, Vector3(0.5, 2.6 - HOLE_H, HOLE_W), hole + Vector3(0, HOLE_H + (2.6 - HOLE_H) / 2.0, 0), STONE_DARK)
	_solid(Vector3(0.5, 2.6 - HOLE_H, HOLE_W), hole + Vector3(0, HOLE_H + (2.6 - HOLE_H) / 2.0, 0))
	Props.box(self, Vector3(0.54, 0.06, HOLE_W + 0.16), hole + Vector3(0, HOLE_H + 0.03, 0), STONE)  # a lintel
	for side in [-1.0, 1.0]:
		var mid: float = c.z + side * (GAP + 6.4)
		for h in [0.75, 1.5]:
			Props.box(self, Vector3(0.52, 0.04, 12.6), Vector3(bars_x, h, mid), MORTAR)
	# The hole's mouth: a marble into it goes straight through.
	var mouth := Props.node(self, hole + Vector3(-0.4, 0, 0))
	mouth.add_to_group("marble_chute")
	mouth.add_to_group("marble_target")
	mouth.set_meta("radius", 0.35)
	mouth.set_meta("dir", Vector3(1, 0, 0))
	for k in 2:  # a little stone lip either side of the mouth
		Props.box(self, Vector3(0.3, 0.08, 0.06), hole + Vector3(-0.38, 0.04, (k * 2 - 1) * (HOLE_W / 2.0 + 0.03)), STONE)
	# Straight lines in the floor through it, to its plate.
	_groove_strip(c + Vector3(BARS_X - 3.0, 0, HOLE_Z), hole + Vector3(-0.25, 0, 0))
	_groove_strip(hole + Vector3(0.25, 0, 0), c + PLATES[1] - Vector3(PLATE_R + 0.08, 0, 0))
	# The groove, and its funnel.
	for k in GROOVE.size() - 1:
		_groove_strip(c + GROOVE[k], c + GROOVE[k + 1])
	for k in GROOVE.size():
		Props.cyl(self, 0.13, 0.13, 0.016, c + GROOVE[k] + Vector3(0, 0.008, 0), GROOVE_DARK, Vector3.ZERO, 8)
	var funnel_at: Vector3 = c + GROOVE[0]
	Props.cyl(self, 0.42, 0.42, 0.05, funnel_at + Vector3(0, 0.025, 0), STONE, Vector3.ZERO, 10)
	Props.cyl(self, 0.3, 0.3, 0.052, funnel_at + Vector3(0, 0.027, 0), GROOVE_DARK, Vector3.ZERO, 10)
	var funnel := Props.node(self, funnel_at)
	funnel.add_to_group("marble_groove")
	funnel.add_to_group("marble_target")
	funnel.set_meta("radius", 0.4)
	funnel.set_meta("on_marble_node", func(m: Node3D) -> bool: return _into_groove(m))
	# Where it goes under the bars' wall: a dark little arch each side.
	for k in GROOVE.size() - 1:
		var a: Vector3 = c + GROOVE[k]
		var b: Vector3 = c + GROOVE[k + 1]
		if (a.x - bars_x) * (b.x - bars_x) < 0.0:
			var z := lerpf(a.z, b.z, (bars_x - a.x) / (b.x - a.x))
			for f in [-1.0, 1.0]:
				Props.box(self, Vector3(0.02, 0.16, 0.24), Vector3(bars_x + f * 0.26, 0.08, z), GROOVE_DARK)
	# The near side: the miners' lamps, and pillars (clear of the lines a
	# marble wants).
	for p in [Vector3(-11.0, 0, -6.0), Vector3(-11.0, 0, 6.0), Vector3(0.4, 0, -9.0), Vector3(0.4, 0, 9.0)]:
		_post_lamp(c + p, true)
	for p in [Vector3(-6.0, 0, -11.0), Vector3(-6.0, 0, 11.0), Vector3(-2.0, 0, -11.0), Vector3(-2.0, 0, 11.0)]:
		Props.box(self, Vector3(0.8, 2.8, 0.8), c + p + Vector3(0, 1.4, 0), STONE_DARK)
		Props.box(self, Vector3(1.0, 0.2, 1.0), c + p + Vector3(0, 2.8, 0), STONE)
		_solid(Vector3(0.85, 2.0, 0.85), c + p + Vector3(0, 1.0, 0))
	# The plates.
	for k in PLATES.size():
		var at: Vector3 = c + PLATES[k]
		var pressed := FieldState.flag("mine2_puzzle_solved")
		Props.cyl(self, PLATE_R + 0.08, PLATE_R + 0.08, 0.04, at + Vector3(0, 0.02, 0), MORTAR, Vector3.ZERO, 10)
		var top := Props.cyl(self, PLATE_R, PLATE_R, 0.06, at + Vector3(0, 0.05 if not pressed else 0.02, 0), Color(0.42, 0.4, 0.34), Vector3.ZERO, 10)
		if pressed:
			_light_plate(top)
		var entry := [at, top, pressed]
		plates.append(entry)
		# The hole's plate: a marble rolling onto it presses it (FieldTools
		# asks). The step plate is stood on; the groove's is fed by the
		# groove.
		if k == 1:
			var plate := Props.node(self, at)
			plate.add_to_group("marble_plate")
			plate.set_meta("radius", PLATE_R)
			plate.set_meta("on_marble", func() -> bool: return _press(entry))
	_player = AudioStreamPlayer.new()
	add_child(_player)


## A sunk line in the floor from a to b: a dark channel with a stone lip
## each side.
func _groove_strip(a: Vector3, b: Vector3) -> void:
	var d := b - a
	d.y = 0.0
	var yaw := rad_to_deg(atan2(-d.x, -d.z))
	var mid := (a + b) / 2.0
	mid.y = 0.0
	Props.box(self, Vector3(0.24, 0.014, d.length()), mid + Vector3(0, 0.007, 0), GROOVE_DARK, Vector3(0, yaw, 0))
	var side := Vector3(-d.z, 0, d.x).normalized()
	for f in [-1.0, 1.0]:
		Props.box(self, Vector3(0.07, 0.03, d.length() + 0.14), mid + side * f * 0.155 + Vector3(0, 0.015, 0), STONE.lightened(0.12), Vector3(0, yaw, 0))


## A marble in the funnel: it runs the groove all the way round the room
## and onto the third plate (or, with that plate already down, it just
## rolls round and drops away at the end).
func _into_groove(m: Node3D) -> bool:
	var c := _at("centre")
	_sound(MineDecor.tone(330.0, 0.08), -20.0)
	var tween := m.create_tween()
	var last := m.global_position
	for p in GROOVE:
		var to := to_global(c + p)
		to.y = m.global_position.y
		tween.tween_property(m, "global_position", to, last.distance_to(to) / GROOVE_SPEED)
		last = to
	tween.tween_callback(func():
		_press(plates[2])
		m.queue_free())
	return true


## A plate pressed, unless it already was (a marble on one is taken by it).
## All three: the hall's door opens.
func _press(p: Array) -> bool:
	if p[2]:
		return false
	p[2] = true
	var top: MeshInstance3D = p[1]
	top.create_tween().tween_property(top, "position:y", 0.02, 0.15)
	_light_plate(top)
	_sound(MineDecor.tone(880.0, 0.12), -16.0)
	if plates.all(func(q): return q[2]):
		_solved()
	return true


func _light_plate(top: MeshInstance3D) -> void:
	top.material_override = Figure.material(Color(0.5, 0.8, 0.95))
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.5, 0.8, 0.95)
	glow.light_energy = 0.6
	glow.omni_range = 1.8
	glow.position = Vector3(0, 0.3, 0)
	top.add_child(glow)


func _solved() -> void:
	FieldState.set_flag("mine2_puzzle_solved")
	await get_tree().create_timer(0.4).timeout
	_sound(MineDecor.tone(55.0, 1.4), -10.0)
	if field == null:
		return
	await get_tree().create_timer(0.8).timeout
	await field.scene_begin(false)
	await field.say("Merlowe", "That's all three.", "merlowe", field.party[2].figure)
	await field.say("Albert", "Did you hear that? Something moved, back in the hall.", "albert", field.party[1].figure, "surprised")
	await field.scene_end()


func _sound(stream: AudioStream, db: float) -> void:
	if _player == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	var percent := Settings.sound_volume() * Settings.master_volume() / 100.0
	p.volume_db = db + linear_to_db(maxf(percent, 0.01) / 100.0)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _hunters() -> void:
	# The Mysterious Door: tall, set into the west wall, a round seal in its
	# middle and lines cut in rings round it.
	var s := spot("mystery_door")
	if s:
		var wall := _nearest_wall(s.position)
		var out: Vector3 = wall.get_meta("out") if wall else Vector3(-1, 0, 0)
		var face := wall.position - out * (wall.size.z / 2.0) if wall else s.position
		var along := wall.basis.x.normalized() if wall else Vector3(0, 0, 1)
		var at := face + along * (s.position - face).dot(along)
		at.y = 0.0
		var d := Props.node(self, at, rad_to_deg(atan2(-out.x, -out.z)))
		var metal := Color(0.36, 0.37, 0.39)
		Props.box(d, Vector3(3.6, 3.4, 0.3), Vector3(0, 1.7, 0.05), STONE_DARK)
		Props.box(d, Vector3(3.0, 3.0, 0.2), Vector3(0, 1.5, 0.2), metal)
		Props.box(d, Vector3(0.06, 3.0, 0.22), Vector3(0, 1.5, 0.22), metal.darkened(0.35))  # the seam down the middle
		Props.cyl(d, 0.75, 0.75, 0.1, Vector3(0, 1.6, 0.32), metal.lightened(0.08), Vector3(90, 0, 0), 12)
		Props.cyl(d, 0.5, 0.5, 0.12, Vector3(0, 1.6, 0.34), metal.darkened(0.2), Vector3(90, 0, 0), 12)
		Props.cyl(d, 0.12, 0.12, 0.14, Vector3(0, 1.6, 0.36), Color(0.45, 0.62, 0.72), Vector3(90, 0, 0), 8)
		for k in 2:
			Props.cyl(d, 1.05 + k * 0.25, 1.05 + k * 0.25, 0.02, Vector3(0, 1.6, 0.31), metal.darkened(0.25), Vector3(90, 0, 0), 16)
		_solid(Vector3(3.6, 3.0, 0.6), at - out * 0.3 + Vector3(0, 1.5, 0), rad_to_deg(wall.rotation.y) if wall else 0.0)


## Cut stone: mortar lines along the walls and a stone kerb at their foot.
func _stonework() -> void:
	var walls := get_parent().get_node_or_null("Geometry")
	if walls == null:
		return
	for w in walls.get_children():
		if not (w is CSGBox3D and String(w.name).begins_with("Wall_")):
			continue
		var box := w as CSGBox3D
		if box.size.x < 1.2:
			continue
		# On the wall itself (its own space), so they're cut away with it.
		var out: Vector3 = box.get_meta("out", Vector3.ZERO)
		var local_out: Vector3 = box.basis.inverse() * out
		var face := -local_out * (box.size.z / 2.0)
		var base := -box.size.y / 2.0
		var length := box.size.x - 1.2
		for h in [0.75, 1.5, 2.25]:
			Props.box(box, Vector3(length, 0.04, 0.04), face - local_out * 0.01 + Vector3(0, base + h, 0), MORTAR)
		Props.box(box, Vector3(length, 0.18, 0.2), face - local_out * 0.08 + Vector3(0, base + 0.09, 0), STONE_DARK)


# --- What happens -------------------------------------------------------------

func _process(delta: float) -> void:
	super._process(delta)
	if field == null or field.in_scene or field.changing or field.leader == null:
		return
	# The step plate: anyone standing on it.
	if kind == "puzzle" and not plates.is_empty() and not plates[0][2]:
		for w in field.party:
			var d: Vector3 = w.global_position - to_global(plates[0][0])
			d.y = 0.0
			if d.length() < PLATE_R + 0.2:
				_press(plates[0])
				break
	var at := field.leader.global_position
	match kind:
		"arrival":
			if not FieldState.flag("mine2_entered") and spot("at_up") and at.distance_to(global_position + _at("at_up")) > 3.0:
				FieldState.set_flag("mine2_entered")
				_banter([
					[1, "Albert", "These walls... someone cut these. Miners don't dig like this.", "albert", "surprised"],
					[2, "Merlowe", "Fitted stone, and hardly any dust. This was opened up recently.", "merlowe", "worried"],
					[1, "Albert", "The ruins the guards talked about?", "albert", "worried"],
					[2, "Merlowe", "Or the way into them.", "merlowe", "neutral"],
				])
		"puzzle":
			if not FieldState.flag("mine2_puzzle_seen") and at.x > global_position.x + _at("centre").x - 12.0:
				FieldState.set_flag("mine2_puzzle_seen")
				if FieldState.flag("marble_bag"):
					_banter([
						[1, "Albert", "Three plates. One's on our side... the other two are behind the bars.", "albert", "worried"],
						[2, "Merlowe", "There's a hole low in that wall, and a groove running round the floor. A marble might manage both.", "merlowe", "happy"],
					])
				else:
					_banter([
						[1, "Albert", "Three plates. One's on our side... the other two are behind the bars.", "albert", "worried"],
						[2, "Merlowe", "Then we need something that can go where we can't. Let's look around.", "merlowe", "neutral"],
					])
		"hall":
			if not FieldState.flag("mine2_hall_seen") and spot("at_south") and at.distance_to(global_position + _at("at_south")) > 2.5:
				FieldState.set_flag("mine2_hall_seen")
				_banter([[1, "Albert", "Six walls, six corners... somebody liked things neat.", "albert", "neutral"]])


func _the_body(f: FieldScene) -> void:
	await f.say("Albert", "Wyr... there's someone under the rocks.", "albert", f.party[1].figure, "worried")
	await f.say("Merlowe", "Gone. A while now. The ceiling came down on them.", "merlowe", f.party[2].figure, "worried")
	await f.say("Albert", "One of the treasure hunters?", "albert", f.party[1].figure, "worried")
	await f.say("Merlowe", "Maybe. You can't tell much from a hand.", "merlowe", f.party[2].figure)
	await f.say("Merlowe", "Their pack's here. Rope, an empty lamp... and a bag of marbles?", "merlowe", f.party[2].figure)
	await f.say("Albert", "Marbles? Wait. I took one out, and the bag's still full.", "albert", f.party[1].figure, "surprised")
	await f.say("Merlowe", "Take it. We'll tell the camp about them when we're back up.", "merlowe", f.party[2].figure)
	FieldState.set_flag("marble_bag")
	FieldState.add_tool("marble_bag")
	f.show_message("Got the Bottomless Marble Bag.")
	for n in get_tree().get_nodes_in_group("talkable"):
		if is_ancestor_of(n) and n.get_meta("on_talk") == _the_body:
			n.remove_from_group("talkable")


func _door_shut(f: FieldScene) -> void:
	await f.say("Merlowe", "It won't move. No handle, no keyhole... just these grooves, running off to the east.", "merlowe", f.party[2].figure)
	await f.say("Albert", "Then something over there opens it.", "albert", f.party[1].figure)


## The puzzle's solved: the hall's west door sinks into the floor.
func open_door() -> void:
	FieldState.set_flag("mine2_puzzle_solved")
	if _door_solid:
		_door_solid.queue_free()
		_door_solid = null
	if _door:
		var tween := _door.create_tween()
		tween.tween_property(_door, "position:y", -2.7, 2.0).set_trans(Tween.TRANS_SINE)
		for n in _door.find_children("*", "Node3D", true, false):
			n.remove_from_group("talkable")
