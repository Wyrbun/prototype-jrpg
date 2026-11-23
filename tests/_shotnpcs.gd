extends SceneTree
# Screenshot: the NPC generator's line-up, every species with a spread of
# outfits, hats, builds and heights, children in front. SHOT_1.png (and
# SHOT_2.png: the back row).
var t := 0.0
var n := 0
var cam: Camera3D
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
	Props.ground(world, Vector2(40, 20), Color(0.4, 0.38, 0.34))
	var outfits := Npc.OUTFITS
	var hats := Npc.HATS
	var tools := ["none", "shovel", "none", "crowbar", "lantern", "none", "pickaxe", "basket"]
	for i in Npc.SPECIES.size():
		var row := i / 11
		var x := -10.0 + (i % 11) * 2.0
		var look := {"species": Npc.SPECIES[i], "outfit": outfits[i % outfits.size()], "hat": hats[(i * 3) % hats.size()],
				"build": ["slim", "average", "stout"][i % 3], "height": 0.88 + 0.32 * ((i * 7) % 5) / 4.0,
				"cloth": Npc.CLOTHS[i % Npc.CLOTHS.size()], "cloth2": Npc.CLOTHS[(i + 4) % Npc.CLOTHS.size()],
				"tool": tools[i % tools.size()], "tool_belt": i % 4 == 1, "antlers": true}
		Npc.make(world, look, Vector3(x + row * 1.0, 0, -row * 3.0), PI)
	for i in 5:
		Npc.make(world, Npc.random_look(900 + i, {"child": true}), Vector3(-9.0 + i * 1.8, 0, 2.2), PI)
	cam = Camera3D.new()
	world.add_child(cam)
	cam.fov = 45
	cam.make_current()
	_aim(Vector3(-5, 1.9, 7.5), Vector3(-5, 0.9, 0))
func _aim(from: Vector3, at: Vector3):
	cam.look_at_from_position(from, at)
func _process(d):
	t += d
	if t > 1.0 and n == 0:
		root.get_texture().get_image().save_png("%s_1.png" % OS.get_environment("SHOT"))
		n = 1
		_aim(Vector3(5.5, 1.9, 4.5), Vector3(5.5, 0.9, -3))
	elif t > 1.5 and n == 1:
		root.get_texture().get_image().save_png("%s_2.png" % OS.get_environment("SHOT"))
		return true
	return false
