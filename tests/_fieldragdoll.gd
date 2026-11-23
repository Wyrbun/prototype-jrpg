extends SceneTree
# Fights on the field: a beaten enemy thrown towards the room's wall lands
# against it, inside the room, not beyond it (ragdolls hit the room's
# walls); after the win the soldiers stand where they ended the fight, never
# behind a wall or off the floor.
var t := 0.0
var step := 0
var fails := 0
var b: BattleArena
var f: FieldScene
var kob: Combatant
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.PROLOGUE_ROOM, FieldScene.PROLOGUE_ENTRY)
	change_scene_to_file(FieldScene.SCENE)
func find(type) -> Node:
	for c in root.get_children():
		if is_instance_of(c, type): return c
	return null
func _process(d) -> bool:
	t += d
	if t > 20.0:
		check(false, "step %d timed out" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			f = find(FieldScene)
			if f == null or t < 0.6: return false
			f.leader.place(Vector3(-7.3, 0, -3.8), -PI / 2.0)
			f.swing()
			step = 1
			t = 0.0
		1:
			b = find(BattleArena)
			if b == null or t < 0.5: return false
			# The Kobold by the east wall (x = 8), thrown at it by a big blow
			# from the west.
			kob = b.enemies[1]
			kob.global_position = Vector3(7.0, 0, 0)
			var hitter: Combatant = b.party[0]
			hitter.global_position = Vector3(5.5, 0, 0)
			kob.take_damage(kob.max_hp * 3, false)
			b._start_ragdoll(kob, hitter)
			# Thrown hard at the wall.
			(kob.get_node("Limp") as Ragdoll).launch(Vector3(12, 3, 0), Vector3(0, 0, 8))
			step = 2
			t = 0.0
		2:
			if t < 2.0: return false
			var torso := kob.get_node_or_null("Limp")
			var lowest_x := -INF
			if torso:
				for body in torso.get_children():
					if body is RigidBody3D:
						lowest_x = maxf(lowest_x, body.global_position.x)
			check(torso != null, "the Kobold is thrown (a ragdoll)")
			check(lowest_x < 8.3 and lowest_x > 4.0, "it lands against the east wall, not beyond it (furthest part x %.2f; the wall is 8 to 8.5)" % lowest_x)
			b.enemies[0].take_damage(b.enemies[0].max_hp * 3, false)
			b._check_enemies()
			step = 3
			t = 0.0
		3:
			if b.field_director._panel == null: return false
			# Where everyone ended the fight: the soldiers where a straight
			# line behind Wyr would cross the west wall.
			b.party[0].global_position = Vector3(-7.2, 0, 4.0)
			b.party[0].rotation.y = -PI / 2.0  # facing east: "behind" is west, through the wall
			b.party[1].global_position = Vector3(-6.0, 0, 5.0)
			b.party[2].global_position = Vector3(-5.0, 0, 4.0)
			b.field_director._panel.close()
			step = 4
			t = 0.0
		4:
			f = find(FieldScene)
			if f == null or t < 0.5: return false
			var ok := true
			for w in f.party:
				if w.global_position.x < -7.6 or w.global_position.y < -0.5:
					ok = false
			check(ok, "after the win nobody is behind the west wall or falling (%s)" % [f.party.map(func(w): return w.global_position)])
			check(f.party[1].global_position.distance_to(Vector3(-6.0, 0, 5.0)) < 0.6, "the soldiers stand where they ended the fight (%s)" % f.party[1].global_position)
			print("FAILS: ", fails)
			quit()
			return true
	return false
