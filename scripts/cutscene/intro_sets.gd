class_name IntroSets
extends RefCounted
## The opening cutscene's sets, one per shot, built in code from Props and
## Actor figures (low-poly, PS1 material, muted colours). Each builder
## returns the set's root; things the cutscene moves are named children
## (or kept in the set's metadata).

const SEED := 2026


static func _rng(n: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED + n
	return rng


# 1. Haidran from high above at night, the Architects' cities lit up.
static func city_lights() -> Node3D:
	var root := Node3D.new()
	root.name = "CityLights"
	var rng := _rng(1)
	Props.box(root, Vector3(900, 1, 900), Vector3(0, -0.5, 0), Color(0.035, 0.045, 0.06))
	# Lights as one MultiMesh: city clusters, and roads of lights between them.
	var points: Array[Vector3] = []
	var colors: Array[Color] = []
	var cities: Array[Vector3] = []
	for i in 34:
		cities.append(Vector3(rng.randf_range(-320, 320), 0, rng.randf_range(-380, 160)))
	for c in cities:
		var size := rng.randf_range(6.0, 26.0)
		for k in int(size * size * 0.9):
			var a := rng.randf() * TAU
			var r := absf(rng.randfn(0.0, size * 0.45))
			points.append(c + Vector3(cos(a) * r, 0.3, sin(a) * r))
			colors.append(Props.LAMP.lerp(Color(0.95, 0.92, 0.85), rng.randf() * 0.6).darkened(rng.randf() * 0.35))
	for i in cities.size():
		var a := cities[i]
		var b := cities[(i + 1 + rng.randi() % 3) % cities.size()]
		var n := int(a.distance_to(b) / 2.2)
		for k in n:
			points.append(a.lerp(b, float(k) / n) + Vector3(rng.randf_range(-0.6, 0.6), 0.3, rng.randf_range(-0.6, 0.6)))
			colors.append(Color(0.8, 0.62, 0.38).darkened(0.25))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var dot := BoxMesh.new()
	dot.size = Vector3(0.9, 0.3, 0.9)
	mm.mesh = dot
	mm.instance_count = points.size()
	for i in points.size():
		mm.set_instance_transform(i, Transform3D(Basis(), points[i]))
		mm.set_instance_color(i, colors[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi)
	root.set_meta("lights", points.size())
	return root


# 2. A green field over the old world: wrecked cars, a machine, rubble, a road.
static func wreck_field() -> Node3D:
	var root := Node3D.new()
	root.name = "WreckField"
	var rng := _rng(2)
	Props.ground(root, Vector2(160, 120), Props.GRASS)
	Props.road(root, Vector3(-2, 0.05, 50), 110, 7.0, rng, 0.35)
	Props.grass(root, Vector3(0, 0, 0), Vector2(70, 50), 420, rng)
	for i in 14:
		var on_road := rng.randf() < 0.5
		var pos := Vector3(rng.randf_range(-4, 1) if on_road else rng.randf_range(-35, 35), 0, rng.randf_range(-30, 25))
		var tint := Props.RUST.lerp(Color(0.4, 0.42, 0.38), rng.randf() * 0.5)
		Props.car(root, pos, rng.randf() * 360.0, tint, rng)
	# A rusted digger, long dead: tracks, cab, a bent arm resting on the ground.
	var dig := Props.node(root, Vector3(14, 0, -6), -30)
	Props.box(dig, Vector3(3.6, 0.9, 1.0), Vector3(0, 0.45, -1.3), Props.RUST_DARK)
	Props.box(dig, Vector3(3.6, 0.9, 1.0), Vector3(0, 0.45, 1.3), Props.RUST_DARK)
	Props.box(dig, Vector3(3.2, 1.2, 2.8), Vector3(0, 1.5, 0), Props.RUST)
	Props.box(dig, Vector3(1.4, 1.3, 1.6), Vector3(-0.6, 2.7, 0.4), Props.RUST.darkened(0.15))
	Props.box(dig, Vector3(1.3, 0.9, 1.4), Vector3(-0.6, 2.8, 0.4), Props.WINDOW)
	Props.box(dig, Vector3(4.2, 0.45, 0.5), Vector3(2.6, 2.8, -0.3), Props.RUST, Vector3(0, 0, 30))
	Props.box(dig, Vector3(3.6, 0.4, 0.45), Vector3(5.0, 1.4, -0.3), Props.RUST, Vector3(0, 0, -55))
	Props.box(dig, Vector3(1.0, 0.8, 1.1), Vector3(6.1, 0.4, -0.3), Props.RUST_DARK, Vector3(0, 0, -20))
	# Leaning poles that once carried wires.
	for i in 6:
		var p := Vector3(9.0 + rng.randf_range(-1, 1), 0, 40 - i * 15)
		Props.cyl(root, 0.12, 0.16, 7.0, p + Vector3(0, 3.4, 0), Color(0.32, 0.25, 0.18), Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-14, 14)), 6)
	for i in 8:
		Props.rubble(root, Vector3(rng.randf_range(-40, 40), 0, rng.randf_range(-35, 20)), rng.randf_range(1.5, 3.5), 14, rng)
	# Stumps of buildings far off.
	for i in 5:
		Props.ruined_wall(root, Vector3(rng.randf_range(-50, 50), 0, rng.randf_range(-55, -40)), rng.randf_range(6, 14),
				rng.randf_range(4, 9), rng.randf_range(-20, 20), Props.CONCRETE_DARK, rng)
	return root


