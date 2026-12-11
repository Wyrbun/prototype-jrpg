class_name FieldsDecor
extends MineDecor
## Dresses the three rooms of the Southern Geldast Fields ("causeway",
## "relay", "threshold") and runs their exploration beats, traversal
## helpers (FieldLedge / FieldLadder), Marble Bag switch, save terminal,
## and Wyr & Aurora dialogue.

const Ledge := preload("res://scripts/field/field_ledge.gd")
const Ladder := preload("res://scripts/field/field_ladder.gd")

const STALKER_SCENE := "res://scenes/characters/brush_stalker.tscn"
const DRONE_SCENE := "res://scenes/characters/stray_relay_drone.tscn"
const RAM_SCENE := "res://scenes/characters/ironback_ram.tscn"

const C_GRASS := Color(0.30, 0.38, 0.24)
const C_ROAD := Color(0.45, 0.43, 0.38)
const C_CONCRETE := Color(0.47, 0.46, 0.43)
const C_RUST := Color(0.44, 0.30, 0.20)
const C_ROCK := Color(0.39, 0.37, 0.33)
const C_AMBER := Color(1.0, 0.72, 0.22)

var _field: FieldScene = null
var _latch_lamp: MeshInstance3D = null
var _grate: Node3D = null
var _pass_trigger: Node3D = null
var _keeper_trigger: Node3D = null
var _pulse_light: OmniLight3D = null
var _pulse_t := 0.0


func _ready() -> void:
	match kind:
		"causeway":
			_build_causeway()
		"relay":
			_build_relay()
		"threshold":
			_build_threshold()


func _process(delta: float) -> void:
	if _pulse_light:
		_pulse_t += delta
		# Faint, uneven heartbeat pulse on the buried Architects' pylon.
		var beat := pow(maxf(sin(_pulse_t * 2.1), 0.0), 4.0) + 0.55 * pow(maxf(sin(_pulse_t * 2.1 - 0.75), 0.0), 6.0)
		_pulse_light.light_energy = 0.25 + 1.15 * beat


func field_enter(f: FieldScene) -> void:
	_field = f
	match kind:
		"causeway":
			if not FieldState.flag("fields_causeway_entered"):
				FieldState.set_flag("fields_causeway_entered")
				await f.scene_begin(false)
				await _causeway_intro(f)
				await f.scene_end()
		"relay":
			if not FieldState.flag("fields_relay_pulse"):
				FieldState.set_flag("fields_relay_pulse")
				await f.scene_begin(false)
				await _relay_intro(f)
				await f.scene_end()
		"threshold":
			_refresh_threshold_pass()


# --- Room 1: fields_causeway ---------------------------------------------------

