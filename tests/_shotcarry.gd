extends SceneTree
# Screenshot: Wyr turned round (front, three-quarter, side, back), close up,
# to check against Thiago's reference sheet. SHOT_1.png.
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
	sun.light_energy = 0.55
	world.add_child(sun)
	Props.ground(world, Vector2(30, 20), Color(0.4, 0.38, 0.34))
	for row in 2:
		var z := -2.8 * row
		var yaw := PI if row == 0 else deg_to_rad(-20)
		var w := Actor.make(world, "res://scenes/characters/knight.tscn", Vector3(-4.2, 0, z), yaw)
		Actor.sheathe(w)
		var looks := [Cast.ALBERT, Cast.MERLOWE, Cast.CAPTAIN, Npc.soldier_look(70), Npc.soldier_look(71, {"tool": "spear", "hat": "helmet"})]
		for i in looks.size():
			var c := Npc.make(world, looks[i], Vector3(-2.6 + i * 1.6, 0, z), yaw)
			Face.of(c).idle = false
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 40
	cam.make_current()
	cam.look_at_from_position(Vector3(0, 3.0, 7.6), Vector3(0, 0.9, -1.4))
func _process(d):
	t += d
	if t > 1.0:
		root.get_texture().get_image().save_png("%s_1.png" % OS.get_environment("SHOT"))
		return true
	return false