# 3. Two folk digging through a fallen apartment block; a hole down to a
# steel door.
static func dig_site() -> Node3D:
	var root := Node3D.new()
	root.name = "DigSite"
	var rng := _rng(3)
	Props.ground(root, Vector2(80, 80), Props.DIRT)
	Props.grass(root, Vector3(0, 0, 10), Vector2(40, 20), 120, rng)
	# The block: three storeys of broken walls, floors fallen in places.
	for level in 3:
		var y := level * 3.2
		Props.ruined_wall(root, Vector3(-1, y, -8), 16, 3.2 if level < 2 else 2.0, 0, Props.CONCRETE, rng)
		Props.ruined_wall(root, Vector3(-9, y, -3), 10, 3.2 if level < 2 else 1.4, 90, Props.CONCRETE, rng)
		if level < 2:
			Props.box(root, Vector3(10.0 - level * 3.0, 0.3, 6.0), Vector3(-4 + level, y + 3.2, -5), Props.CONCRETE_DARK, Vector3(0, 0, rng.randf_range(-6, 6)))
	Props.box(root, Vector3(5, 0.3, 4), Vector3(4, 1.5, -5), Props.CONCRETE_DARK, Vector3(0, 0, -24))
	Props.rubble(root, Vector3(2, 0, -2), 4.5, 60, rng)
	Props.rubble(root, Vector3(-6, 0, 1), 3.0, 30, rng)
	# The hole: a dark pit with dirt banked round it, and the door at the bottom.
	# (Each layer clearly above the one under it: the pit's top and the
	# hatch's plate were level, and flickered against each other. Thiago,
	# 23 Nov.)
	Props.box(root, Vector3(3.4, 0.2, 3.0), Vector3(1.5, -0.04, 2.4), Color(0.05, 0.04, 0.04))
	for i in 10:
		var a := TAU * i / 10.0
		Props.box(root, Vector3(1.2, 0.5, 0.8), Vector3(1.5 + cos(a) * 2.1, 0.2, 2.4 + sin(a) * 1.9), Props.DIRT.darkened(0.15), Vector3(0, rad_to_deg(-a), 12))
	var door := Props.node(root, Vector3(1.5, -0.05, 2.4))
	Props.box(door, Vector3(2.2, 0.12, 1.8), Vector3(0, 0.08, 0), Props.STEEL_DARK)
	Props.box(door, Vector3(1.8, 0.14, 1.4), Vector3(0, 0.15, 0), Props.STEEL)
	Props.cyl(door, 0.32, 0.32, 0.08, Vector3(0, 0.26, 0), Props.STEEL_DARK, Vector3.ZERO, 8)
	Props.box(door, Vector3(0.7, 0.06, 0.08), Vector3(0, 0.32, 0), Props.STEEL_DARK)
	Props.box(door, Vector3(0.08, 0.05, 0.7), Vector3(0, 0.335, 0), Props.STEEL_DARK)
	# The diggers: a badger with a pickaxe breaking the rubble, a fox
	# shovelling it out of the hole and over her shoulder.
	var badger := Npc.make(root, {"species": "badger", "build": "stout", "height": 0.95, "outfit": "overalls",
			"cloth": Color(0.5, 0.42, 0.32), "cloth2": Color(0.55, 0.5, 0.42), "hat": "hard_hat", "tool": "pickaxe", "tool_belt": true},
			Vector3(3.7, 0, 2.6), deg_to_rad(90))
	var fox := Npc.make(root, {"species": "fox", "build": "slim", "height": 1.05, "outfit": "tunic",
			"cloth": Color(0.38, 0.42, 0.36), "cloth2": Color(0.5, 0.4, 0.3), "hat": "headscarf", "tool": "shovel"},
			Vector3(1.4, 0, 0.35), deg_to_rad(180))
	badger.name = "Badger"
	fox.name = "Fox"
	var dust := func():
		if is_instance_valid(root) and root.is_inside_tree():
			_puff(root, Vector3(2.7, 0.1, 2.6), Props.CONCRETE, 5)
	var toss := func():
		if is_instance_valid(root) and root.is_inside_tree():
			_toss(root, Vector3(0.9, 1.3, 0.6), Vector3(-0.8, 0.25, -0.3))
	Actor.loop_sequence(badger, Actor.DIG_PICK, 1.5, {0.62: dust})
	Actor.loop_sequence(fox, Actor.DIG_SHOVEL, 1.9, {1.0: toss}, 0.5)
	Props.box(root, Vector3(0.5, 0.3, 0.4), Vector3(-1.4, 0.15, 4.4), Props.CLOTH)
	Props.cyl(root, 0.2, 0.25, 0.5, Vector3(-1.9, 0.25, 4.0), Color(0.35, 0.25, 0.15))
	return root