func _build_causeway() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4101
	# Flagstone roadbed running north (-Z) to south (+Z).
	Props.road(self, Vector3(0, 0.02, -23.0), 46.0, 6.2, rng)
	Props.grass(self, Vector3(-11.0, 0, 0), Vector2(12.0, 40.0), 46, rng)
	Props.grass(self, Vector3(11.0, 0, 0), Vector2(12.0, 40.0), 46, rng)

	# Salvaged Architects' retaining walls along the verges.
	for z in [-16.0, -8.5, 4.5, 14.0]:
		Props.box(self, Vector3(0.65, 0.85, 5.2), Vector3(-4.2, 0.425, z), C_CONCRETE)
		_solid(Vector3(0.7, 0.9, 5.3), Vector3(-4.2, 0.45, z))
	# East verge retaining wall enclosing the off-road cache pocket (clean non-overlapping corners).
	Props.box(self, Vector3(0.7, 0.95, 10.4), Vector3(5.8, 0.475, -4.0), C_CONCRETE)
	_solid(Vector3(0.75, 1.0, 10.6), Vector3(5.8, 0.5, -4.0))
	Props.box(self, Vector3(8.1, 1.12, 0.7), Vector3(9.5, 0.56, -9.2), C_CONCRETE.darkened(0.05))
	_solid(Vector3(8.1, 1.12, 0.75), Vector3(9.5, 0.56, -9.2))
	Props.box(self, Vector3(8.1, 1.12, 0.7), Vector3(9.5, 0.56, 1.2), C_CONCRETE.darkened(0.05))
	_solid(Vector3(8.1, 1.12, 0.75), Vector3(9.5, 0.56, 1.2))
	Props.box(self, Vector3(0.7, 1.08, 9.7), Vector3(13.2, 0.54, -4.0), C_CONCRETE)
	_solid(Vector3(0.75, 1.1, 10.4), Vector3(13.2, 0.55, -4.0))
	# Salvaged concrete rebar stubs & weathered cap stones on the verge walls.
	for rz in [-13.4, -5.9, 7.1]:
		Props.box(self, Vector3(0.06, 0.42, 0.06), Vector3(-4.2, 0.95, rz), C_RUST, Vector3(10, 0, -14))
	Props.box(self, Vector3(1.6, 0.14, 0.76), Vector3(9.4, 1.16, -9.2), C_CONCRETE.darkened(0.12), Vector3(0, 0, 2))
	Props.box(self, Vector3(1.4, 0.14, 0.76), Vector3(10.8, 1.16, 1.2), C_CONCRETE.darkened(0.1), Vector3(0, 0, -3))

	# Two-way contextual ledge hop over the east retaining wall to the cache.
	Ledge.make(self, Vector3(4.6, 0.0, -4.0), Vector3(7.2, 0.0, -4.0), true, 1.05, {
		"name": "CausewayWallLedge",
		"on_land": func(f: FieldScene, to_b: bool):
			if to_b and not FieldState.flag("fields_causeway_pack_seen"):
				FieldState.set_flag("fields_causeway_pack_seen")
				await f.say("Aurora", "Someone left their pack behind the wall. Or didn't come back for it.", "aurora", null)
				await f.say("Wyr", "Either way, we can use it.", "wyr", f.leader.figure)
	})

	# Off-road cache inside the east wall pocket (75 Marks + 1 Potion).
	var pack := _chest("fields_causeway_pack", Vector3(11.2, 0.0, -4.0), -90.0, {"marks": 75})
	var open_node := pack.get_node_or_null("Open")
	if open_node:
		open_node.set_meta("on_talk", func(f: FieldScene):
			await _open_chest(f, pack)
			FieldState.pouch["Potion"] = int(FieldState.pouch.get("Potion", 0)) + 1
			f.show_message("Found a Potion too."))

	# Weathered roadside conduit marker (optional examine).
	var marker := Props.node(self, Vector3(-4.4, 0.0, -14.0))
	marker.name = "RoadsideMarker"
	Props.box(marker, Vector3(0.42, 1.25, 0.34), Vector3(0, 0.625, 0), C_CONCRETE.darkened(0.08))
	Props.box(marker, Vector3(0.48, 0.14, 0.40), Vector3(0, 1.22, 0), C_RUST)
	_solid(Vector3(0.55, 1.3, 0.45), Vector3(-4.4, 0.65, -14.0))
	var m_look := Props.node(marker, Vector3(0.65, 0.0, 0.0))
	_examine(m_look, "Look", func(f: FieldScene):
		await f.say("Wyr", "Old milepost. The numbers are worn flat.", "wyr", f.leader.figure)
		await f.say("Aurora", "Not a milepost. A power-line marker. ...Don't worry. That line's been dead for centuries.", "aurora", null)
		await f.say("Wyr", "Good to know.", "wyr", f.leader.figure))

	# Distant roadside rubble for PS1 silhouette variety.
	Props.rubble(self, Vector3(-13.5, 0, 13.0), 3.0, 6, rng, [C_ROCK, C_CONCRETE])
	Props.rubble(self, Vector3(12.5, 0, 11.0), 3.0, 6, rng, [C_ROCK, C_CONCRETE])


func _causeway_intro(f: FieldScene) -> void:
	await f.say("Aurora", "It's quiet out here.", "aurora", null)
	await f.say("Wyr", "Give it a minute. The road doesn't stay quiet for long.", "wyr", f.leader.figure)
	await f.say("Aurora", "Look at the wall by the verge. That isn't quarry stone—that's poured concrete. From one of our roads, cut into blocks.", "aurora", null)
	await f.say("Wyr", "If it holds up a road, Geldast uses it.", "wyr", f.leader.figure)
	await f.say("Aurora", "...Strange, walking on pieces of a world I can't quite remember.", "aurora", null)
	await f.say("Wyr", "First time out here without Albert and Merlowe.", "wyr", f.leader.figure)
	await f.say("Aurora", "You still have me. ...For whatever that's worth on a road.", "aurora", null)


