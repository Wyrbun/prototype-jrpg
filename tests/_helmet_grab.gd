extends SceneTree
# The helmet off (Thiago, 30 Nov): Wyr's hand grips the helmet's side (no
# reaching from a distance), lifts it clear off the head, holds it, tosses
# it; it lands where it was thrown; the arm's back down after, the sword out.
var fails := 0
var w: Combatant
var t := 0.0
var started := false
var grab_gap := -1.0
var top := -1.0
var head0 := Vector3.ZERO
var land := Vector3.ZERO
var done := false
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	w = Actor.make(world, "res://scenes/characters/knight.tscn", Vector3.ZERO, 0.0)
	WyrGear.break_gear.call_deferred(w)
func _process(d):
	t += d
	if t < 0.5: return false
	if not started:
		started = true
		head0 = WyrGear.helm_point(w)
		land = HelmetOff.toss_spot(w)
		_play()
		return false
	var helm := w.get_parent().find_child("WyrHelmet", true, false) as Node3D
	if helm and helm.get_parent() and helm.get_parent().name == "HelmGrip":
		if grab_gap < 0.0:
			var side := head0 + w.global_basis.x * 0.17 + Vector3(0, 0.04, 0)
			grab_gap = (helm.get_parent() as Node3D).global_position.distance_to(side)
		top = maxf(top, helm.global_position.y - head0.y)
	if done:
		check(grab_gap >= 0.0 and grab_gap < 0.08, "the hand grips the helmet's side (%.2f m off)" % grab_gap)
		check(top > 0.2, "lifted clear off the head (%.2f m up)" % top)
		var lying := w.get_parent().find_child("WyrHelmet", true, false) as Node3D
		check(lying and lying.get_parent() == w.get_parent() and Vector2(lying.global_position.x - land.x, lying.global_position.z - land.z).length() < 0.05, "tossed: lying where it was thrown")
		check(not w.anim.extra.has("ArmR") and not w.anim.extra.has("ForearmR"), "the arm back down after (nothing left held)")
		check(w.find_child("WeapR", true, false).get_parent() != w.get_node("Body"), "the sword out")
		print("FAILS: ", fails)
		quit()
	return false
func _play() -> void:
	await HelmetOff.play(w, land, w.get_parent())
	done = true