# 4. A town built from the old world's wreckage: a plane for houses, cars for
# shops, a great crane lifting a platform up to a half-ruined building.
static func scrap_city() -> Node3D:
	var root := Node3D.new()
	root.name = "ScrapCity"
	var rng := _rng(4)
	Props.ground(root, Vector2(90, 90), Color(0.36, 0.32, 0.26))
	Props.road(root, Vector3(0, 0.05, 30), 60, 6.0, rng, 0.1)
	# The plane, broken in two, its halves made into houses.
	for half in 2:
		var p := Props.node(root, Vector3(-10 - half * 2.0, 0, -2 - half * 9.0), 15 + half * 10)
		Props.cyl(p, 1.8, 1.8, 8.0, Vector3(0, 1.9, 0), Color(0.62, 0.62, 0.6), Vector3(90, 0, 0), 10)
		for k in 5:
			Props.glow(p, Vector3(0.1, 0.4, 0.45), Vector3(1.78, 2.3, -3.0 + k * 1.4), Props.LAMP.darkened(0.2))
		Props.box(p, Vector3(0.12, 1.6, 0.9), Vector3(1.8, 1.4, 1.5 if half == 0 else -1.5), Color(0.3, 0.22, 0.14))
		if half == 0:
			Props.cyl(p, 0.2, 1.8, 2.6, Vector3(0, 1.9, -5.3), Color(0.62, 0.62, 0.6), Vector3(-90, 0, 0), 10)
			Props.box(p, Vector3(9.0, 0.25, 2.4), Vector3(-4.5, 1.2, 0.5), Color(0.55, 0.56, 0.55), Vector3(0, 12, -6))
		Props.box(p, Vector3(4.2, 0.12, 2.0), Vector3(2.6, 3.0, 0), Props.CLOTH, Vector3(0, 0, -18))
	# Cars as shop fronts along the road, awnings over them, goods out front.
	for i in 5:
		var z := 14.0 - i * 6.0
		var shop := Props.car(root, Vector3(5.5, 0, z), 90, Props.RUST.lerp(Props.OLIVE, rng.randf()), rng, false)
		Props.box(root, Vector3(2.4, 0.08, 4.4), Vector3(4.6, 2.3, z), [Props.CLOTH, Color(0.45, 0.32, 0.3), Color(0.35, 0.4, 0.35)][i % 3], Vector3(0, 0, 12))
		Props.box(root, Vector3(0.1, 2.3, 0.1), Vector3(3.5, 1.15, z - 2.1), Color(0.3, 0.22, 0.14))
		Props.box(root, Vector3(0.1, 2.3, 0.1), Vector3(3.5, 1.15, z + 2.1), Color(0.3, 0.22, 0.14))
		for k in 3:
			Props.box(root, Vector3(0.5, 0.5, 0.5), Vector3(3.3, 0.25, z - 1.2 + k * 1.0), Color(0.42, 0.32, 0.2), Vector3(0, rng.randf() * 40.0, 0))
		Props.lantern(root, Vector3(3.2, 0, z + 2.6), 2.2)
		shop.name = "Shop%d" % i
	# The half-ruined two-storey building, lit inside.
	var b := Props.node(root, Vector3(8, 0, -16))
	Props.box(b, Vector3(10, 3.2, 7), Vector3(0, 1.6, 0), Props.CONCRETE)
	Props.box(b, Vector3(6, 3.0, 7), Vector3(-2, 4.7, 0), Props.CONCRETE)
	Props.ruined_wall(b, Vector3(3.5, 3.2, 3.4), 4.0, 2.0, 0, Props.CONCRETE, rng)
	for k in 4:
		Props.glow(b, Vector3(1.0, 1.0, 0.1), Vector3(-3.5 + k * 2.2, 1.8, 3.52), Props.LAMP.darkened(0.15))
	for k in 2:
		Props.glow(b, Vector3(1.0, 1.0, 0.1), Vector3(-3.5 + k * 2.2, 4.9, 3.52), Props.LAMP.darkened(0.25))
	Props.rubble(root, Vector3(12, 3.2, -13), 1.5, 10, rng)
	# The crane: a lattice tower, its arm, a cable and the hanging platform.
	var cr := Props.node(root, Vector3(-1, 0, -12))
	var crane_col := Color(0.62, 0.52, 0.25)
	for corner in [Vector3(-0.7, 0, -0.7), Vector3(0.7, 0, -0.7), Vector3(-0.7, 0, 0.7), Vector3(0.7, 0, 0.7)]:
		Props.box(cr, Vector3(0.18, 16, 0.18), corner + Vector3(0, 8, 0), crane_col)
	for k in 8:
		Props.box(cr, Vector3(1.6, 0.12, 0.12), Vector3(0, 1 + k * 2.0, 0.7), crane_col, Vector3(0, 0, 40 if k % 2 == 0 else -40))
		Props.box(cr, Vector3(0.12, 0.12, 1.6), Vector3(0.7, 2 + k * 2.0, 0), crane_col, Vector3(40 if k % 2 == 0 else -40, 0, 0))
	Props.box(cr, Vector3(14, 0.5, 0.9), Vector3(5.5, 16.2, 0), crane_col)
	Props.box(cr, Vector3(1.6, 1.4, 1.6), Vector3(0, 16.9, 0), crane_col.darkened(0.2))
	Props.box(cr, Vector3(2.5, 1.2, 1.2), Vector3(-2.5, 15.6, 0), Props.CONCRETE_DARK)
	Props.box(cr, Vector3(0.05, 9.0, 0.05), Vector3(9.0, 11.5, 0), Props.STEEL_DARK)
	var plat := Props.node(cr, Vector3(9.0, 7.0, 0))
	plat.name = "Platform"
	Props.box(plat, Vector3(2.6, 0.2, 2.2), Vector3.ZERO, Color(0.4, 0.3, 0.2))
	for s in [-1.0, 1.0]:
		Props.box(plat, Vector3(2.6, 0.08, 0.06), Vector3(0, 0.8, s * 1.1), Props.STEEL)
		Props.box(plat, Vector3(0.06, 0.8, 0.06), Vector3(-1.3, 0.4, s * 1.1), Props.STEEL)
		Props.box(plat, Vector3(0.06, 0.8, 0.06), Vector3(1.3, 0.4, s * 1.1), Props.STEEL)
	Npc.make(plat, {"species": "otter", "outfit": "vest", "hat": "goggles", "cloth": Color(0.4, 0.34, 0.28), "cloth2": Color(0.55, 0.5, 0.42)},
			Vector3(0.3, 0.1, 0), deg_to_rad(80))
	# Townsfolk about the street (a child among them), and a couple
	# standing at the shops.
	var walkers: Array = []
	for i in 6:
		var keep := {"child": true, "tool": "none"} if i == 2 else {"child": false}
		if i == 4:
			keep["tool"] = "basket"
		var who := Npc.make(root, Npc.random_look(400 + i, keep), Vector3(rng.randf_range(-1.5, 2.0), 0, 18 - i * 6.0), 0.0)
		walkers.append(who)
	root.set_meta("walkers", walkers)
	for i in 3:
		Npc.make(root, Npc.random_look(450 + i, {"child": false, "outfit": "apron" if i == 0 else Npc.OUTFITS[(i * 3) % 7]}),
				Vector3(3.0, 0, 13.0 - i * 6.0), deg_to_rad(-90))
	Props.lantern(root, Vector3(-4, 0, 6), 2.6)
	Props.lantern(root, Vector3(-4, 0, -6), 2.6)
	return root