# --- Room 2: fields_relay ------------------------------------------------------

func _build_relay() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4202
	Props.grass(self, Vector3(0, 0, 0), Vector2(34.0, 38.0), 70, rng)

	# Half-buried Architects' relay pylons in the central basin (collar & conduit share the tilt).
	var pylon_pos := [Vector3(-2.5, 0, -8.0), Vector3(5.2, 0, -4.5), Vector3(1.5, 0, 6.5)]
	for i in pylon_pos.size():
		var p: Vector3 = pylon_pos[i]
		var tilt := Vector3(12, 18 * i, -8) if i != 1 else Vector3(4, 0, 0)
		var pyl := Props.node(self, p)
		pyl.rotation_degrees = tilt
		Props.box(pyl, Vector3(1.3, 3.4, 1.3), Vector3(0, 1.5, 0), C_CONCRETE)
		Props.box(pyl, Vector3(1.5, 0.28, 1.5), Vector3(0, 2.75, 0), C_RUST)
		Props.box(pyl, Vector3(0.08, 0.55, 0.08), Vector3(0.3, 3.3, -0.2), C_RUST, Vector3(8, 0, -10))
		if i == 1:
			Props.box(pyl, Vector3(0.14, 1.56, 0.42), Vector3(-0.68, 1.55, 0), Props.STEEL_DARK)
			Props.glow(pyl, Vector3(0.18, 1.4, 0.26), Vector3(-0.72, 1.55, 0), C_AMBER)
		_solid(Vector3(1.5, 3.0, 1.5), p + Vector3(0, 1.5, 0))
	# Pulsing amber conduit light on the active pylon.
	_pulse_light = Props.light(self, Vector3(4.1, 1.7, -4.5), C_AMBER, 0.8, 6.5)
	var pylon_hum := AudioStreamPlayer3D.new()
	pylon_hum.stream = MineDecor.hum_loop()
	pylon_hum.unit_size = 2.0
	pylon_hum.max_distance = 16.0
	pylon_hum.position = Vector3(5.2, 1.6, -4.5)
	add_child(pylon_hum)
	pylon_hum.play()

	# Raised relay catwalk (Y = 2.6) on the west side with rusted back-edge railing.
	_platform(Vector3(-10.5, 2.6, -1.0), Vector3(7.0, 2.6, 13.0), C_CONCRETE.darkened(0.08))
	for rz in [-7.2, -3.2, 0.8, 4.8]:
		Props.box(self, Vector3(0.08, 0.95, 0.08), Vector3(-13.85, 3.075, rz), C_RUST)
	Props.box(self, Vector3(0.08, 0.08, 12.1), Vector3(-13.85, 3.52, -1.2), C_RUST)
	Props.box(self, Vector3(0.06, 0.06, 12.1), Vector3(-13.85, 3.12, -1.2), C_RUST.darkened(0.15))
	# Rusted steel ladder up to the catwalk (faces +X into the basin -> yaw = PI/2).
	Ladder.make(self, Vector3(-7.0, 0.0, -3.0), 2.6, 90.0, "steel", {
		"name": "RelayCatwalkLadder",
		"on_finish": func(f: FieldScene, going_up: bool):
			if going_up and not FieldState.flag("fields_relay_keeper"):
				await _play_keeper_beat(f)
	})

	# Elevated side alcove across a 3.3m gap south of the catwalk (Y = 2.6).
	_platform(Vector3(-10.5, 2.6, 11.0), Vector3(7.0, 2.6, 4.4), C_CONCRETE.darkened(0.12))
	Ledge.make(self, Vector3(-10.5, 2.6, 5.2), Vector3(-10.5, 2.6, 9.1), true, 1.0, {
		"name": "RelayCatwalkGap",
	})

	# Marble Bag service latch on an isolated concrete strut west of the alcove (Y = 2.6).
	_platform(Vector3(-16.2, 2.6, 11.0), Vector3(2.2, 2.6, 2.2), C_RUST.darkened(0.15))
	# Overhead conduit cable visually linking the latch strut to the alcove grate.
	Props.box(self, Vector3(2.3, 0.07, 0.07), Vector3(-15.0, 2.45, 11.0), Props.STEEL_DARK)
	var latch_at := Vector3(-16.2, 2.6, 11.0)
	var latch := Props.node(self, latch_at)
	latch.name = "RelayLatch"
	Props.box(latch, Vector3(0.7, 0.14, 0.7), Vector3(0, 0.07, 0), Props.STEEL_DARK)
	_latch_lamp = Props.glow(latch, Vector3(0.32, 0.18, 0.32), Vector3(0, 0.18, 0),
			Color(0.35, 0.88, 0.45) if FieldState.flag("fields_relay_latch") else C_AMBER)
	latch.add_to_group("marble_plate")
	latch.add_to_group("marble_target")
	latch.set_meta("radius", 0.65)
	latch.set_meta("reach", 10.0)
	latch.set_meta("on_marble", func() -> bool:
		return _trip_relay_latch())

	# Side-alcove chest locked behind a rusted grate until the Marble Bag latch trips.
	var cache := _chest("fields_relay_cache", Vector3(-10.5, 2.6, 12.2), 180.0, {"marks": 120}, "fields_relay_latch")
	if not FieldState.flag("fields_relay_latch"):
		_grate = Props.node(self, Vector3(-10.5, 2.6, 11.1))
		_grate.name = "AlcoveGrate"
		for bx in [-0.7, -0.35, 0.0, 0.35, 0.7]:
			Props.box(_grate, Vector3(0.06, 1.2, 0.06), Vector3(bx, 0.6, 0), C_RUST)
		Props.box(_grate, Vector3(1.6, 0.08, 0.08), Vector3(0, 1.15, 0), C_RUST)

	# Save terminal on the far southeast edge of the basin.
	_build_relay_terminal(Vector3(10.5, 0.0, 12.5))


