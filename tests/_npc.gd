extends SceneTree
# NPCs for cutscenes (Npc): every species builds with joints and the
# animator; no humans; heights, builds and children; the same seed gives the
# same person; tools sit in the right hand; Actor.hold swaps a fighter's
# weapon for a tool; digging and prying play as pose sequences; the
# elevator doors budge under the crowbars but never open all the way.
var t := 0.0
var step := 0
var fails := 0
var world: Node3D
var npcs: Array = []
var digger: Combatant
var rat: Combatant
var lift: Node3D
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	world = Node3D.new()
	root.add_child(world)
	for i in Npc.SPECIES.size():
		npcs.append(Npc.make(world, {"species": Npc.SPECIES[i], "outfit": Npc.OUTFITS[i % Npc.OUTFITS.size()],
				"hat": Npc.HATS[i % Npc.HATS.size()], "tool": Npc.TOOLS[i % Npc.TOOLS.size()], "tool_belt": i % 2 == 0},
				Vector3(i * 1.5, 0, 0)))
	npcs.append(Npc.make(world, {"species": "fox", "child": true}, Vector3(0, 0, 3)))
	npcs.append(Npc.make(world, {"species": "fox", "height": 1.2, "build": "stout"}, Vector3(2, 0, 3)))
	digger = Npc.make(world, {"species": "badger", "tool": "pickaxe"}, Vector3(0, 0, 6))
	for i in Npc.NAMED_SPECIES.size():
		named.append(Npc.make(world, {"species": Npc.NAMED_SPECIES[i]}, Vector3(i * 1.5, 0, 9)))
	rat = Actor.make(world, "res://scenes/characters/goblin_fighter.tscn", Vector3(3, 0, 6))
	Actor.hold(rat, Actor.CROWBAR)
	lift = IntroSets.elevator()
	world.add_child(lift)
var named: Array[Combatant] = []
func joint(c: Combatant, n: String) -> Node3D:
	return c.get_node("Body").find_child(n, true, false) as Node3D
func _process(d) -> bool:
	t += d
	match step:
		0:
			if t < 0.2: return false
			check(not "human" in Npc.SPECIES and Npc.SPECIES.size() >= 22, "%d species, no humans" % Npc.SPECIES.size())
			var built := 0
			for i in Npc.SPECIES.size():
				var c: Combatant = npcs[i]
				if c.anim != null and joint(c, "Head") and joint(c, "ArmR") and joint(c, "LegL"):
					built += 1
			check(built == Npc.SPECIES.size(), "every species builds, with joints and the animator (%d)" % built)
			check(joint(npcs[Npc.SPECIES.find("fox")], "Tail") != null, "a fox has a tail joint")
			var named_built := 0
			for c in named:
				if c.anim != null and joint(c, "Head") and joint(c, "Tail") and joint(c, "LegL"):
					named_built += 1
			check(named_built == Npc.NAMED_SPECIES.size(), "the named-only species build, with tails (%d)" % named_built)
			check(named[Npc.NAMED_SPECIES.find("armadillo")].get_node("Body").get_child_count() > 0 and not Npc._shell({"species": "armadillo"}).is_empty() and Npc._shell({"species": "fox"}).is_empty(), "the armadillo has its shell (and nobody else)")
			check(not Npc.NAMED_SPECIES.any(func(sp): return sp in Npc.SPECIES), "named-only species never picked at random")
			var child: Combatant = npcs[Npc.SPECIES.size()]
			var tall: Combatant = npcs[Npc.SPECIES.size() + 1]
			check(child.get_node("Body").scale.y < 0.7 and joint(child, "Head").scale.y > 1.1, "a child: small, with a bigger head")
			check(tall.get_node("Body").scale.y > 1.15 and tall.get_node("Body").scale.x > tall.get_node("Body").scale.y, "tall and stout")
			check(Npc.random_look(77) == Npc.random_look(77) and Npc.random_look(77) != Npc.random_look(78), "the same seed, the same person")
			check(bool(Npc.random_look(5, {"child": true})["child"]) and float(Npc.random_look(5, {"child": true})["height"]) < 0.75, "random children are small")
			check(joint(digger, "WeapR") != null and joint(digger, "WeapR").get_child_count() >= 3, "a tool in the right hand")
			check(not npcs[0].get_node("NameLabel").visible, "no floating names")
			var tool := joint(rat, "Tool")
			var hidden := 0
			for holder in [joint(rat, "ArmR"), joint(rat, "ForearmR")]:
				if holder == null:
					continue
				for held in holder.get_children():
					if held is Node3D and not held is MeshInstance3D and held.name != "Tool" and not held.visible:
						hidden += 1
			check(tool != null and hidden >= 1, "the Ratkin puts his weapon away for the crowbar")
			digger.anim.play_sequence(Actor.DIG_PICK)
			step = 1
			t = 0.0
		1:
			if t < 0.45: return false
			var hand := (joint(digger, "ArmR").global_basis * Vector3.DOWN).normalized()
			check(hand.y > 0.6, "digging: the pickaxe goes up over the head (arm points %s)" % hand)
			step = 2
			t = 0.0
		2:
			if t < 0.2: return false
			var hand := (joint(digger, "ArmR").global_basis * Vector3.DOWN).normalized()
			check(hand.y < 0.0 and hand.z < -0.3, "then comes down in front (arm points %s)" % hand)
			var doors: Array = lift.get_meta("doors")
			var gap0: float = doors[1].position.x - doors[0].position.x
			for i in 40:
				IntroSets._budge(doors[0], doors[1])
			step = 3
			t = 0.0
			set_meta("gap0", gap0)
		3:
			if t < 0.4: return false
			var doors: Array = lift.get_meta("doors")
			var gap: float = doors[1].position.x - doors[0].position.x
			check(gap > float(get_meta("gap0")) and gap <= 1.56 + 0.33, "the doors give a little, never all the way (%.2f)" % gap)
			var pull := Actor.pry(1.0)
			check(pull["keys"].size() >= 4 and Vector3(pull["keys"][1][1]["lean"]).x < -15.0, "prying: leaning back to haul")
			print("FAILS: ", fails)
			quit()
			return true
	return false