# 5. Two armies charging: foot soldiers, and riders on bikes with lamp-posts
# for lances.
static func armies() -> Node3D:
	var root := Node3D.new()
	root.name = "Armies"
	var rng := _rng(5)
	Props.ground(root, Vector2(140, 80), Color(0.4, 0.37, 0.27))
	Props.grass(root, Vector3(0, 0, 0), Vector2(100, 40), 220, rng)
	for i in 6:
		Props.rubble(root, Vector3(rng.randf_range(-50, 50), 0, rng.randf_range(-30, -12)), 2.5, 12, rng)
	var sides := {
		-1: ["goblin_fighter", "kobold_archer", "goblin_fighter", "ogre_warrior", "kobold_archer", "goblin_fighter"],
		1: ["bandit_arcanist", "orc_shaman", "ogre_warrior", "orc_shaman", "bandit_arcanist", "ogre_warrior"],
	}
	var movers: Array = []
	for side in [-1, 1]:
		var facing := deg_to_rad(-90.0) if side == -1 else deg_to_rad(90.0)  # towards the middle
		var list: Array = sides[side]
		for i in list.size():
			var z := -6.0 + i * 2.4
			var who := Actor.make(root, "res://scenes/characters/%s.tscn" % list[i], Vector3(side * rng.randf_range(40, 44), 0, z), facing)
			movers.append([who, 4.6 + rng.randf_range(-0.3, 0.3)])
		# Riders on bikes with lamp-post lances, out in front.
		for i in 3:
			var bike := Props.node(root, Vector3(side * 54.0, 0, -4.0 + i * 4.5), 90.0 * -side)
			bike.rotation.y = facing
			Props.cyl(bike, 0.42, 0.42, 0.12, Vector3(0, 0.42, -0.75), Color(0.1, 0.1, 0.11), Vector3(0, 0, 90), 10)
			Props.cyl(bike, 0.42, 0.42, 0.12, Vector3(0, 0.42, 0.75), Color(0.1, 0.1, 0.11), Vector3(0, 0, 90), 10)
			Props.box(bike, Vector3(0.12, 0.12, 1.5), Vector3(0, 0.75, 0), Props.RUST, Vector3(-8, 0, 0))
			Props.box(bike, Vector3(0.1, 0.6, 0.1), Vector3(0, 0.75, -0.7), Props.STEEL_DARK, Vector3(20, 0, 0))
			Props.box(bike, Vector3(0.6, 0.06, 0.06), Vector3(0, 1.05, -0.8), Props.STEEL_DARK)
			var rider_scene: String = ["goblin_fighter", "kobold_archer", "goblin_fighter"][i] if side == -1 else ["bandit_arcanist", "orc_shaman", "bandit_arcanist"][i]
			var rider := Actor.make(bike, "res://scenes/characters/%s.tscn" % rider_scene, Vector3(0, 0.55, 0.15), 0.0)
			rider.scale = Vector3.ONE * 0.92
			# The lamp-post: a long pole couched under the arm, its lamp out front.
			Props.cyl(bike, 0.07, 0.09, 4.6, Vector3(0.35, 1.45, -1.6), Props.STEEL_DARK, Vector3(-84, 0, 0), 6)
			Props.box(bike, Vector3(0.35, 0.25, 0.5), Vector3(0.35, 1.7, -3.9), Props.STEEL_DARK)
			Props.glow(bike, Vector3(0.25, 0.12, 0.4), Vector3(0.35, 1.6, -3.9), Props.LAMP.darkened(0.4))
			movers.append([bike, 7.0 + rng.randf_range(-0.4, 0.4)])
	root.set_meta("movers", movers)
	return root


