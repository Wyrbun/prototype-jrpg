extends SceneTree
# The opening cutscene (Prologue): seven shots narrated by an older Wyr,
# then the bus scene (Albert, Merlowe, the Yes/No answer, the camp coming
# into view, the Captain's orders); lines type out with blips and wait for
# Confirm (Confirm while typing shows the rest); the field then opens in
# the Outskirts. Also: voices made in code, the bus soldiers in the
# Kingdom's red, names shown once introduced, *highlights*, the No branch.
var t := 0.0
var step := 0
var fails := 0
var c: IntroCutscene
var shots_seen := {}
var lines_seen := 0
var was_waiting := false
var bus_checked := false
var narrated := 0
var speakers: Array = []
var asked := false
var hl_seen := false
var camp_checked := false
var exit_checked := false
var safe_checked := false
var front_checked := false
var stop_checked := false
var came_checked := false
var door_used := 0
var door_seen := {}
func check(ok, l):
	print(("OK   " if ok else "FAIL ") + l)
	if not ok: fails += 1
func _initialize():
	IntroCutscene.start_at = 1
	IntroCutscene.start(self)
func find(type) -> Node:
	for n in root.get_children():
		if is_instance_of(n, type): return n
	return null
func finish_run() -> bool:
	if find(FieldScene) == null:
		return false
	check(narrated == 7, "all seven narrated lines shown (%d)" % narrated)
	check(shots_seen.size() == 10, "ten shots: %s" % [shots_seen.values()])
	check(shots_seen.get(5) == "Armies" and shots_seen.get(6) == "Elevator" and shots_seen.get(7) == "Highway"
			and shots_seen.get(8) == "BusInside" and shots_seen.get(9) == "CampArrival" and shots_seen.get(10) == "BusInside", "in the script's order")
	check(asked, "Wyr was asked whether they'd been briefed")
	check(exit_checked and front_checked and stop_checked and came_checked, "saw the Captain at the front, the others get off, Wait, and him coming down")
	check(door_seen.size() >= 12, "they get off by the door in the middle (%d seen at it)" % door_seen.size())
	var expect := IntroCutscene.BUS.size() + IntroCutscene.BRIEFED_NO.size() + IntroCutscene.BUS_AFTER.size() + IntroCutscene.ORDERS.size()
	check(lines_seen - narrated == expect, "every bus line shown, the No branch's (%d of %d)" % [lines_seen - narrated, expect])
	check(speakers.slice(0, 6) == ["Arcanist", "Physician", "Arcanist", "Physician", "Arcanist", "Knight"], "nameless until they introduce themselves: %s" % [speakers.slice(0, 6)])
	check(speakers.has("Albert") and speakers.has("Merlowe") and speakers.has("Captain") and speakers.count("Arcanist") == 3, "then named: Albert, Merlowe, the Captain")
	check(hl_seen, "the Captain's key phrases are highlighted (and the asterisks hidden)")
	check(not OutskirtsDecor.arrival, "the camp is back to its settled self")
	step = 3
	t = 0.0
	return false
