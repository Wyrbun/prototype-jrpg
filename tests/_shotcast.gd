extends SceneTree
# Screenshot: the Prologue's cast (Albert, Merlowe, the Captain) beside
# Wyr and a few of the Kingdom's soldiers. SHOT_1.png.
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
	sun.shadow_enabled = true
	world.add_child(sun)
	Props.ground(world, Vector2(30, 20), Color(0.4, 0.38, 0.34))
	Actor.make(world, "res://scenes/characters/knight.tscn", Vector3(-0.9, 0, 0), PI)
	Npc.make(world, Cast.ALBERT, Vector3(0.3, 0, 0), PI)
	Npc.make(world, Cast.MERLOWE, Vector3(1.5, 0, 0), PI)
	Npc.make(world, Cast.CAPTAIN, Vector3(-2.3, 0, 0), PI)
	for i in 4:
		Npc.make(world, Npc.soldier_look(40 + i), Vector3(-3.5 + i * 2.2, 0, -2.4), PI)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 40
	cam.make_current()
	cam.look_at_from_position(Vector3(-0.4, 1.8, 6.2), Vector3(-0.4, 0.9, -0.6))
func _process(d):
	t += d
	if t > 1.0:
		root.get_texture().get_image().save_png("%s_1.png" % OS.get_environment("SHOT"))
		return true
	return false