# 6. Three treasure hunters prying open a ruined elevator; one keeps watch.
static func elevator() -> Node3D:
	var root := Node3D.new()
	root.name = "Elevator"
	var rng := _rng(6)
	Props.box(root, Vector3(24, 0.4, 18), Vector3(0, -0.2, 0), Props.CONCRETE_DARK)
	Props.box(root, Vector3(24, 8, 0.6), Vector3(0, 4, -5), Props.CONCRETE)
	Props.ruined_wall(root, Vector3(-10, 0, 0), 10, 6, 90, Props.CONCRETE, rng, false)
	# The elevator: a steel frame, the doors pried a hand apart, the dark shaft.
	var e := Props.node(root, Vector3(0, 0, -4.68))
	Props.box(e, Vector3(3.4, 3.4, 0.3), Vector3(0, 1.7, 0), Props.STEEL_DARK)
	Props.box(e, Vector3(2.6, 2.8, 0.32), Vector3(0, 1.4, 0.02), Color(0.02, 0.02, 0.03))
	var left := Props.box(e, Vector3(1.15, 2.8, 0.12), Vector3(-0.78, 1.4, 0.22), Props.STEEL)
	var right := Props.box(e, Vector3(1.15, 2.8, 0.12), Vector3(0.78, 1.4, 0.22), Props.STEEL)
	left.name = "DoorL"
	right.name = "DoorR"
	Props.box(e, Vector3(1.2, 0.3, 0.1), Vector3(0, 3.1, 0.2), Props.STEEL_DARK)
	Props.glow(e, Vector3(0.5, 0.12, 0.05), Vector3(0, 3.1, 0.26), Color(0.55, 0.2, 0.15))
	# Cables hanging from the broken ceiling, rubble, their lantern.
	for i in 5:
		Props.box(root, Vector3(0.05, rng.randf_range(1.5, 3.5), 0.05), Vector3(rng.randf_range(-6, 6), 6.5, rng.randf_range(-4, 2)), Color(0.1, 0.1, 0.1), Vector3(0, 0, rng.randf_range(-15, 15)))
	Props.rubble(root, Vector3(-5, 0, -2), 3.0, 30, rng)
	Props.rubble(root, Vector3(6, 0, -3), 2.0, 16, rng)
	Props.box(root, Vector3(0.3, 0.4, 0.3), Vector3(2.4, 0.2, -2.6), Color(0.3, 0.22, 0.14))
	Props.glow(root, Vector3(0.2, 0.22, 0.2), Vector3(2.4, 0.55, -2.6), Props.LAMP)
	Props.light(root, Vector3(2.4, 1.0, -2.4), Props.LAMP, 2.2, 9.0)
	# The trio: the same treasure hunters the party meets in the mine. Two
	# work crowbars into the gap and haul the doors apart; they shudder
	# and creep a little wider with each pull.
	var rat := Actor.make(root, "res://scenes/characters/goblin_fighter.tscn", Vector3(-0.85, 0, -3.75), deg_to_rad(-48))
	var arc := Actor.make(root, "res://scenes/characters/bandit_arcanist.tscn", Vector3(0.55, 0, -3.6), deg_to_rad(40))
	var kob := Actor.make(root, "res://scenes/characters/kobold_archer.tscn", Vector3(3.5, 0, -0.5), deg_to_rad(150))
	rat.name = "Ratkin"
	arc.name = "Arcanist"
	Actor.hold(rat, Actor.CROWBAR)
	Actor.hold(arc, Actor.CROWBAR)
	var budge := func():
		if is_instance_valid(left) and left.is_inside_tree():
			_budge(left, right)
	Actor.loop_sequence(rat, Actor.pry(-1.0), 2.3, {0.95: budge})
	Actor.loop_sequence(arc, Actor.pry(1.0), 2.3, {}, 0.12)
	root.set_meta("doors", [left, right])
	root.set_meta("guard", kob)
	return root