func _process(d) -> bool:
	t += d
	if t > 200.0:
		check(false, "timed out at step %d (shot %d)" % [step, c.shot if c else -1])
		print("FAILS: ", fails)
		quit()
		return true
	match step:
		0:
			c = find(IntroCutscene)
			if c == null: return false
			check(IntroCutscene.LINES.size() == 7, "seven narrated lines")
			check(IntroCutscene.LINES[5].contains("Treasure Hunters") and not IntroCutscene.LINES[5].contains("Bounty"), "Treasure Hunters, not Bounty Hunters")
			var all := " ".join(IntroCutscene.LINES)
			check(all.contains("civilization that ruled") and all.contains("glean") and not all.contains("gleam") and all.contains("Wars have risen") and all.contains("Those ruins were"), "the wording fixes are in")
			var a := Voice.blip("older_wyr")
			var b := Voice.blip("wyr")
			check(a != null and a.data.size() > 1000 and a.data != b.data, "voice blips are made in code, the older Wyr's own")
			check(FieldState.party.size() == 3 and FieldState.party[0].ends_with("knight.tscn"), "New Game set up the Prologue's party")
			step = 1
		1:
			if not c.ui.typing: return false
			check(c.shot == 1 and c.current_set.name == "CityLights", "shot 1: the world from above")
			check(int(c.current_set.get_meta("lights")) > 1000, "many city lights (%d)" % int(c.current_set.get_meta("lights")))
			check(c.ui.voice == "older_wyr", "narrated by the older Wyr")
			c.ui.advance()
			check(c.ui.waiting and c.ui.shown == c.ui.text.length(), "Confirm while typing shows the whole line")
			step = 2
		2:
			# Play it through, pressing Confirm on every line.
			if not is_instance_valid(c) or not c.is_inside_tree():
				return finish_run()
			shots_seen[c.shot] = c.current_set.name if c.current_set else ""
			if c.shot == 8 and not bus_checked and c.current_set and c.current_set.name == "BusInside" and t > 0.0:
				var s := c.current_set
				var albert := s.get_node_or_null("Albert") as Combatant
				var merlowe := s.get_node_or_null("Merlowe") as Combatant
				check(s.get_node_or_null("Wyr") != null and albert != null and merlowe != null, "shot 8: Wyr, Albert and Merlowe at the back of the bus")
				check(albert and albert.get_meta("look", {}).get("species") == "fox" and merlowe.get_meta("look", {}).get("species") == "cat", "Albert's a fox, Merlowe a cat")
				var cap := s.get_node_or_null("Captain") as Combatant
				check(cap and cap.get_meta("look", {}).get("species") == "dog" and cap.get_meta("look", {}).get("rank") == "captain" and not cap.visible, "the Captain (a golden retriever) waits out of sight")
				var red := 0
				for k in s.get_meta("extras"):
					if (k as Combatant).get_meta("look", {}).get("cloth") == Npc.KINGDOM_BLUE and k.get_meta("look", {}).get("outfit") == "armor":
						red += 1
				check(red >= 7, "the other soldiers wear blue armour, like Wyr (%d)" % red)
				var seated := 0
				var standing := 0
				var in_aisle := 0
				for k in s.get_meta("extras"):
					if (k as Combatant).has_meta("seated"):
						seated += 1
					elif (k as Combatant).anim and (k as Combatant).anim.extra.has("ArmR"):
						standing += 1
					if absf((k as Node3D).position.x + 0.08) < 0.45:
						in_aisle += 1
				check(seated >= 8 and standing >= 3, "some soldiers seated (%d), some standing at the poles (%d)" % [seated, standing])
				check(in_aisle == 0, "the aisle is clear for the Captain")
				check(albert.get_meta("look").get("cloth") == Npc.KINGDOM_BLUE and cap.get_meta("look").get("cloth") == Npc.KINGDOM_RED, "Albert and Merlowe in blue; red is the Captain's (an officer)")
				bus_checked = true
			if c.shot == 10 and not safe_checked and c.current_set and c.ui.text.begins_with("As for you") and c.ui.waiting:
				var cap := c.current_set.get_node("Captain") as Node3D
				var w := c.current_set.get_node("Wyr") as Node3D
				var fwd := -cap.global_transform.basis.z
				var to := (w.global_position - cap.global_position)
				to.y = 0
				check(fwd.dot(to.normalized()) > 0.95, "\"As for you...\": the Captain turns to Wyr (%.2f)" % fwd.dot(to.normalized()))
				safe_checked = true
			if c.shot == 10 and not front_checked and c.current_set and c.ui.text.begins_with("Listen up"):
				var cap := c.current_set.get_node("Captain") as Node3D
				check(cap.visible and cap.position.z < -4.0, "the Captain calls everyone out from the front (z %.1f)" % cap.position.z)
				front_checked = true
			if c.shot == 10 and exit_checked and not stop_checked and c.ui.text == "Wait.":
				var cap := c.current_set.get_node("Captain") as Node3D
				var w := c.current_set.get_node("Wyr") as Node3D
				check(cap.position.z < -4.0 and w.position.z < 3.55, "the three start to go; the Captain, still at the front, says Wait")
				stop_checked = true
			if c.shot == 10 and stop_checked and not came_checked and c.ui.text.begins_with("You three"):
				var cap := c.current_set.get_node("Captain") as Node3D
				check(cap.position.z > 1.5, "then he walks down to them (z %.1f)" % cap.position.z)
				came_checked = true
			if c.shot == 10 and not exit_checked and c.current_set and c.ui.text == "Wait.":
				var still := 0
				for k in c.current_set.get_meta("extras"):
					if (k as Combatant).visible or (k as Combatant).has_meta("seated"):
						still += 1
				check(still == 0, "the others stood up and got off before the Captain's orders (%d left)" % still)
				exit_checked = true
			if c.shot == 9 and not camp_checked and c.current_set and c.current_set.name == "CampArrival":
				var decor := c.current_set.get_node_or_null("Decor") as OutskirtsDecor
				check(OutskirtsDecor.arrival and decor and decor.pullers.size() == 4 and c.current_set.get_node_or_null("Bus") != null, "outside: the bus rolls in, the barracks still being hauled")
				camp_checked = true
			if c.shot == 10 and c.current_set and c.current_set.has_meta("extras"):
				for k in c.current_set.get_meta("extras"):
					if is_instance_valid(k) and (k as Node3D).position.x < -1.0 and absf((k as Node3D).position.z - IntroSets.DOOR_Z) < 0.4 and not door_seen.has(k):
						door_seen[k] = true
			if c.ui.options.size() > 0 and not asked:
				asked = true
				check(Array(c.ui.options) == ["Yes.", "No."], "the answer is Yes or No")
				c.ui.pick(1)
			if c.ui.waiting and not was_waiting:
				lines_seen += 1
				if c.ui.voice == "older_wyr":
					narrated += 1
				else:
					speakers.append(c.ui.speaker)
				if c.ui.text.contains("non-lethal") and not c.ui.text.contains("*") and c.ui._hl.count(1) >= "non-lethal".length():
					hl_seen = true
			was_waiting = c.ui.waiting
			if c.ui.waiting:
				c.ui.advance()
		3:
			if t < 0.5: return false
			var field: FieldScene = find(FieldScene)
			check(field.room != null and field.room.name == "Outskirts", "then the field opens in the Outskirts camp")
			check(field.party.size() == 3 and field.party[1].figure.get_meta("look", {}).get("species") == "fox", "with Albert and Merlowe in their own looks")
			check(FieldState.respawn_room == FieldScene.OUTSKIRTS, "the camp is where they come back to")
			print("FAILS: ", fails)
			quit()
			return true
	return false
