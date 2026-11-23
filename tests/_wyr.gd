extends SceneTree
# Wyr's figure follows Thiago's reference sheet: grey-beige fur, cream ears
# and muzzle, brown eyes, a ponytail
# (moving with the head) and a tail with the pink scar where it joins, in
# the same simple style as everyone (one block per eye). Other rabbits (NPCs) keep plain ears and black eyes.
var fails := 0
var t := 0.0
var wyr: Combatant
var bunny: Combatant
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1
func _initialize():
	var world := Node3D.new()
	root.add_child(world)
	wyr = Actor.make(world, "res://scenes/characters/knight.tscn", Vector3.ZERO, 0.0)
	bunny = Npc.make(world, {"species": "rabbit"}, Vector3(2, 0, 0), 0.0)
func colours(n: Node) -> Array:
	var out := []
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		out.append((mi as MeshInstance3D).material_override)
	return out
func has(n: Node, c: Color) -> bool:
	return colours(n).has(Figure.material(c))
func _process(d):
	t += d
	if t < 0.3: return false
	var body := wyr.get_node("Body")
	var head := body.find_child("Head", true, false)
	var tail := body.find_child("Tail", true, false)
	check(head != null and tail != null, "Wyr has a head and a tail joint")
	check(has(head, Figure.WYR_FUR) and has(head, Figure.WYR_LIGHT), "grey-beige fur, cream muzzle and ears")
	check(colours(head).count(Figure.material(Figure.WYR_EYE)) == 2, "brown eyes, one block each like everyone's")
	check(has(head, Figure.WYR_HAIR) and has(head, Figure.WYR_TIE), "hair, and the ponytail's tie, move with the head")
	check(has(tail, Figure.WYR_FUR) and has(tail, Figure.WYR_SCAR), "a tail with the pink scar where it joins")
	var bhead := bunny.get_node("Body").find_child("Head", true, false)
	check(bhead and not has(bhead, Figure.WYR_EYE) and not has(bhead, Figure.WYR_HAIR), "other rabbits don't get Wyr's face")
	check(Actor.KNIGHT_FUR == Figure.WYR_FUR, "cutscene recolours know Wyr's fur")
	print("FAILS: ", fails)
	quit()
	return true
