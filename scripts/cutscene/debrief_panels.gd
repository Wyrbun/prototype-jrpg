class_name DebriefPanels
## The six memory panels of the Captain's debriefing (Thiago, 8 Dec; the
## script is claude/prologue-debriefing-script.md in the project): each one
## a real room of the Ruins, re-staged as Wyr tells it.
##
##   stairs    the stairs under the mine; old walls, a lamp that still burns
##   sorting   the sorting floor's automatons rolling in their grooves
##   breach    the assembly hall: the Haywire Automaton tears through the wall
##   fall      the corridor floor giving way; Wyr and the machine fall
##   light     the dark; a light opening over Wyr, lying on the floor
##   down      the helmet off, the machine gone dark

const NAMES := ["stairs", "sorting", "breach", "fall", "light", "down"]
const KNIGHT := "res://scenes/characters/knight.tscn"
const ROOMS := "res://scenes/field/rooms/"


## Builds the panel `which` under `parent` (a CanvasLayer), `width` pixels
## across, staged and framed (not yet shown: slide_in() shows it).
static func make(parent: Node, which: String, width: float) -> MemoryPanel:
	match which:
		"stairs":
			return _stairs(parent, width)
		"sorting":
			return _sorting(parent, width)
		"breach":
			return _breach(parent, width)
		"fall":
			return _fall(parent, width)
		"light":
			return _light(parent, width)
		"down":
			return _down(parent, width)
	push_error("DebriefPanels: no panel '%s'" % which)
	return null


## The three as they were then: Wyr's shield and helmet whole, sword out
## (in the Ruins: a dungeon).
static func _party(stage: Node3D, at: Array, yaw: float, armed := true) -> Array:
	var wyr := Actor.make(stage, KNIGHT, at[0], yaw)
	var al := Npc.make(stage, Cast.ALBERT, at[1], yaw)
	var me := Npc.make(stage, Cast.MERLOWE, at[2], yaw)
	wyr.name = "Wyr"
	al.name = "Albert"
	me.name = "Merlowe"
	if not armed:
		Actor.sheathe(wyr)
	return [wyr, al, me]


static func _stairs(parent: Node, width: float) -> MemoryPanel:
	var p := MemoryPanel.make(parent, ROOMS + "compound_stairs.tscn", width)
	var decor := p.room.get_node("Decor") as CompoundDecor
	# The lamp halfway down: on (it came on as they passed), flickering now
	# and then.
	if decor.light:
		decor.light.light_energy = 1.6
		decor.light.omni_range = 9.0
		if decor._lamp:
			decor._lamp.material_override = Figure.material(Color(0.85, 0.9, 0.92))
		_flicker(p, decor.light, 1.6)
	# Coming down, Wyr first (the stairs drop west; a step is 0.25 m).
	_party(p.stage, [Vector3(-6.0, -1.25, 0.0), Vector3(-4.75, -0.75, -0.5), Vector3(-4.0, -0.5, 0.55)], deg_to_rad(90))
	p.frame(Vector3(-8.6, 2.2, 4.6), Vector3(-5.6, -0.6, 0.0), Vector3(0.7, -0.2, -0.4))
	return p


static func _sorting(parent: Node, width: float) -> MemoryPanel:
	var off := ["sort_plate_0", "sort_plate_1", "sort_plate_2", FieldScene.CONSTRUCTS_OFF + ROOMS + "compound_sorting.tscn"]
	var p := MemoryPanel.make(parent, ROOMS + "compound_sorting.tscn", width, off, true)
	var decor := p.room.get_node("Decor") as CompoundDecor
	# The round automatons rolling up and down their grooves, each its own
	# pace (they don't care who's watching).
	var k := 0
	for a in decor.sorters:
		var n := a as Node3D
		var from := Vector3(-6.5 + k * 2.0, n.position.y, n.position.z)
		var to := Vector3(6.5 - k * 1.5, n.position.y, n.position.z)
		n.position = from.lerp(to, 0.3 + k * 0.25)
		var t := p.create_tween().set_loops()
		var pace := 2.6 + k * 0.7
		t.tween_property(n, "position", to, pace * (1.0 - (0.3 + k * 0.25))).set_trans(Tween.TRANS_SINE)
		t.tween_property(n, "position", from, pace).set_trans(Tween.TRANS_SINE)
		t.tween_property(n, "position", from.lerp(to, 0.3 + k * 0.25), pace * (0.3 + k * 0.25)).set_trans(Tween.TRANS_SINE)
		k += 1
	# The three on the walkway behind the rail, watching.
	_party(p.stage, [Vector3(-3.4, 0, 3.3), Vector3(-4.5, 0, 3.7), Vector3(-2.3, 0, 3.8)], 0.0)
	p.frame(Vector3(0.2, 3.7, 7.6), Vector3(-2.6, 0.0, -0.6), Vector3(-0.4, -0.15, -0.5))
	return p