func _build_relay_terminal(at: Vector3) -> void:
	terminal_entry = "from_terminal"
	var t := Props.node(self, at, -90.0)
	t.name = "RelayTerminal"
	Props.box(t, Vector3(1.3, 2.1, 0.55), Vector3(0, 1.05, 0), Props.STEEL_DARK)
	Props.box(t, Vector3(0.86, 0.64, 0.06), Vector3(0, 1.55, 0.28), Color(0.06, 0.12, 0.08))
	screen = Label3D.new()
	screen.text = "> RELAY
> _"
	screen.font_size = 24
	screen.pixel_size = SCREEN_PIXEL
	screen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen.width = SCREEN_W / SCREEN_PIXEL
	screen.modulate = Color(0.55, 0.95, 0.62)
	screen.outline_size = 0
	screen.shaded = false
	screen.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	screen.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	screen.position = Vector3(-0.21, 1.79, 0.325)
	t.add_child(screen)
	Props.light(t, Vector3(0, 1.6, 0.7), Color(0.5, 0.95, 0.6), 0.35, 2.6)
	_solid(Vector3(0.7, 2.1, 1.4), at + Vector3(0, 1.05, 0))
	var use_at := Props.node(t, Vector3(0, 0, 0.85))
	use_at.name = "TerminalUse"
	_examine(use_at, "Use", func(f: FieldScene):
		if not FieldState.flag("fields_relay_keeper"):
			await _play_keeper_beat(f)
		await _use_terminal(f))
	use_at.set_meta("save_terminal", true)


func _terminal_first_words(_f: FieldScene) -> void:
	pass


func _terminal_after_words(_f: FieldScene) -> void:
	pass


func _trip_relay_latch() -> bool:
	if FieldState.flag("fields_relay_latch"):
		return false
	FieldState.set_flag("fields_relay_latch")
	if _latch_lamp:
		var mat := _latch_lamp.material_override as StandardMaterial3D
		if mat:
			mat.albedo_color = Color(0.35, 0.88, 0.45)
			mat.emission = Color(0.35, 0.88, 0.45)
	if _grate and is_instance_valid(_grate):
		_grate.queue_free()
		_grate = null
	var cache: Node3D = chests.get("fields_relay_cache")
	if cache:
		var look := cache.get_node_or_null("Open")
		if look:
			look.add_to_group("talkable")
	_sound(MineDecor.tone(660.0, 0.14), -12.0)
	if _field and not _field.in_scene:
		_play_latch_lines.call_deferred(_field)
	return true


