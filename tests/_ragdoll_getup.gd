extends SceneTree
# Knocked down and back up (Thiago, 29 Nov: the limbs came apart while
# getting up, then snapped back together). With the head and arms on the
# Chest (the waist), the get-up aimed them at the Chest still lying on the
# floor. Now every part stays on the torso through the fall and the get-up,
# and nothing jumps when the rig hands the parts back.
var fails := 0
var figs: Array = []
var rigs: Array = []
var offs: Array = []
var fall := []
var blend := []
var t := 0.0
var phase := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1

func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	var i := 0
	for cls in ["knight", "archer", "mage", "assassin", "cleric", "monk"]:
		figs.append(Actor.make(world, "res://scenes/characters/%s.tscn" % cls, Vector3(i * 3.0, 0, 0), 0.0))
		fall.append(0.0)
		blend.append(0.0)
		i += 1

func _torso_part(rig: Ragdoll) -> Node3D:
	return rig.torso.get_child(rig.torso.get_child_count() - 1)

func _part(rb: RigidBody3D) -> Node3D:
	return rb.get_child(rb.get_child_count() - 1)

## How far any limb has come off the spot it had on the torso.
func _drift(k: int) -> float:
	var rig: Ragdoll = rigs[k]
	var inv := _torso_part(rig).global_transform.affine_inverse()
	var m := 0.0
	for rb in rig.bodies:
		if rb != rig.torso:
			m = maxf(m, (inv * _part(rb).global_position).distance_to(offs[k][rb]))
	return m

func _process(d):
	t += d
	match phase:
		0:
			if t < 0.5: return false
			for k in figs.size():
				var rig := (figs[k] as Combatant).make_limp() as Ragdoll
				rigs.append(rig)
				var inv := _torso_part(rig).global_transform.affine_inverse()
				var o := {}
				for rb in rig.bodies:
					if rb != rig.torso: o[rb] = inv * _part(rb).global_position
				offs.append(o)
				rig.launch(Vector3(0, 3, 3), Vector3(4, k, 0))
			phase = 1
			t = 0.0
		1:
			for k in figs.size(): fall[k] = maxf(fall[k], _drift(k))
			if t < 1.5: return false
			for rig in rigs: (rig as Ragdoll).blend_to_stand(0.4)
			phase = 2
			t = 0.0
		2:
			for k in figs.size(): blend[k] = maxf(blend[k], _drift(k))
			if t < 0.5: return false
			var worst_fall: float = fall.max()
			var worst_blend: float = blend.max()
			check(worst_fall < 0.12, "falling: every limb stays on the torso (joints stretch a little; the old bug was metres) (worst %.2f m)" % worst_fall)
			check(worst_blend < 0.04, "getting up: every limb stays on the torso (worst %.2f m)" % worst_blend)
			# Handing the parts back: nothing jumps.
			var jump := 0.0
			for k in figs.size():
				var rig: Ragdoll = rigs[k]
				var before := {}
				for rb in rig.bodies: before[_part(rb)] = _part(rb).global_position
				(figs[k] as Combatant).unlimp()
				for p in before: jump = maxf(jump, (p as Node3D).global_position.distance_to(before[p]))
			check(jump < 0.02, "back on their feet: no part jumps into place (worst %.2f m)" % jump)
			print("FAILS: ", fails)
			quit()
	return false
