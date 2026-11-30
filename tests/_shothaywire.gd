extends SceneTree
# Stage 7: SHOT_landing.png, SHOT_dare.png, SHOT_part1.png, SHOT_thrown.png,
# SHOT_vision.png, SHOT_goddess.png; with PART2=1: SHOT_part2.png,
# SHOT_bracer.png, SHOT_after.png. SKIPLAND=1: straight into the fight.
var t := 0.0
var f: FieldScene
var b: BattleArena
var dir: FieldFightDirector
var hold := 0.0
var saved := {}
var bt := 0.0
var mark := -1.0
const R := "res://scenes/field/rooms/"
func _initialize():
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldState.keep_party(1)
	for n in ["marble_bag", "compound_broke_in", "compound_fell"]:
		FieldState.set_flag(n)
	if OS.get_environment("PART2") != "":
		FieldState.set_flag("aurora")  # (straight to the second part)
	FieldScene.start_room = R + "compound_lower.tscn"
	FieldScene.start_entry = "from_fall"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	change_scene_to_file(FieldScene.SCENE)
func save(n: String) -> void:
	if saved.has(n): return
	saved[n] = true
	root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_environment("SHOT"), n])
	print("saved ", n)
func talk(ui: CutsceneUI, d: float, shots: Dictionary) -> void:
	if ui.typing:
		ui.advance()
	if not ui.options.is_empty():
		hold += d
		if hold > 0.6:
			save("choice")
			hold = 0.0
			ui.pick(0)
		return
	if ui.waiting:
		for k in shots:
			if ui.text.contains(k):
				save(shots[k])
		hold += d
		if hold > 0.7:
			hold = 0.0
			ui.advance()
func _process(d):
	t += d
	if t > 150.0:
		print("timeout"); quit(); return true
	if b == null:
		for c in root.get_children():
			if c is FieldScene and c != f:
				f = c
				if not saved.has("_landed"):
					saved["_landed"] = true
					if OS.get_environment("SKIPLAND") != "":
						FieldState.set_flag("helmet_off")
						var dec = f.room.get_node("Decor")
						f.call_deferred("start_set_fight", dec.haywire_fight(), CompoundDecor.HAYWIRE_OPTS)
					else:
						f.room.get_node("Decor").call_deferred("landing", f)
			if c is BattleArena: b = c
	if f and is_instance_valid(f) and f.room:
		var helm := f.find_child("WyrHelmet", true, false) as Node3D
		if helm and not FieldState.flag("helmet_off") and not FieldState.flag("won_haywire"):
			if not has_meta("h0"): set_meta("h0", t)
			if t > float(get_meta("h0")) + 0.3: save("helm_hand")
			if t > float(get_meta("h0")) + 1.6: save("helm_lift")
			if t > float(get_meta("h0")) + 3.3: save("helm_held")
			if t > float(get_meta("h0")) + 4.0: save("helm_toss")
			if t > float(get_meta("h0")) + 4.6: save("helm_drop")
	if f and is_instance_valid(f):
		talk(f.talk_ui, d, {"My arm": "landing", "Come at me": "dare", "Is it... done": "after"})
		if saved.has("after") and not f.in_scene:
			quit(); return true
	if b and is_instance_valid(b):
		bt += d
		dir = b.field_director
		if dir == null: return false
		var wyr: Combatant = b.party[0]
		if dir.haywire_part == 1 and not dir.haywire_turning:
			if bt > 1.0 and bt < 9.0:
				b.camera_min_distance = 3.0
				b.camera_distance = 4.0
				b._cam_pitch = 18.0
			if bt > 2.0 and bt < 5.0:
				Input.action_press("move_left")
				if bt > 3.0: save("limp1")
				if bt > 3.25: save("limp2")
				if bt > 3.5: save("limp3")
			elif bt >= 5.0 and not saved.has("_k"):
				saved["_k"] = true
				Input.action_release("move_left")
				wyr.set_meta("knocked", 0.05)
			if bt > 5.6: save("struggle1")
			if bt > 6.6: save("struggle2")
			if bt > 7.4: save("struggle3")
			if bt > 8.0 and not saved.has("part1"):
				save("part1")
				wyr.hp = wyr.hp_floor + 2
		if dir.haywire_turning and dir.vision == null and mark < 0.0:
			mark = bt
		if mark > 0.0 and bt > mark + 0.62:
			save("grab_reach")
		if mark > 0.0 and bt > mark + 1.05:
			save("grab")
		if mark > 0.0 and bt > mark + 1.5:
			save("grab_shake")
		if mark > 0.0 and bt > mark + 2.15:
			save("grab_throw")
		if mark > 0.0 and bt > mark + 3.1:
			save("thrown")
		if dir.vision and is_instance_valid(dir.vision):
			talk(dir.vision.ui, d, {"still fight": "vision", "goddess": "goddess"})
		if dir.haywire_part == 2 and not dir.haywire_turning:
			if not has_meta("p2"):
				set_meta("p2", bt)
			var p2: float = get_meta("p2")
			if bt > p2 + 4.0:
				save("part2")
			if bt > p2 + 4.5 and not saved.has("bracer"):
				b.tutorial_pause = true
				b._cam_pitch = 10.0
				b.camera_distance = 2.2
				dir.guard_flash()
			if bt > p2 + 5.6:
				save("bracer")
				for x in b.enemies:
					x.take_damage(x.max_hp * 3, false)
				b.tutorial_pause = false
				b._check_party()
				b._check_enemies()
			if dir._panel != null and bt > p2 + 8.0:
				dir._panel.close()
				b = null
	return false