func _play_latch_lines(f: FieldScene) -> void:
	await f.scene_begin(false)
	await f.say("Aurora", "A marble, against a service latch. ...And it worked.", "aurora", null)
	await f.say("Wyr", "It opened.", "wyr", f.leader.figure)
	await f.say("Aurora", "I'll remember to put that in the Queen's report.", "aurora", null)
	await f.scene_end()


func _relay_intro(f: FieldScene) -> void:
	await f.say("Aurora", "Wyr. ...Hold still a moment.", "aurora", null)
	await f.say("Wyr", "What is it? Machines?", "wyr", f.leader.figure)
	await f.say("Aurora", "No. Beneath the grass—those pylons. One of them is still humming.", "aurora", null)
	await f.say("Wyr", "I don't hear anything.", "wyr", f.leader.figure)
	await f.say("Aurora", "You wouldn't. It's faint, and uneven... like a heartbeat that keeps skipping. A relay, maybe. Still trying to reach something south of here.", "aurora", null)
	await f.say("Wyr", "Like the compound under the mine?", "wyr", f.leader.figure)
	await f.say("Aurora", "Maybe. Or something larger. Be careful.", "aurora", null)


func _play_keeper_beat(f: FieldScene) -> void:
	FieldState.set_flag("fields_relay_keeper")
	await f.say("Aurora", "Wyr.", "aurora", null)
	await f.say("Wyr", "Hm?", "wyr", f.leader.figure)
	await f.say("Aurora", "Back in the Castle, when the King called you my keeper... you didn't argue.", "aurora", null)
	await f.say("Wyr", "You don't argue with the King. Not with the Queen looking at you like that.", "wyr", f.leader.figure)
	await f.say("Aurora", "Fair. Still—I'm not a relic you have to carry. If this gets too dangerous, you can say so.", "aurora", null)
	await f.say("Wyr", "I agreed to see this through. Besides... you're the only one who knows what we're looking for.", "wyr", f.leader.figure)
	await f.say("Aurora", "...Half of what we're looking for. The rest is still blank. Thank you, Wyr.", "aurora", null)


# --- Room 3: fields_threshold --------------------------------------------------

