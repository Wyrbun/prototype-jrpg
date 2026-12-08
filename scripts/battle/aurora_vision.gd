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
##
## (Thiago, 5 Dec) Wyr arrives as they were in the fight, knocked down,
## lying in the dark; the camera circles them; a light rises (Aurora) and
## flares, bright in the space (never a flash over the screen): Wyr throws
## an arm over their eyes, eyes shut, until it eases. They sit up to talk;
## at "take my light" they get up, walk to her and reach out; then the
## sound, the flare, and she's on their arm.

signal finished

const FAR := Vector3(0, -600, 0)
const LIGHT := Color(0.62, 0.86, 1.0)

var ui: CutsceneUI
var camera: Camera3D
var wyr: Combatant
var aurora: Node3D
var _t := 0.0
var spot: OmniLight3D
## The camera's place round Wyr: angle (radians, about their middle),
## distance, height; and what it looks at. Tweened.
var cam_angle := 2.2
var cam_dist := 3.6
var cam_height := 1.0
var cam_look := Vector3(0, 0.3, 1.2)
## Her breathing, on top of her size (she grows in, flares, shrinks away).
var aurora_size := 0.0
const LIE_LIFT := 0.14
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
	# Wyr, knocked down as in the fight: flat on their back (head away
	# from where Aurora will be), helmet off, the shield gone.
	wyr = Actor.make(self, "res://scenes/characters/knight.tscn", Vector3(0, LIE_LIFT, 1.2), 0.0)
	FieldScene.wyr_gear(wyr)  # (the shield gone, the helmet off)
	Actor.sheathe(wyr)
	wyr.rotation.x = PI / 2.0
	Actor.lie(wyr)
	# Her light: dim until she comes.
	spot = OmniLight3D.new()
	spot.light_color = LIGHT
	spot.light_energy = 0.0
	spot.omni_range = 5.0
	spot.position = Vector3(0.6, 1.5, -0.5)
	add_child(spot)
	# Aurora: soft layered light, slowly breathing.
	aurora = Node3D.new()
	aurora.position = Vector3(0, 1.7, -1.4)
	aurora.scale = Vector3.ONE * 0.01
	aurora.visible = false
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
	if aurora and aurora_size > 0.0:
		aurora.position.y = 1.7 + sin(_t * 1.3) * 0.06
		aurora.scale = Vector3.ONE * maxf(aurora_size * (1.0 + sin(_t * 2.1) * 0.03), 0.01)
	# Wyr's eyes on her the whole time she's there (Thiago, 6 Dec: they
	# looked off to the right): no glancing about.
	if aurora and aurora.visible and is_instance_valid(wyr) and Face.of(wyr):
		Face.of(wyr).look_at_point(aurora.global_position)
	if camera:
		camera.position = cam_look + Vector3(sin(cam_angle) * cam_dist, cam_height, cos(cam_angle) * cam_dist)
		camera.look_at(global_position + cam_look)


func say(who: String, line: String, voice: String) -> void:
	lines.append([who, line])
	await ui.say(line, voice, who)