static func _breach(parent: Node, width: float) -> MemoryPanel:
	var p := MemoryPanel.make(parent, ROOMS + "compound_assembly.tscn", width)
	var decor := p.room.get_node("Decor") as CompoundDecor
	var breach := decor._at("breach")
	if not FieldState.flag("compound_broke_in"):
		decor._breach_open()
	# Through the wall, an arm up.
	var machine := Actor.make(p.stage, CompoundDecor.HAYWIRE_SCENE, breach + Vector3(0, 0, 1.4), PI)
	machine.name = "Haywire"
	var arm := machine.find_child("ArmL", true, false) as Node3D
	if arm:
		arm.rotation.x = -1.9
	# The three, weapons out, backing off.
	var party := _party(p.stage, [Vector3(0.5, 0, -0.4), Vector3(-0.7, 0, 0.5), Vector3(-1.8, 0, 0.0)], 0.0)
	for c in party:
		_face(c, breach)
		Actor.draw_weapon(c, true, 0.0)
	# Grit still coming down from the hole's edge.
	_dust(p, breach + Vector3(0, 4.6, 0.6), 4.0)
	p.frame(Vector3(3.6, 1.1, 5.4), breach + Vector3(-0.6, 2.0, 1.0), Vector3(-0.5, 0.15, -0.8))
	return p


static func _fall(parent: Node, width: float) -> MemoryPanel:
	var p := MemoryPanel.make(parent, ROOMS + "compound_corridor.tscn", width)
	var decor := p.room.get_node("Decor") as CompoundDecor
	var weak := p.room.get_node_or_null("Geometry/WeakFloor") as CSGBox3D
	if weak:
		weak.visible = false
		weak.use_collision = false
	var dead := decor._at("dead_end")
	# Both going down, slowly (a moment held): Wyr tumbling back, the
	# machine after.
	var wyr := Actor.make(p.stage, KNIGHT, dead + Vector3(1.8, -1.0, 0.3), deg_to_rad(-60))
	wyr.name = "Wyr"
	wyr.rotation.z = deg_to_rad(-28)
	Actor.draw_weapon(wyr, true, 0.0)
	var machine := Actor.make(p.stage, CompoundDecor.HAYWIRE_SCENE, dead + Vector3(4.6, -4.4, -0.4), deg_to_rad(90))
	machine.name = "Haywire"
	machine.rotation.z = deg_to_rad(14)
	var t := p.create_tween().set_parallel()
	t.tween_property(wyr, "position:y", wyr.position.y - 1.4, 9.0)
	t.tween_property(wyr, "rotation:z", deg_to_rad(-48), 9.0)
	t.tween_property(machine, "position:y", machine.position.y - 1.2, 9.0)
	# Bits of floor falling with them.
	for k in 7:
		var bit := Props.box(p.stage, Vector3(randf_range(0.3, 0.8), 0.25, randf_range(0.3, 0.7)),
				dead + Vector3(randf_range(1.0, 6.5), randf_range(-1.6, -0.3), randf_range(-1.2, 1.2)),
				CompoundDecor.C_CONCRETE.darkened(randf_range(0.0, 0.3)), Vector3(randf_range(0, 60), randf_range(0, 90), randf_range(0, 60)))
		t.tween_property(bit, "position:y", bit.position.y - randf_range(1.2, 2.2), 9.0)
		t.tween_property(bit, "rotation:x", bit.rotation.x + randf_range(-1.0, 1.0), 9.0)
	# From the side, level with the floor: Wyr nearest the edge, the machine
	# (it's big) further down, below them.
	p.camera.fov = 50.0
	p.frame(dead + Vector3(2.8, 1.5, 8.8), dead + Vector3(2.8, -1.7, 0), Vector3(0.2, -0.3, -0.6))
	return p