func _build_threshold() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4303
	Props.grass(self, Vector3(0, 0, -12.0), Vector2(28.0, 14.0), 34, rng)
	Props.grass(self, Vector3(0, 3.0, 8.0), Vector2(28.0, 18.0), 36, rng)

	# Elevated Southern Ridge Overlook (Y = 3.0, Z = -3..21).
	_platform(Vector3(0.0, 3.0, 9.0), Vector3(34.0, 3.0, 24.0), C_ROCK)

	# Steel ladder scaling the ridge retaining wall (bottom faces -Z -> yaw = PI).
	Ladder.make(self, Vector3(-4.0, 0.0, -3.0), 3.0, 180.0, "steel", {
		"name": "RidgeLadder",
		"on_finish": func(f: FieldScene, going_up: bool):
			if going_up and not FieldState.flag("fields_threshold_overlook"):
				FieldState.set_flag("fields_threshold_overlook")
				await f.say("Wyr", "There's the pass. And a long road after it.", "wyr", f.leader.figure)
				await f.say("Aurora", "The hum from the relay points that way. Straight through the broken arch.", "aurora", null)
				await f.say("Wyr", "Think one of your missing pieces is out there?", "wyr", f.leader.figure)
				await f.say("Aurora", "I don't know. Only that the quiet feels less empty the further south we go.", "aurora", null)
				await f.say("Wyr", "Then we keep going.", "wyr", f.leader.figure)
	})

	# One-way drop-down ledge on the east side of the ridge back to the lower approach.
	Ledge.make(self, Vector3(6.5, 3.0, -2.2), Vector3(6.5, 0.0, -5.0), false, 0.75, {
		"name": "RidgeDropShortcut",
	})

	# Broken Architects' archway marking the southern pass (Y = 3.0, Z = 16.5).
	Props.box(self, Vector3(1.1, 4.4, 1.1), Vector3(-3.6, 5.2, 16.5), C_CONCRETE)
	Props.box(self, Vector3(1.3, 0.3, 1.3), Vector3(-3.6, 3.15, 16.5), C_CONCRETE.darkened(0.12))
	Props.box(self, Vector3(1.1, 3.6, 1.1), Vector3(3.6, 4.8, 16.5), C_CONCRETE)
	Props.box(self, Vector3(1.3, 0.3, 1.3), Vector3(3.6, 3.15, 16.5), C_CONCRETE.darkened(0.12))
	Props.box(self, Vector3(4.6, 0.85, 1.2), Vector3(-1.4, 7.3, 16.5), C_CONCRETE, Vector3(0, 0, -6))
	# Anchored rebar rods jutting from the sheared lintel and right pillar, plus fallen chunks.
	Props.box(self, Vector3(1.1, 0.08, 0.08), Vector3(1.1, 7.05, 16.3), C_RUST, Vector3(0, 6, -14))
	Props.box(self, Vector3(0.85, 0.08, 0.08), Vector3(1.0, 7.28, 16.7), C_RUST, Vector3(0, -8, -4))
	Props.box(self, Vector3(0.08, 0.75, 0.08), Vector3(3.4, 6.85, 16.4), C_RUST, Vector3(10, 0, 12))
	Props.box(self, Vector3(0.08, 0.55, 0.08), Vector3(3.85, 6.75, 16.65), C_RUST, Vector3(-8, 0, -15))
	Props.rubble(self, Vector3(2.8, 3.0, 16.2), 1.4, 5, rng, [C_CONCRETE, C_ROCK])
	_solid(Vector3(1.2, 4.4, 1.2), Vector3(-3.6, 5.2, 16.5))
	_solid(Vector3(1.2, 3.6, 1.2), Vector3(3.6, 4.8, 16.5))

	# Pass trigger at the archway (gatekeeper pack first, then southern pass beat).
	_pass_trigger = Props.node(self, Vector3(0.0, 3.0, 15.2))
	_pass_trigger.name = "PassArchTrigger"
	_examine(_pass_trigger, "Cross", _on_pass_arch)
	_pass_trigger.set_meta("marker_y", 1.5)


func _refresh_threshold_pass() -> void:
	if _pass_trigger == null:
		return
	if FieldState.flag("fields_threshold_cleared"):
		_pass_trigger.set_meta("examine", "Continue")
	else:
		_pass_trigger.set_meta("examine", "Approach")


func _on_pass_arch(f: FieldScene) -> void:
	if not FieldState.flag("fields_threshold_cleared"):
		await f.say("Aurora", "There's something by the arch. More than one.", "aurora", null)
		await f.say("Wyr", "Then we clear them out.", "wyr", f.leader.figure)
		FieldState.set_flag("fields_threshold_cleared")
		_refresh_threshold_pass()
		await f.start_set_fight([
			{"scene": RAM_SCENE, "pos": Vector3(-1.6, 3.0, 16.0), "facing": 0.0, "name": "PassRam"},
			{"scene": STALKER_SCENE, "pos": Vector3(1.8, 3.0, 15.6), "facing": 0.0, "name": "PassStalker"},
		], {"kind": "fields_threshold_pack", "can_escape": true})
		return
	if not FieldState.flag("fields_threshold_crossed"):
		FieldState.set_flag("fields_threshold_crossed")
		await f.say("Aurora", "Past Geldast's reach now.", "aurora", null)
		await f.say("Wyr", "Just the road.", "wyr", f.leader.figure)
		await f.say("Aurora", "The Queen is still going to want that report, Wyr.", "aurora", null)
		await f.say("Wyr", "...Let's find the ruin first.", "wyr", f.leader.figure)
	else:
		await f.say("Wyr", "The road south stretches on toward the ruins.", "wyr", f.leader.figure)


# --- Helpers -------------------------------------------------------------------

func _platform(top_center: Vector3, size: Vector3, color: Color) -> void:
	var mid := Vector3(top_center.x, top_center.y - size.y * 0.5, top_center.z)
	Props.box(self, size, mid, color)
	_solid(size, mid)
