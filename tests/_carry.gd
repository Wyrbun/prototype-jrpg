extends SceneTree
# Weapons put away (Thiago): outside dungeons (the Outskirts camp) Wyr's
# sword is sheathed at the hip and the staffs are on the others' backs;
# in a dungeon room too (drawn for a fight or a swing, Thiago 5 Dec); no swinging at the camp. Albert
# holds a spellbook and Merlowe a short staff (not the class's long
# staffs), carried at his hip and across her back when put away. In cutscenes: soldiers
# carry a sheathed sword, guards on duty a spear, Albert his book and
# Merlowe her short staff at their hips, Wyr's sword sheathed in the bus. Also the field's faster run, with Sneak (Shift) a walk.
var f: FieldScene
var t := 0.0
var step := 0
var fails := 0
var world: Node3D
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = FieldScene.OUTSKIRTS
	FieldScene.start_entry = FieldScene.OUTSKIRTS_ENTRY
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
	world = Node3D.new()
	root.add_child(world)
func put_away(c: Combatant) -> bool:
	var w := c.get_node("Body").find_child("WeapR", true, false) as Node3D
	return w != null and w.get_parent() == c.get_node("Body")
func has_parts(c: Combatant, colour: Color) -> bool:
	for mi in c.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).material_override == Figure.material(colour):
			return true
	return false
func _process(d) -> bool:
	t += d
	match step:
		0:
			if t < 1.0: return false
			check(f.room.name == "Outskirts" and not f.room.dungeon, "the camp isn't a dungeon")
			check(put_away(f.party[0].figure) and f.party[0].figure.get_node("Body").get_node_or_null("Scabbard") != null, "at the camp Wyr's sword is sheathed at the hip")
			var book := f.party[1].figure.get_node("Body").find_child("WeapR", true, false) as Node3D
			var short := f.party[2].figure.get_node("Body").find_child("WeapR", true, false) as Node3D
			check(String(book.get_meta("carry", "")) == "book" and String(short.get_meta("carry", "")) == "short_staff", "Albert has a spellbook, Merlowe a short staff")
			check(put_away(f.party[1].figure) and put_away(f.party[2].figure) and book.position.is_equal_approx(Npc.BOOK_STOWED[0]) and short.position.is_equal_approx(Actor.SHORT_STAFF_ON_BACK[0]), "put away: Albert's book at his hip, Merlowe's staff across her back (Thiago, 5 Dec)")
			f.swing()
			check(f.leader.swing_left <= 0.0, "no swinging a sheathed sword at the camp")
			check(f.leader.walk_speed > 6.0 and f.leader.walk_speed * FieldScene.SNEAK_SHARE < 2.6, "a faster run (%.1f m/s); Sneak walks (%.1f m/s)" % [f.leader.walk_speed, f.leader.walk_speed * FieldScene.SNEAK_SHARE])
			var e := FieldEnemy.new()
			check(e.chase_speed < f.leader.walk_speed, "chasers are a little slower than the run")
			e.free()
			f.go_to(FieldScene.PROLOGUE_ROOM, FieldScene.PROLOGUE_ENTRY)
			step = 1
			t = 0.0
		1:
			if t < 2.0: return false
			check(f.room.dungeon, "the test hall stands in for a dungeon room")
			# (Thiago, 5 Dec) Away while exploring, dungeons too: drawn for a
			# fight or a swing (see _sheathe).
			check(put_away(f.party[0].figure) and put_away(f.party[1].figure) and put_away(f.party[2].figure), "in a dungeon too, weapons stay away while exploring")
			Actor.sheathe(f.party[0].figure, false)
			check(f.party[0].figure.anim.joints.has("WeapR"), "drawn, Wyr's sword moves with the hand again")
			var ev := InputEventAction.new()
			ev.action = "confirm"
			ev.pressed = true
			Input.parse_input_event(ev)
			step = 10
			t = 0.0
		10:
			if t < 0.05: return false
			var up := InputEventAction.new()
			up.action = "confirm"
			up.pressed = false
			Input.parse_input_event(up)
			check(f.leader.swing_left > 0.0, "and pressing Confirm swings it")
			# Cutscene figures.
			var soldier := Npc.make(world, Npc.soldier_look(5), Vector3(0, -50, 0))
			var guard := Npc.make(world, Npc.soldier_look(6, {"tool": "spear"}), Vector3(2, -50, 0))
			var albert := Npc.make(world, Cast.ALBERT, Vector3(4, -50, 0))
			var town := Npc.make(world, Npc.random_look(7, {"tool": "none"}), Vector3(6, -50, 0))
			var bus := IntroSets.bus_inside()
			world.add_child(bus)
			step = 2
			t = 0.0
			set_meta("cast", [soldier, guard, albert, town, bus])
		2:
			if t < 0.4: return false
			var cast: Array = get_meta("cast")
			check(has_parts(cast[0], Npc.LEATHER.darkened(0.1)) and cast[0].get_node("Body").find_child("WeapR", true, false) == null, "a soldier off duty: sword sheathed, nothing in hand")
			check(cast[1].get_node("Body").find_child("WeapR", true, false) != null and String(cast[1].get_meta("look")["tool"]) == "spear", "a guard on duty holds a spear")
			check(has_parts(cast[2], Npc.BOOK_COVER) and cast[2].get_node("Body").find_child("WeapR", true, false) == null, "in cutscenes Albert's book is at his hip")
			check(not has_parts(cast[3], Npc.LEATHER.darkened(0.1)), "townsfolk carry no sword")
			check(put_away((cast[4] as Node3D).get_node("Wyr")), "in the bus, Wyr's sword is sheathed")
			print("FAILS: ", fails)
			quit()
			return true
	return false
