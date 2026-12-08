extends SceneTree
# Tamsin carried out (Thiago, 23 Nov): Gritt walks round to her head and
# Vessa to her feet (legs going), they lift her together, then carry her
# out slowly as one, Gritt leading, her between them, and they're gone.
var t := 0.0
var step := 0
var fails := 0
var f: FieldScene
var dec: Mine2Decor
var walked := false
var lifted_together := true
var spans: Array = []
var between := true
var slow := true
var last_mid := Vector3.INF
const R := "res://scenes/field/rooms/"
var limp := true
var walk_phase0 := INF
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	for fl in ["marble_bag", "mine2_puzzle_solved", "hunters_met", "hunters_talked"]:
		FieldState.set_flag(fl)
	FieldScene.start_room = R + "mine2_hunters.tscn"
	FieldScene.start_entry = "from_hall"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func _process(d) -> bool:
	t += d
	if t > 90.0:
		check(false, "timed out at step %d" % step)
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			for c in root.get_children():
				if c is FieldScene: f = c
			if f == null or f.changing or t < 1.5: return false
			dec = f.room.get_node("Decor") as Mine2Decor
			if dec.tamsin == null:
				check(false, "Tamsin's here")
				print("FAILS: ", fails)
				quit()
				return true
			dec._carry_out()
			step = 1
			t = 0.0
		1:
			if t > 0.5 and not has_meta("sh") and is_instance_valid(dec.gritt) and is_instance_valid(dec.vessa):
				set_meta("sh", true)
				check(Actor.is_sheathed(dec.gritt) and Actor.is_sheathed(dec.vessa), "carrying her: Gritt's sword and shield, Vessa's bow, all put away (8 Dec)")
			if not is_instance_valid(dec.tamsin):
				check(walked, "Gritt and Vessa walked to her (legs going), not slid")
				check(lifted_together, "both were at her ends before she left the ground")
				var lo: float = spans.min() if spans.size() else 0.0
				var hi: float = spans.max() if spans.size() else 0.0
				check(spans.size() > 30 and hi - lo < 0.05, "carried as one: the gap between them held (%.2f-%.2f)" % [lo, hi])
				check(between, "Tamsin between them, carried at waist height")
				check(slow, "a slow walk out")
				check(not dec._carrying, "and gone")
				check(limp, "carried, her legs don't walk (Thiago, 5 Dec)")
				print("FAILS: ", fails)
				quit()
				return true
			var g := dec.gritt
			var v := dec.vessa
			var ts := dec.tamsin
			if ts.position.y < 0.3:
				if g.anim.speed_override > 0.5 or v.anim.speed_override > 0.5:
					walked = true
			elif ts.position.y < 0.7:
				var feet := Vector3(ts.position.x, 0, ts.position.z)
				if Vector2(g.position.x - feet.x, g.position.z - feet.z - Mine2Decor.TAMSIN_LONG - Mine2Decor.CARRY_GAP).length() > 0.1:
					lifted_together = false
			if ts.position.y > 0.3 and ts.anim and ts.anim.speed_override != 0.0:
				limp = false
			if ts.position.y > 0.3 and ts.anim and ts.anim._walk_phase != walk_phase0 and walk_phase0 != INF:
				limp = false
			if ts.position.y > 0.3 and walk_phase0 == INF and ts.anim:
				walk_phase0 = ts.anim._walk_phase
			elif ts.position.y > Mine2Decor.CARRY_Y - 0.01:
				var mid := (g.position + v.position) / 2.0
				spans.append(Vector2(g.position.x - v.position.x, g.position.z - v.position.z).length())
				var centre := ts.global_position + ts.global_basis.y.normalized() * Mine2Decor.TAMSIN_LONG / 2.0
				if Vector2(centre.x - mid.x, centre.z - mid.z).length() > 0.1:
					between = false
				if last_mid != Vector3.INF and mid.distance_to(last_mid) / maxf(d, 0.001) > 1.2:
					slow = false
				last_mid = mid
	return false
