class_name AuroraVision
extends Node3D
## Aurora reaches Wyr, mid-fight (the Prologue's last fight; Thiago, 23 Nov):
## another space in Wyr's mind. A dark void, a faint grid of light far
## below, Wyr kneeling, and Aurora as a calm shape of pale blue light (no
## clear face) hovering in front. She asks if Wyr can still fight; Wyr takes
## her for a Goddess; she goes along with it, heals Wyr's arm and restores
## everything. Lines by Claude (Thiago to review).
##
## Built far from everything (its own camera and darkness); the battle is
## paused meanwhile. `finished` when it's over.

signal finished

const FAR := Vector3(0, -600, 0)
const LIGHT := Color(0.62, 0.86, 1.0)

var ui: CutsceneUI
var camera: Camera3D
var wyr: Combatant
var aurora: Node3D
var _t := 0.0
## (Tests) The lines said.
var lines: Array = []


func _ready() -> void:
	position = FAR
	camera = Camera3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.012, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.5, 0.65)
	env.ambient_light_energy = 0.6
	camera.environment = env
	add_child(camera)
	camera.position = Vector3(3.4, 1.5, 0.6)
	# The grid far below.
	for k in 13:
		var a := Props.box(self, Vector3(40, 0.02, 0.03), Vector3(0, -6.0, -24 + k * 4.0), Color(0.18, 0.32, 0.45))
		a.material_override = _glow_mat(Color(0.2, 0.45, 0.65, 0.5))
		var b := Props.box(self, Vector3(0.03, 0.02, 40), Vector3(-24 + k * 4.0, -6.0, 0), Color(0.18, 0.32, 0.45))
		b.material_override = _glow_mat(Color(0.2, 0.45, 0.65, 0.5))
	# Wyr, standing, bare-headed, holding the broken arm.
	wyr = Actor.make(self, "res://scenes/characters/knight.tscn", Vector3(0, 0, 1.2), 0.0)
	FieldScene.wyr_gear(wyr)  # (the shield gone, the helmet off)
	Actor.sheathe(wyr)
	get_tree().process_frame.connect(func(): Actor.hold_arm(wyr), CONNECT_ONE_SHOT)
	var spot := OmniLight3D.new()
	spot.light_color = LIGHT
	spot.light_energy = 2.2
	spot.omni_range = 5.0
	spot.position = Vector3(0.6, 1.5, -0.5)
	add_child(spot)
	# Aurora: soft layered light, slowly breathing.
	aurora = Node3D.new()
	aurora.position = Vector3(0, 1.7, -1.4)
	add_child(aurora)
	for k in 3:
		var shell := MeshInstance3D.new()
		var m := SphereMesh.new()
		m.radius = 0.28 + k * 0.18
		m.height = m.radius * 2.6
		m.radial_segments = 10
		m.rings = 6
		shell.mesh = m
		shell.material_override = _glow_mat(Color(LIGHT, 0.55 - k * 0.15))
		aurora.add_child(shell)
	ui = CutsceneUI.new()
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)
	ui.bars = 1.0
	ui.fade = 0.0


func _glow_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	return m


func _process(delta: float) -> void:
	_t += delta
	if aurora:
		aurora.position.y = 1.7 + sin(_t * 1.3) * 0.06
		aurora.scale = Vector3.ONE * (1.0 + sin(_t * 2.1) * 0.03)
	if camera:
		camera.look_at(global_position + Vector3(-0.3, 1.0, -0.1))


func say(who: String, line: String, voice: String) -> void:
	lines.append([who, line])
	await ui.say(line, voice, who)


func play() -> void:
	camera.make_current()
	await get_tree().create_timer(0.8).timeout
	await say("???", "...Can you hear me?", "aurora")
	await say("Wyr", "Who's there? Where... is this?", "wyr")
	await say("???", "Somewhere quiet. Only for a moment. You are badly hurt... your arm is broken.", "aurora")
	await say("???", "Tell me. Can you still fight?", "aurora")
	var pick: int = await ui.choose(PackedStringArray(["I can.", "I have to."]))
	lines.append(["Wyr (choice)", pick])
	if pick == 0:
		await say("Wyr", "I can.", "wyr")
	else:
		await say("Wyr", "I have to. They're counting on me.", "wyr")
	await say("Wyr", "Are you... a goddess?", "wyr")
	await say("???", "...If that is what you need me to be.", "aurora")
	await say("???", "Then lean on me. Take my light.", "aurora")
	# The light flares; it's done.
	Sfx.play("heal_spell")
	var flare := create_tween()
	flare.tween_property(aurora, "scale", Vector3.ONE * 3.0, 0.6)
	await flare.finished
	await say("Aurora", "My name is Aurora. Now, stand up.", "aurora")
	ui.clear()
	finished.emit()
