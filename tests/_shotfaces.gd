extends SceneTree
# Screenshot: faces close up, each with an expression (neutral, happy,
# surprised, stern, sad, worried / stressed; Wyr surprised). SHOT_1.png.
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
	var cast := [[Cast.ALBERT, "neutral"], [Cast.MERLOWE, "happy"], [Cast.ALBERT, "surprised"], [Cast.CAPTAIN, "stern"],
			[{"species": "badger"}, "sad"], [Cast.MERLOWE, "worried"], [{"species": "owl"}, "stressed"]]
	for i in cast.size():
		var c := Npc.make(world, cast[i][0], Vector3(-3.3 + i * 1.1, 0, 0), PI)
		var f := Face.of(c)
		f.idle = false
		f._blink_in = 99.0
		f.show_expression(cast[i][1])
	var w := Actor.make(world, "res://scenes/characters/knight.tscn", Vector3(4.4, 0, 0), PI)
	Face.of(w).idle = false
	Face.of(w)._blink_in = 99.0
	Face.of(w).show_expression("surprised")
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 40
	cam.make_current()
	cam.look_at_from_position(Vector3(0.55, 1.75, 5.2), Vector3(0.55, 1.45, 0))
func _process(d):
	t += d
	if t > 1.5:
		root.get_texture().get_image().save_png("%s_1.png" % OS.get_environment("SHOT"))
		return true
	return false