func play() -> void:
	camera.make_current()
	_process(0.0)
	var face := Face.of(wyr)
	# Round Wyr in the dark, slowly.
	var orbit := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	orbit.tween_property(self, "cam_angle", 2.2 - 2.3, 5.0)
	orbit.tween_property(self, "cam_height", 1.6, 5.0)
	orbit.tween_property(self, "cam_dist", 3.0, 5.0)
	await orbit.finished
	# A light comes up beyond their feet: Aurora.
	aurora.visible = true
	var rise := create_tween().set_parallel()
	rise.tween_property(self, "aurora_size", 1.0, 1.6).set_trans(Tween.TRANS_SINE)
	rise.tween_property(spot, "light_energy", 2.2, 1.6)
	# (From the side, low: Wyr on the floor and the light beyond their feet.)
	rise.tween_property(self, "cam_look", Vector3(0, 0.7, 0.1), 1.6)
	rise.tween_property(self, "cam_angle", 1.25, 1.6)
	rise.tween_property(self, "cam_dist", 4.4, 1.6)
	rise.tween_property(self, "cam_height", 0.9, 1.6)
	await rise.finished
	# It flares, bright in the dark (not over the screen): an arm over the
	# eyes, eyes shut, till it eases.
	var flare := create_tween().set_parallel()
	flare.tween_property(self, "aurora_size", 1.9, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	flare.tween_property(spot, "light_energy", 6.0, 0.5)
	_shield_eyes(true)
	if face:
		face.eyes_closed = true
	await flare.finished
	await get_tree().create_timer(0.6).timeout
	var ease_off := create_tween().set_parallel()
	ease_off.tween_property(self, "aurora_size", 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	ease_off.tween_property(spot, "light_energy", 2.2, 1.0)
	await ease_off.finished
	if face:
		face.eyes_closed = false
	_shield_eyes(false)
	await get_tree().create_timer(0.4).timeout
	await say("???", "...Can you hear me?", "aurora")
	# Up onto an elbow, then sitting, holding the arm.
	await _sit_up()
	var two := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	two.tween_property(self, "cam_angle", 0.9, 1.2)
	two.tween_property(self, "cam_height", 1.2, 1.2)
	two.tween_property(self, "cam_dist", 3.4, 1.2)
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
	# Up, over to her, and the good hand reaches out (Thiago, 5 Dec).
	ui.clear()
	await _go_to_her()
	Sfx.play("heal_spell")
	var into := create_tween().set_parallel()
	into.tween_property(self, "aurora_size", 2.4, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	into.tween_property(spot, "light_energy", 5.0, 0.4)
	await into.finished
	# She gathers into the arm: the bracer.
	var to_arm := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	to_arm.tween_property(self, "aurora_size", 0.05, 0.6)
	to_arm.tween_property(aurora, "position", to_local(wyr.anim.hand_point("L") if wyr.anim else wyr.global_position + Vector3(0, 1, 0)), 0.6)
	to_arm.tween_property(spot, "light_energy", 1.4, 0.6)
	await to_arm.finished
	aurora.visible = false
	WyrGear.aurora_arm(wyr)
	Actor.hold_arm(wyr, false)  # (the arm's whole again)
	await get_tree().create_timer(0.4).timeout
	await say("Aurora", "My name is Aurora. Now, stand up.", "aurora")
	ui.clear()
	finished.emit()


## An arm thrown over the eyes (the good right one), lying there; or down.
func _shield_eyes(on: bool) -> void:
	if not wyr.anim:
		return
	if on:
		wyr.anim.extra["ArmR"] = Vector3(-150, 0, 40)
		wyr.anim.extra["ForearmR"] = Vector3(-115, 0, 0)
		wyr.anim.extra["Head"] = Vector3(8, -15, 0)
	else:
		for key in ["ArmR", "ForearmR", "Head"]:
			wyr.anim.extra.erase(key)
		Actor.lie(wyr)


## From lying to sitting (the hips stay put; up round them), holding the arm.
func _sit_up() -> void:
	if not wyr.anim:
		return
	var chest := wyr.anim.joints.get("Chest") as Node3D
	var hips_before: Vector3 = chest.global_position if chest else wyr.global_position
	Actor.lie(wyr, false)
	Actor.sit(wyr, true, 0.12)
	wyr.anim._seq = {}
	wyr.anim.snap_extra()
	wyr.anim._process(0.0)
	if chest:
		wyr.global_position += hips_before - chest.global_position
	await get_tree().create_timer(0.3).timeout
	var up := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	up.tween_property(wyr, "rotation:x", 0.0, 1.2)
	up.tween_property(wyr, "position:y", 0.0, 1.2)
	await up.finished
	Actor.hold_arm(wyr)


## Up off the floor, a few steps to her, the right hand reaching out.
func _go_to_her() -> void:
	Actor.hold_arm(wyr, false)
	Actor.sit(wyr, false)
	await get_tree().create_timer(0.8).timeout
	Actor.hold_arm(wyr)
	var to := Vector3(0, 0, -0.35)
	var walk := create_tween()
	if wyr.anim:
		wyr.anim.speed_override = 1.1
	walk.tween_property(wyr, "position", Vector3(to.x, 0, to.z), wyr.position.distance_to(to) / 1.1)
	var near := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	near.tween_property(self, "cam_angle", 1.35, 1.4)
	near.tween_property(self, "cam_look", Vector3(0, 1.2, -0.8), 1.4)
	near.tween_property(self, "cam_dist", 2.6, 1.4)
	await walk.finished
	if wyr.anim:
		wyr.anim.speed_override = -1.0
		wyr.anim.extra["ArmR"] = Vector3(-78, 0, -12)
		wyr.anim.extra["ForearmR"] = Vector3(-12, 0, 0)
	await get_tree().create_timer(0.9).timeout