static func _light(parent: Node, width: float) -> MemoryPanel:
	var p := MemoryPanel.make(parent, "", width)
	# The space Aurora reached Wyr in (AuroraVision): dark, a faint grid of
	# light far below, Wyr flat on their back, her light coming.
	p.env.background_color = Color(0.01, 0.012, 0.02)
	p.env.ambient_light_color = Color(0.4, 0.5, 0.65)
	p.env.ambient_light_energy = 0.6
	p.sun.light_energy = 0.0
	for k in 13:
		var a := Props.box(p.stage, Vector3(40, 0.02, 0.03), Vector3(0, -6.0, -24 + k * 4.0), Color(0.2, 0.45, 0.65))
		a.material_override = _glow_mat(Color(0.2, 0.45, 0.65, 0.5))
		var b := Props.box(p.stage, Vector3(0.03, 0.02, 40), Vector3(-24 + k * 4.0, -6.0, 0), Color(0.2, 0.45, 0.65))
		b.material_override = _glow_mat(Color(0.2, 0.45, 0.65, 0.5))
	var wyr := Actor.make(p.stage, KNIGHT, Vector3(0, AuroraVision.LIE_LIFT, 1.2), 0.0)
	wyr.name = "Wyr"
	WyrGear.break_gear(wyr)
	WyrGear.remove_helmet(wyr)
	Actor.sheathe(wyr)
	wyr.rotation.x = PI / 2.0
	Actor.lie(wyr)
	var aurora := Node3D.new()
	aurora.name = "Aurora"
	aurora.position = Vector3(0, 1.7, -1.4)
	p.stage.add_child(aurora)
	for k in 3:
		var shell := MeshInstance3D.new()
		var m := SphereMesh.new()
		m.radius = 0.28 + k * 0.18
		m.height = m.radius * 2.6
		m.radial_segments = 10
		m.rings = 6
		shell.mesh = m
		shell.material_override = _glow_mat(Color(AuroraVision.LIGHT, 0.55 - k * 0.15))
		aurora.add_child(shell)
	var glow := OmniLight3D.new()
	glow.light_color = AuroraVision.LIGHT
	glow.light_energy = 1.4
	glow.omni_range = 5.0
	glow.position = Vector3(0.3, 1.4, -0.8)
	p.stage.add_child(glow)
	# She opens out, slowly, breathing.
	aurora.scale = Vector3.ONE * 0.5
	var t := p.create_tween()
	t.tween_property(aurora, "scale", Vector3.ONE, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(aurora, "scale", Vector3.ONE * 1.06, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(aurora, "scale", Vector3.ONE, 1.6).set_trans(Tween.TRANS_SINE)
	p.frame(Vector3(3.6, 1.9, 3.4), Vector3(0, 0.7, 0.2), Vector3(-0.5, 0.2, 0.1))
	return p


static func _down(parent: Node, width: float) -> MemoryPanel:
	# The chamber after the fight: the machine slumped, its lens dark; the
	# cracked helmet on the floor (the room builds them from the flags).
	var on := ["won_haywire", "helmet_off"]
	var saved := FieldState.flags.duplicate()
	for f in on:
		FieldState.flags[f] = true
	var p := MemoryPanel.make(parent, ROOMS + "compound_lower.tscn", width)
	FieldState.flags = saved
	var decor := p.room.get_node("Decor") as CompoundDecor
	var machine := decor.machine
	var at := machine.position if machine else CompoundDecor.MACHINE_AT
	# Wyr over it, helmet off, Aurora on their arm, the sword away.
	var stand := at + Vector3(1.4, 0, 3.0)
	stand.y = 0.0
	var wyr := Actor.make(p.stage, KNIGHT, stand, 0.0)
	wyr.name = "Wyr"
	WyrGear.break_gear(wyr)
	WyrGear.remove_helmet(wyr)
	WyrGear.aurora_arm(wyr)
	Actor.sheathe(wyr)
	_face(wyr, at)
	p.frame(stand + Vector3(2.8, 1.4, 2.6), (stand + Vector3(at.x, 0.6, at.z)) / 2.0 + Vector3(0, 0.4, 0), Vector3(-0.5, 0.1, -0.5))
	return p


# --- Small things -------------------------------------------------------------

## Turns `c` (on the ground) to face `point` (figures face -z at yaw 0).
static func _face(c: Node3D, point: Vector3) -> void:
	var d := point - c.position
	c.rotation.y = atan2(-d.x, -d.z)


static func _glow_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	return m


## A light that stutters now and then (an old lamp, still going).
static func _flicker(p: MemoryPanel, light: OmniLight3D, energy: float) -> void:
	var t := p.create_tween().set_loops()
	t.tween_interval(2.4)
	t.tween_property(light, "light_energy", energy * 0.3, 0.05)
	t.tween_property(light, "light_energy", energy, 0.07)
	t.tween_interval(0.12)
	t.tween_property(light, "light_energy", energy * 0.5, 0.04)
	t.tween_property(light, "light_energy", energy, 0.06)
	t.tween_interval(3.1)


## Grit sifting down from `at`, on and off.
static func _dust(p: MemoryPanel, at: Vector3, seconds_apart: float) -> void:
	var t := p.create_tween().set_loops()
	t.tween_callback(func() -> void:
		for k in 5:
			var bit := Props.box(p.stage, Vector3.ONE * 0.06, at + Vector3(randf_range(-1.8, 1.8), 0, randf_range(-0.2, 0.4)), CompoundDecor.C_CONCRETE)
			var fall := bit.create_tween()
			fall.tween_property(bit, "position:y", at.y - 4.6, randf_range(1.2, 1.8)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			fall.tween_callback(bit.queue_free))
	t.tween_interval(seconds_apart)