static func _bus(parent: Node3D) -> Node3D:
	var bus := Props.node(parent)
	bus.name = "Bus"
	var body := Props.OLIVE
	Props.box(bus, Vector3(2.7, 2.3, 10.0), Vector3(0, 2.15, 0), body)
	Props.box(bus, Vector3(2.75, 0.2, 10.1), Vector3(0, 3.35, 0), body.darkened(0.2))
	for k in 7:
		for s in [-1.0, 1.0]:
			Props.box(bus, Vector3(0.05, 0.8, 1.0), Vector3(s * 1.36, 2.6, -3.9 + k * 1.3), Props.WINDOW)
	Props.box(bus, Vector3(2.3, 0.9, 0.05), Vector3(0, 2.6, -5.01), Props.WINDOW)
	Props.glow(bus, Vector3(0.35, 0.2, 0.05), Vector3(-0.9, 1.6, -5.03), Props.LAMP)
	Props.glow(bus, Vector3(0.35, 0.2, 0.05), Vector3(0.9, 1.6, -5.03), Props.LAMP)
	# The door in the middle of the left side (as inside).
	Props.box(bus, Vector3(0.05, 1.9, 1.0), Vector3(-1.37, 2.05, 0.0), Color(0.1, 0.09, 0.08))
	# Armour plates bolted on, a spare tread on the roof.
	Props.box(bus, Vector3(2.8, 0.7, 3.0), Vector3(0, 1.45, -3.0), body.darkened(0.12))
	Props.box(bus, Vector3(1.6, 0.3, 3.0), Vector3(0, 3.6, 1.5), Color(0.15, 0.15, 0.16))
	# The treads: long blocks with plates, road wheels inside.
	for s in [-1.0, 1.0]:
		Props.box(bus, Vector3(0.7, 1.0, 9.6), Vector3(s * 1.1, 0.5, 0), Color(0.13, 0.13, 0.14))
		for k in 16:
			Props.box(bus, Vector3(0.74, 0.08, 0.32), Vector3(s * 1.1, 1.02, -4.6 + k * 0.62), Color(0.2, 0.2, 0.21))
		for k in 5:
			Props.cyl(bus, 0.35, 0.35, 0.72, Vector3(s * 1.1, 0.5, -3.6 + k * 1.8), Props.STEEL_DARK, Vector3(0, 0, 90), 8)
	return bus


# 7. The tread bus on a broken highway.
static func highway() -> Node3D:
	var root := Node3D.new()
	root.name = "Highway"
	var rng := _rng(7)
	Props.ground(root, Vector2(200, 200), Props.GRASS_DARK, -6.0)
	Props.grass(root, Vector3(20, -6, 0), Vector2(40, 120), 200, rng)
	# The raised road on pillars, slabs missing, rails bent.
	Props.road(root, Vector3(0, 0, 70), 150, 9.0, rng, 0.06)
	for i in 10:
		var z := 60.0 - i * 14.0
		Props.box(root, Vector3(1.6, 6.0, 1.6), Vector3(-2.5, -3.1, z), Props.CONCRETE_DARK)
		Props.box(root, Vector3(1.6, 6.0, 1.6), Vector3(2.5, -3.1, z), Props.CONCRETE_DARK)
	for i in 30:
		if rng.randf() < 0.3:
			continue
		var z := 68.0 - i * 5.0
		Props.box(root, Vector3(0.15, 0.6, 4.6), Vector3(4.6, 0.4, z), Props.STEEL, Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-15, 15)))
	for i in 4:
		Props.car(root, Vector3(-3.0 + rng.randf_range(-0.5, 0.5), 0.1, 40 - i * 30.0), rng.randf_range(-30, 30), Props.RUST, rng)
	var bus := _bus(root)
	bus.position = Vector3(0, 0.1, 55)
	return root


# 8. Inside the bus: soldiers on the benches, and at the back, Wyr and the
# two soldiers who go with them.
## Inside the bus: seats (on the benches, facing the aisle) and standing
## spots (by the grab poles, [position, facing]).
const POLES := [-3.4, -1.0, 1.4]
## The way out: a door in the middle of the left side.
const DOOR_Z := 0.0
const DOOR_OUT := Vector3(-1.35, 0, 0.0)
const SEATED := [Vector3(-1.02, 0, -4.4), Vector3(-1.02, 0, -3.3), Vector3(-1.02, 0, -2.2), Vector3(-1.02, 0, -1.1),
		Vector3(-1.02, 0, 1.1), Vector3(-1.02, 0, 2.2), Vector3(1.02, 0, -4.4), Vector3(1.02, 0, -2.3),
		Vector3(1.02, 0, 0.2), Vector3(1.02, 0, 2.2)]
