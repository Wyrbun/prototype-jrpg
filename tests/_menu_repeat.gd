extends SceneTree
# Holding a direction in a menu keeps the cursor going (Thiago, 6 Dec):
# after a short hold it repeats, a little faster the longer it's held, and
# stops on release. Only in menus: walking in the field never repeats.
# The Command List shows Wyr's own heal on Wyr and items on the one using
# them, with nobody standing by (Light Heal and the Potion showed on
# Albert).
var f: FieldScene
var m: FieldMenu
var t := 0.0
var step := 0
var fails := 0
var rep: MenuRepeat
var start_index := 0
var sent0 := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func next():
	step += 1
	t = 0.0

func _initialize():
	PrologueSave.folder = "user://test_rep_"
	FieldScene.fights_on = false
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	FieldScene.start_room = "res://scenes/field/rooms/mine_cave.tscn"
	FieldScene.start_entry = "from_tunnel"
	FieldScene.start_party = FieldScene.PROLOGUE_PARTY
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)

func _process(d):
	t += d
	match step:
		0:
			if t < 0.8: return false
			rep = MenuRepeat._node
			check(rep != null and is_instance_valid(rep), "a menu sets up the repeat (one node)")
			# In the field, not in a menu: holding a direction never repeats.
			sent0 = rep.sent
			Input.action_press("move_back")
			next()
		1:
			if t < 1.2: return false
			Input.action_release("move_back")
			check(rep.sent == sent0, "walking in the field: no repeats")
			m = f.find_children("*", "FieldMenu", true, false)[0]
			m.open()
			start_index = m.index
			Input.action_press("move_back")
			next()
		2:
			if t < 0.25: return false
			if t < 0.3:
				check(m.index == start_index, "a short hold: nothing yet (one press is one step)")
				return false
			if t < 1.3: return false
			var moved := (m.index - start_index + FieldMenu.ITEMS.size()) % FieldMenu.ITEMS.size()
			check(rep.sent >= 6 and moved >= 1, "held about a second in the menu: the cursor keeps going down (%d repeats)" % rep.sent)
			Input.action_release("move_back")
			sent0 = rep.sent
			next()
		3:
			if t < 0.6: return false
			check(rep.sent == sent0, "released: it stops")
			check(not Input.is_action_pressed("move_back"), "and nothing's left held down")
			# The Command List's preview.
			m.choose("Arts")
			next()
		4:
			if t < 0.3: return false
			var cl: CommandList = m.command_list
			var find := func(n: String) -> int:
				for k in cl.rows.size():
					if cl.rows[k].has("move") and cl.rows[k]["move"]["name"] == n:
						return k
				return -1
			cl.index = find.call("Light Heal")
			cl._play_selected()
			check(not cl._ally.visible, "Light Heal (Wyr's own): nobody else standing by in the preview")
			cl.index = find.call("Potion")
			cl._play_selected()
			check(not cl._ally.visible, "a Potion: shown on Wyr, nobody standing by")
			cl.close()
			m.close()
			print("FAILS: %d" % fails)
			quit()
	return false
