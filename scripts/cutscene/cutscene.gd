class_name Cutscene
extends Node3D
## Plays a cutscene: in-engine sets ("shots") with the 3D figures, a camera
## that moves between set points, narration and dialogue in subtitles
## (CutsceneUI), black fades between shots. A cutscene is a script that
## extends this and writes its story in run() with the helpers below; when
## run() returns (or the player holds Esc to skip), next_scene opens.
##
## Helpers (await the ones that take time):
## - show_set(node): swaps in a shot's set (the old one is freed).
## - camera_to(pos, look) / move_camera(from, look_from, to, look_to,
##   seconds): put the camera somewhere / glide it (doesn't wait).
## - narrate(text, voice) / say(text, speaker, voice): a line, waits for
##   Confirm.
## - wait(seconds), fade_out(seconds), fade_in(seconds).
## - set_light(...): the shot's sky, light and fog.

signal finished

## What opens afterwards (a scene path), or "" to stay.
var next_scene := ""
var camera: Camera3D
var ui: CutsceneUI
var skipped := false
var env: Environment
var sun: DirectionalLight3D
var current_set: Node3D = null
var _move: Tween = null
var _look := Vector3.ZERO
var _screen: ColorRect
var _done := false


func _ready() -> void:
	Keybinds.apply_saved()
	Pad.ensure()
	Sfx.stop_music()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	add_child(sun)
	camera = Camera3D.new()
	camera.fov = 50.0
	camera.far = 600.0
	add_child(camera)
	camera.make_current()
	var filter_layer := CanvasLayer.new()
	filter_layer.layer = 0
	add_child(filter_layer)
	_screen = ColorRect.new()
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/ps1_screen.gdshader")
	_screen.material = mat
	filter_layer.add_child(_screen)
	_apply_screen_filter()
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)
	ui = CutsceneUI.new()
	ui_layer.add_child(ui)
	ui.skip_requested.connect(_skip)
	_start.call_deferred()


func _start() -> void:
	var tween := create_tween()
	tween.tween_property(ui, "bars", 1.0, 0.6)
	await run()
	_finish()


## The story (overridden).
func run() -> void:
	pass


func _skip() -> void:
	if _done:
		return
	skipped = true
	ui.clear()
	var tween := create_tween()
	tween.tween_property(ui, "fade", 1.0, 0.35)
	await tween.finished
	_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	if next_scene != "":
		get_tree().change_scene_to_file.call_deferred(next_scene)


func _apply_screen_filter() -> void:
	var look: Dictionary = Settings.SCREEN_FILTER_LOOKS[Settings.screen_filter()]
	Figure.set_snap_lines(float(look["snap"]))
	_screen.visible = Settings.screen_filter() != "off"
	var mat := _screen.material as ShaderMaterial
	mat.set_shader_parameter("lines", float(look["lines"]))
	mat.set_shader_parameter("levels", float(look["levels"]))
	mat.set_shader_parameter("dither_strength", float(look["dither"]))
	mat.set_shader_parameter("smooth_pixels", bool(look["smooth"]))


# --- Helpers for run() -----------------------------------------------------

func show_set(node: Node3D) -> void:
	if current_set:
		current_set.queue_free()
	current_set = node
	add_child(node)


func set_light(sky: Color, ambient: Color, ambient_energy: float, sun_color: Color, sun_energy: float,
		sun_angle := Vector3(-45, 30, 0), fog_color := Color.BLACK, fog_density := 0.0) -> void:
	env.background_color = sky
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_energy
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	sun.rotation_degrees = sun_angle
	env.fog_enabled = fog_density > 0.0
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	env.fog_sky_affect = 1.0


func camera_to(pos: Vector3, look: Vector3) -> void:
	if _move:
		_move.kill()
	_look = look
	camera.global_position = pos
	camera.look_at(look, Vector3.UP)


## Glides the camera (and what it looks at) over `seconds`; doesn't wait.
func move_camera(from: Vector3, look_from: Vector3, to: Vector3, look_to: Vector3, seconds: float,
		ease_type := Tween.EASE_IN_OUT) -> Tween:
	camera_to(from, look_from)
	_move = create_tween()
	_move.set_trans(Tween.TRANS_SINE).set_ease(ease_type)
	_move.tween_method(func(k: float):
		camera.global_position = from.lerp(to, k)
		_look = look_from.lerp(look_to, k)
		camera.look_at(_look, Vector3.UP), 0.0, 1.0, seconds)
	return _move


func narrate(line: String, voice := "older_wyr") -> void:
	if skipped:
		return
	await ui.say(line, voice)
	ui.clear()


func say(line: String, speaker: String, voice := "default") -> void:
	if skipped:
		return
	await ui.say(line, voice, speaker)
	ui.clear()


## Wyr's answer: the options in a list; returns the index picked.
func ask(options: PackedStringArray) -> int:
	if skipped:
		return 0
	return await ui.choose(options)


func wait(seconds: float) -> void:
	if skipped:
		return
	await get_tree().create_timer(seconds).timeout


func fade_out(seconds := 0.6) -> void:
	if skipped:
		return
	var tween := create_tween()
	tween.tween_property(ui, "fade", 1.0, seconds)
	await tween.finished


func fade_in(seconds := 0.6) -> void:
	if skipped:
		return
	var tween := create_tween()
	tween.tween_property(ui, "fade", 0.0, seconds)
	await tween.finished
