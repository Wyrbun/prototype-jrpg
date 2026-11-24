extends SceneTree
# Screenshots: inside the bus (seated and standing soldiers, the trio, the
# Captain where he stops), from the scene's camera spots. SHOT_<n>.png.
var t := 0.0
func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.32, 0.34, 0.36)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.62)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 25, 0)
	sun.shadow_enabled = false
	sun.light_energy = 0.3
	world.add_child(sun)
	inside = IntroSets.bus_inside()
	world.add_child(inside)
	var cap: Combatant = inside.get_node("Captain")
	cap.visible = true
	cap.position = Vector3(-0.08, 0, 2.5)
	cap.rotation.y = PI
	cam = Camera3D.new()
	world.add_child(cam)
	cam.fov = 70
	cam.make_current()
var inside: Node3D
var cam: Camera3D
var shots := [
	[Vector3(-0.3, 1.9, -5.0), Vector3(0, 1.3, 0)],
	[Vector3(0.05, 1.7, 1.5), Vector3(0, 1.2, 4.0)],
	[Vector3(0.3, 2.05, 5.25), Vector3(-0.08, 1.6, 2.4)],
	[Vector3(0.45, 2.3, 1.6), Vector3(-0.2, 1.3, 4.1)],
	[Vector3(1.15, 1.7, 5.2), Vector3(-0.05, 1.45, 2.9)],
	[Vector3(0.0, 2.2, 5.3), Vector3(0, 0.8, -3.0)],
	[Vector3(0.35, 1.1, -1.6), Vector3(-1.1, 0.7, -2.3)],
	[Vector3(-0.3, 1.1, -0.6), Vector3(1.1, 0.7, -1.8)],
	[Vector3(-0.4, 1.8, -1.6), Vector3(0.6, 1.8, -3.1)],
	[Vector3(-0.4, 1.9, 0.6), Vector3(0.6, 1.8, 1.1)],
]
var n := 0
func _process(d):
	t += d
	if t < 0.8: return false
	if n < shots.size():
		cam.look_at_from_position(shots[n][0], shots[n][1])
		if t > 0.9 + n * 0.3:
			root.get_texture().get_image().save_png("%s_%d.png" % [OS.get_environment("SHOT"), n + 1])
			n += 1
		return false
	return true
