extends SceneTree
# Screenshot: where Albert's book is put away. Top: the cutscene Albert
# (front, three-quarter, side, back); bottom: the field / fight Albert
# (the Mage restyled) with it stowed. SHOT_1.png.
var t := 0.0
var mages := []
func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.32, 0.34, 0.36)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.62)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 25, 0)
	sun.light_energy = 0.55
	world.add_child(sun)
	Props.ground(world, Vector2(30, 20), Color(0.4, 0.38, 0.34))
	var yaws := [0.0, 40.0, 90.0, 180.0]
	for i in yaws.size():
		var yaw := deg_to_rad(yaws[i] + 180.0)
		var c := Npc.make(world, Cast.ALBERT, Vector3(-2.4 + i * 1.6, 0, -1.6), yaw)
		Face.of(c).idle = false
		var m := Actor.make(world, "res://scenes/characters/mage.tscn", Vector3(-2.4 + i * 1.6, 0, 0.6), yaw)
		mages.append(m)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 40
	cam.make_current()
	cam.look_at_from_position(Vector3(0, 2.2, 7.0), Vector3(0, 0.8, -0.5))
func _process(d):
	t += d
	if t > 0.3 and not mages.is_empty():
		for m in mages:
			Npc.restyle(m, Cast.ALBERT)
			Actor.sheathe(m)
		mages.clear()
	if t > 1.5:
		root.get_texture().get_image().save_png("%s_1.png" % OS.get_environment("SHOT"))
		return true
	return false