const STANDING := [[Vector3(0.6, 0, -3.1), 0.0], [Vector3(0.6, 0, -0.7), PI], [Vector3(0.6, 0, 1.1), 0.0]]


## A hand strap hanging from a bar under the roof, where a standing
## soldier's raised right hand is (Thiago, 23 Nov: holding on to something).
static func _strap(root: Node3D, at: Vector3, yaw: float, soldier: Combatant = null) -> void:
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var hand := at + right * 0.34 + Vector3(0, 0, -0.02 if yaw == 0.0 else 0.02)
	Props.box(root, Vector3(0.05, 0.05, 1.2), Vector3(hand.x, 2.36, hand.z), Props.STEEL)
	# The strap hangs from the bar down to wherever this soldier's fist
	# really is (they're not all the same height; a fixed strap left the
	# shorter ones reaching for air. Thiago, 23 Nov).
	var strap := Props.node(root, Vector3(hand.x, 0, hand.z))
	var grip := 2.08
	var dark := Color(0.2, 0.18, 0.16)
	var band := Props.box(strap, Vector3(0.025, 1.0, 0.025), Vector3.ZERO, dark)
	Props.box(strap, Vector3(0.12, 0.03, 0.04), Vector3(0, 0, 0), dark).name = "Loop"
	Props.box(strap, Vector3(0.03, 0.1, 0.04), Vector3(-0.05, 0.04, 0), dark).name = "SideL"
	Props.box(strap, Vector3(0.03, 0.1, 0.04), Vector3(0.05, 0.04, 0), dark).name = "SideR"
	var place := func(top: float):
		# The loop's bar sits in the fist, a little under its top.
		var y := clampf(top - 0.07, 1.2, 2.2)
		strap.position.y = y
		band.position.y = (2.36 - y) * 0.5
		band.scale.y = 2.36 - y
		if is_instance_valid(soldier):
			var arm := soldier.find_child("ArmR", true, false) as Node3D
			if arm:
				var fist := _fist(arm, root)
				strap.position.x = fist.x
				strap.position.z = fist.z
	place.call(grip)
	if soldier:
		var measure := func():
			for f in 3:
				if not soldier.is_inside_tree():
					return
				await soldier.get_tree().process_frame
			var arm := soldier.find_child("ArmR", true, false) as Node3D
			if arm:
				place.call(_fist(arm, root).y)
		var go := func():
			if soldier.is_inside_tree():
				measure.call()
			else:
				soldier.tree_entered.connect(measure, CONNECT_ONE_SHOT)
		Actor._when_ready(soldier, go)


## The top of a raised arm (its fist), in the given node's space.
static func _fist(arm: Node3D, space: Node3D) -> Vector3:
	var best := Vector3(0, -99, 0)
	for m in arm.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var box: AABB = mi.global_transform * mi.get_aabb()
		if box.end.y > best.y:
			best = Vector3(box.get_center().x, box.end.y, box.get_center().z)
	return space.to_local(best)


