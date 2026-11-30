extends SceneTree
# Proper limb movement (Thiago, 29 Nov): people-shaped figures (the party,
# NPCs) get elbows and knees (ForearmL/R, ShinL/R, a cap over each bend)
# and a waist (Chest: head, arms and torso turn together); walking bends
# the knees, a kneel is a real kneel, the upper body turns at most 15
# degrees, and the ragdoll still takes every limb and gives it back.
var t := 0.0
var step := 0
var fails := 0
var figs: Array = []
var npc: Combatant
var max_shin := 0.0
var max_chest := 0.0
var sword_lo := 999.0
var sword_hi := -999.0
var max_elbow := 0.0
var max_tilt := 0.0
var max_brace := 0.0
var max_waist := 0.0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	var i := 0
	for cls in ["knight", "archer", "mage", "assassin", "cleric", "monk"]:
		figs.append(Actor.make(world, "res://scenes/characters/%s.tscn" % cls, Vector3(i * 2.0, 0, 0), 0.0))
		i += 1
	npc = Npc.make(world, {"species": "fox", "height": 1.0}, Vector3(-3, 0, 0), 0.0)
func _process(d) -> bool:
	t += d
	match step:
		0:
			if t < 0.5: return false
			for c in figs:
				var b: Node3D = c.get_node("Body")
				var chest := b.get_node_or_null("Chest")
				check(chest != null and chest.get_node_or_null("Torso") != null and chest.find_child("Head", true, false) != null and chest.find_child("ArmR", true, false) != null, "%s: a waist; the torso, head and arms turn on it" % c.class_id)
				check(b.find_child("ForearmL", true, false) != null and b.find_child("ForearmR", true, false) != null, "%s: elbows" % c.class_id)
			for cls in ["knight", "archer", "assassin", "monk"]:
				var c: Combatant = figs.filter(func(f): return f.class_id == cls)[0]
				check(c.get_node("Body").find_child("ShinL", true, false) != null and c.get_node("Body").find_child("ShinR", true, false) != null, "%s: knees" % cls)
			if npc:
				check(npc.get_node("Body").find_child("Chest", true, false) != null and npc.get_node("Body").find_child("ForearmR", true, false) != null, "NPCs too")
			var wyr: Combatant = figs[0]
			check(wyr.get_node("Body").find_child("WeapR", true, false).get_parent().name == "ForearmR", "the sword's in the hand (on the forearm)")
			var whole_shield := false
			for mi in wyr.get_node("Body").find_children("*", "MeshInstance3D", true, false):
				if mi.mesh is BoxMesh and (mi.mesh as BoxMesh).size.is_equal_approx(Vector3(0.07, 0.62, 0.44)) and mi.get_parent().name == "ForearmL":
					whole_shield = true
			check(whole_shield, "the shield stays whole, on the forearm (only thin limb pieces are cut)")
			var monk: Combatant = figs[5]
			var fists := 0
			for mi in monk.get_node("Body").find_children("*", "MeshInstance3D", true, false):
				if mi.mesh is BoxMesh and (mi.mesh as BoxMesh).size.is_equal_approx(Vector3(0.16, 0.14, 0.16)) and String(mi.get_parent().name).begins_with("Forearm"):
					fists += 1
			check(fists == 2, "the Monk's fists (his weapons) are on his forearms")
			wyr.anim.speed_override = 3.0
			step = 1
			t = 0.0
		1:
			var wyr: Combatant = figs[0]
			max_shin = maxf(max_shin, -wyr.anim.joints["ShinL"].rotation_degrees.x)  # (poses read the other way round)
			var arm: Node3D = wyr.anim.joints["ArmR"]
			var sword: Node3D = wyr.anim.joints["WeapR"]
			var rel := arm.global_basis.inverse() * (sword.global_basis * Vector3.UP)
			var ang := rad_to_deg(atan2(rel.z, rel.y))
			sword_lo = minf(sword_lo, ang)
			sword_hi = maxf(sword_hi, ang)
			max_elbow = maxf(max_elbow, absf(wyr.anim.joints["ForearmR"].rotation_degrees.x))
			max_chest = maxf(max_chest, absf(wyr.anim.joints["Chest"].rotation_degrees.y))
			if t < 1.5: return false
			check(max_shin > 25.0, "walking bends the knees (%.0f°)" % max_shin)
			check(max_elbow > 15.0 and sword_hi - sword_lo < 0.5, "the elbow bends (%.0f°) but the sword keeps the angle it's held at (%.1f° of play)" % [max_elbow, sword_hi - sword_lo])
			check(max_chest > 2.0 and max_chest <= 15.01, "the upper body turns a little with the stride (%.1f°, at most 15)" % max_chest)
			wyr.anim.speed_override = 0.0
			Actor.kneel(wyr)
			wyr.anim.play("attack")
			step = 2
			t = 0.0
		2:
			var wyr: Combatant = figs[0]
			max_chest = maxf(max_chest, absf(wyr.anim.joints["Chest"].rotation_degrees.y))
			if t < 0.6: return false
			check(-wyr.anim.joints["ShinR"].rotation_degrees.x > 70.0 and wyr.anim.joints["LegL"].rotation_degrees.x > 60.0, "a real kneel: thigh level, the other knee down")
			check(max_chest <= 15.01, "attacks turn the body at most 15° at the waist (%.1f°)" % max_chest)
			Actor.kneel(wyr, false)
			for c in figs:
				c.anim.play("defend")
			step = 3
			t = 0.0
		3:
			for c in figs:
				var lean: float = absf(c.get_node("Body").rotation_degrees.x)
				max_tilt = maxf(max_tilt, lean)
				if c.anim.joints.has("ShinL"):
					max_brace = maxf(max_brace, -c.anim.joints["ShinL"].rotation_degrees.x)
			if t < 0.4: return false
			check(max_tilt <= 8.5 and max_brace > 12.0, "defending: braced upright, knees bent, no tipping forward (body %.1f°, knees %.0f°)" % [max_tilt, max_brace])
			var digger: Combatant = figs[3]
			digger.anim.play_sequence(Actor.DIG_PICK)
			max_tilt = 0.0
			step = 4
			t = 0.0
		4:
			var digger: Combatant = figs[3]
			max_tilt = maxf(max_tilt, absf(digger.get_node("Body").rotation_degrees.x))
			max_waist = maxf(max_waist, absf(digger.anim.joints["Chest"].rotation_degrees.x))
			if t < 1.0: return false
			check(max_tilt <= 8.5 and max_waist > 10.0, "a big lean (digging) bends at the waist and knees, not from the feet (body %.1f°, waist %.0f°)" % [max_tilt, max_waist])
			var wyr: Combatant = figs[0]
			var limp := wyr.make_limp() as Ragdoll
			check(limp != null and limp.bodies.size() == 6, "the ragdoll takes torso, head, arms and legs (%d bodies)" % (limp.bodies.size() if limp else 0))
			wyr.unlimp()
			var b: Node3D = wyr.get_node("Body")
			check(b.get_node("Chest").get_node_or_null("Head") != null and b.get_node("Chest").get_node_or_null("ArmL") != null and b.get_node_or_null("LegL") != null, "and gives them back where they were")
			print("FAILS: ", fails)
			quit()
	return false