static func bus_inside() -> Node3D:
	var root := Node3D.new()
	root.name = "BusInside"
	var rng := _rng(8)
	var hull := Color(0.3, 0.31, 0.24)
	Props.box(root, Vector3(2.8, 0.2, 11), Vector3(0, -0.1, 0), Color(0.22, 0.2, 0.17))
	Props.box(root, Vector3(2.8, 0.2, 11), Vector3(0, 2.5, 0), hull.darkened(0.25))
	for s in [-1.0, 1.0]:
		Props.box(root, Vector3(0.2, 2.6, 11), Vector3(s * 1.5, 1.2, 0), hull)
		for k in 7:
			var wz := -4.0 + k * 1.3
			if s < 0.0 and absf(wz - DOOR_Z) < 0.8:
				continue  # the door's there
			Props.glow(root, Vector3(0.05, 0.75, 0.95), Vector3(s * 1.39, 1.6, wz), Color(0.56, 0.6, 0.56))
		# Benches along each side (stopping short of the back, where the
		# three stand; the left one broken by the door).
		if s > 0.0:
			Props.box(root, Vector3(0.6, 0.45, 7.4), Vector3(s * 1.05, 0.22, -1.0), Color(0.32, 0.24, 0.16))
		else:
			Props.box(root, Vector3(0.6, 0.45, 4.15), Vector3(s * 1.05, 0.22, -2.625), Color(0.32, 0.24, 0.16))
			Props.box(root, Vector3(0.6, 0.45, 2.15), Vector3(s * 1.05, 0.22, 1.625), Color(0.32, 0.24, 0.16))
	# The door in the middle of the left side: open, daylight outside.
	Props.glow(root, Vector3(0.06, 2.1, 1.0), Vector3(-1.39, 1.05, DOOR_Z), Color(0.82, 0.84, 0.78))
	for dz in [-0.55, 0.55]:
		Props.box(root, Vector3(0.12, 2.2, 0.1), Vector3(-1.36, 1.1, DOOR_Z + dz), hull.darkened(0.3))
	Props.box(root, Vector3(0.12, 0.1, 1.2), Vector3(-1.36, 2.2, DOOR_Z), hull.darkened(0.3))
	# Grab poles down the right of the aisle.
	for z in POLES:
		Props.cyl(root, 0.04, 0.04, 2.6, Vector3(0.62, 1.2, z), Props.STEEL, Vector3.ZERO, 6)
	# The soldiers: most seated on the benches facing the aisle, a few
	# standing by the poles holding on. The aisle stays clear (x -0.45 to
	# 0.3) for the Captain and for everyone getting off.
	var extras: Array[Combatant] = []
	var i := 0
	for spot in SEATED:
		var at: Vector3 = spot
		var k := Npc.make(root, Npc.soldier_look(50 + i), at, deg_to_rad(-90.0) if at.x < 0 else deg_to_rad(90.0))
		k.name = "Soldier%d" % i
		Actor.sit(k)
		extras.append(k)
		i += 1
	for spot in STANDING:
		var k := Npc.make(root, Npc.soldier_look(50 + i), spot[0], spot[1])
		k.name = "Soldier%d" % i
		Actor.hold_pole(k)
		_strap(root, spot[0], spot[1], k)
		extras.append(k)
		i += 1
	root.set_meta("extras", extras)
	# At the back: Wyr, Albert and Merlowe.
	var wyr := Actor.make(root, "res://scenes/characters/knight.tscn", Vector3(0, 0, 3.6), 0.0)
	var albert := Npc.make(root, Cast.ALBERT, Vector3(-0.85, 0, 4.2), deg_to_rad(30))
	var merlowe := Npc.make(root, Cast.MERLOWE, Vector3(0.85, 0, 4.1), deg_to_rad(-30))
	wyr.name = "Wyr"
	Actor.sheathe(wyr)  # a crowded bus: nobody wants a sword in the eye
	albert.name = "Albert"
	merlowe.name = "Merlowe"
	# The Captain, out of sight at the front until he steps in.
	var captain := Npc.make(root, Cast.CAPTAIN, Vector3(-0.08, 0, -5.2), PI)
	captain.name = "Captain"
	captain.visible = false
	Props.light(root, Vector3(0, 2.2, 0), Color(0.9, 0.85, 0.75), 0.8, 8.0)
	Props.light(root, Vector3(0, 2.2, 3.8), Color(0.9, 0.85, 0.75), 0.8, 5.0)
	return root


# --- Little effects ----------------------------------------------------------

## A puff of grit where a pickaxe lands.
static func _puff(parent: Node3D, at: Vector3, color: Color, count: int) -> void:
	for i in count:
		var bit := Props.box(parent, Vector3(0.08, 0.08, 0.08), at, color.lightened(randf() * 0.2), Vector3(randf() * 90, randf() * 90, 0))
		var to := at + Vector3(randf_range(-0.4, 0.4), randf_range(0.2, 0.6), randf_range(-0.4, 0.4))
		var t := bit.create_tween()
		t.tween_property(bit, "position", to, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(bit, "position:y", 0.07, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)  # (resting just above the ground, not in it: no flicker)
		t.tween_property(bit, "scale", Vector3.ZERO, 0.4)
		t.tween_callback(bit.queue_free)


## A shovelful of dirt thrown in an arc onto a heap.
static func _toss(parent: Node3D, from: Vector3, to: Vector3) -> void:
	for i in 6:
		var bit := Props.box(parent, Vector3(0.1, 0.07, 0.1), from, Props.DIRT.darkened(randf() * 0.2), Vector3(0, randf() * 90, 0))
		var land := to + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
		var mid := from.lerp(land, 0.5) + Vector3(0, 1.0, 0)
		var t := bit.create_tween()
		t.tween_method(func(k: float):
			bit.position = from.lerp(mid, k).lerp(mid.lerp(land, k), k), 0.0, 1.0, 0.55 + randf() * 0.15)
		t.tween_interval(1.2)
		t.tween_property(bit, "scale", Vector3.ZERO, 0.4)
		t.tween_callback(bit.queue_free)


## The elevator doors shudder under the crowbars and give a little (never
## all the way).
static func _budge(left: Node3D, right: Node3D) -> void:
	var gap := right.position.x - left.position.x
	var wider := minf(gap + 0.035, 1.56 + 0.32)  # closed: 1.56 apart
	for door in [left, right]:
		var base := -wider / 2.0 if door == left else wider / 2.0
		var t: Tween = (door as Node3D).create_tween()
		t.tween_property(door, "position:x", base + (0.025 if door == left else -0.025), 0.06)
		t.tween_property(door, "position:x", base - (0.02 if door == left else -0.02), 0.06)
		t.tween_property(door, "position:x", base, 0.08)
