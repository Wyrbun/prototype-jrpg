class_name DebriefSets
## Sets for the Captain's debriefing (Thiago, 8 Dec; the script is
## claude/prologue-debriefing-script.md in the project): the inside of the
## Captain's fuselage, built away from the camp, and the small re-staged
## moments shown in the memory panels.
##
## The fuselage outside (OutskirtsDecor._barracks) is a ten-sided tube,
## 1.6 m round, 7.5 m long, lying on the ground. Inside, it's the same
## tube made roomier (bigger on the inside, as sets are; Thiago, 8 Dec: room
## for the Captain to come and go behind his table): a deck laid across it, the door on the camp's side (-x) in the
## middle, the broken end (+z) closed with the blue tarp.

## Where the inside is built: well away from the camp, at ground level (no
## terrain over it for shadows; the sky only through the windows).
const INSIDE_AT := Vector3(300, 0, 0)
const RADIUS := 2.15
const AXIS_Y := 2.05
const LENGTH := 9.5
## The deck's height (characters stand on it).
const DECK := 0.5
## Half the deck's width, where it meets the hull.
const DECK_HALF := 1.5
## The door, on the -x side, centred along the tube (as outside).
const DOOR_Z := 0.3
## Where the two stand: the Captain behind the map table, Wyr in front.
const CAPTAIN_AT := Vector3(0.15, DECK, -2.4)
const WYR_AT := Vector3(0.0, DECK, 0.35)
const TABLE_AT := Vector3(0.15, DECK, -1.2)
## Where Wyr sets the core down, on the table's near edge.
const CORE_SPOT := Vector3(-0.05, DECK + 0.9, -0.95)

const HULL := Color(0.5, 0.52, 0.47)
## The door, open: swung out through the frame (outside, out of sight).
const DOOR_OPEN_DEG := -100.0
const RIB := Color(0.34, 0.35, 0.33)
const WOOD := Color(0.42, 0.31, 0.19)
## The tarp over the broken end, seen from inside: a muted slate blue.
const TARP := Color(0.24, 0.3, 0.4)


## The inside of the Captain's fuselage, with the Captain in it (named
## "Captain"). Add it under the room; it places itself at INSIDE_AT.
static func fuselage_inside(parent: Node3D) -> Node3D:
	var root := Props.node(parent, INSIDE_AT, 0)
	root.name = "FuselageInside"
	# The hull: ten flat panels round the axis, as outside.
	var side := 2.0 * RADIUS * sin(PI / 10.0) + 0.04
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		var at := Vector3(sin(a) * (RADIUS - 0.03), AXIS_Y + cos(a) * (RADIUS - 0.03), 0)
		Props.box(root, Vector3(side, 0.06, LENGTH), at, HULL.darkened(0.06 * (k % 2)), Vector3(0, 0, -rad_to_deg(a)))
	# Ribs: darker rings every so often.
	for z in [-4.0, -2.6, -0.9, 1.4, 3.0]:
		for k in 10:
			var a := TAU * (k + 0.5) / 10.0
			var at := Vector3(sin(a) * (RADIUS - 0.08), AXIS_Y + cos(a) * (RADIUS - 0.08), z)
			Props.box(root, Vector3(side, 0.08, 0.1), at, RIB, Vector3(0, 0, -rad_to_deg(a)))
	# The deck, and the closed front end (the plane's nose, plated over).
	Props.box(root, Vector3(DECK_HALF * 2.0, 0.08, LENGTH), Vector3(0, DECK - 0.04, 0), Color(0.3, 0.26, 0.2))
	for k in 7:
		Props.box(root, Vector3(DECK_HALF * 2.0, 0.01, 0.03), Vector3(0, DECK + 0.005, -4.2 + k * 1.4), Color(0.24, 0.2, 0.16))
	Props.cyl(root, RADIUS, RADIUS, 0.08, Vector3(0, AXIS_Y, -LENGTH / 2.0), RIB.darkened(0.2), Vector3(90, 0, 0), 10)
	# The broken end: the blue tarp, daylight showing round its edges.
	Props.cyl(root, RADIUS - 0.02, RADIUS - 0.02, 0.04, Vector3(0, AXIS_Y, LENGTH / 2.0), TARP, Vector3(90, 0, 0), 10)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		Props.glow(root, Vector3(side * 0.9, 0.03, 0.03), Vector3(sin(a) * (RADIUS - 0.1), AXIS_Y + cos(a) * (RADIUS - 0.1), LENGTH / 2.0 - 0.05),
				Color(0.62, 0.64, 0.6))
	# Windows down both sides, as outside (none over the door).
	for s: float in [-1.0, 1.0]:
		for k in 6:
			var z := -3.5 + k * 1.4
			if s < 0.0 and absf(z - DOOR_Z) < 0.75:
				continue
			var a: float = deg_to_rad(62.0) * s
			Props.glow(root, Vector3(0.03, 0.34, 0.38), Vector3(sin(a) * (RADIUS - 0.07), AXIS_Y + cos(a) * (RADIUS - 0.07) - 0.05, z),
					Color(0.6, 0.63, 0.62)).rotation_degrees = Vector3(0, 0, -rad_to_deg(a) + 90.0 * s)
	# The door: daylight in a frame.
	Props.glow(root, Vector3(0.04, 1.9, 0.95), Vector3(-DECK_HALF - 0.02, DECK + 0.95, DOOR_Z), Color(0.74, 0.76, 0.72))
	for dz in [-0.52, 0.52]:
		Props.box(root, Vector3(0.1, 1.95, 0.08), Vector3(-DECK_HALF + 0.01, DECK + 0.97, DOOR_Z + dz), RIB.darkened(0.3))
	Props.box(root, Vector3(0.1, 0.08, 1.12), Vector3(-DECK_HALF + 0.01, DECK + 1.94, DOOR_Z), RIB.darkened(0.3))
	# The door itself, hinged at the frame's back edge: open (swung out of
	# sight) until Wyr shuts it (Thiago, 8 Dec: "Close the door.").
	var hinge := Props.node(root, Vector3(-DECK_HALF + 0.03, DECK, DOOR_Z - 0.5))
	hinge.name = "Door"
	Props.box(hinge, Vector3(0.06, 1.9, 1.0), Vector3(0, 0.95, 0.5), HULL.darkened(0.1))
	Props.box(hinge, Vector3(0.07, 0.08, 0.9), Vector3(0, 1.4, 0.5), RIB)
	Props.box(hinge, Vector3(0.08, 0.05, 0.14), Vector3(0.05, 1.0, 0.85), Props.STEEL)
	hinge.rotation_degrees.y = DOOR_OPEN_DEG
	_table(root)
	_crates(root)
	_cot(root)
	# The lamp over the table, warm; a cooler fill from the windows.
	var lamp_at := TABLE_AT + Vector3(0.0, 2.35, 0.25)
	Props.cyl(root, 0.012, 0.012, 0.3, lamp_at + Vector3(0, 0.17, 0), Props.STEEL, Vector3.ZERO, 4)
	Props.cyl(root, 0.05, 0.16, 0.14, lamp_at, Color(0.3, 0.3, 0.28), Vector3.ZERO, 8)
	Props.glow(root, Vector3(0.12, 0.06, 0.12), lamp_at + Vector3(0, -0.08, 0), Color(1.0, 0.82, 0.55))
	Props.light(root, lamp_at + Vector3(0, -0.2, 0), Color(1.0, 0.8, 0.55), 1.9, 6.5)
	Props.light(root, Vector3(0, AXIS_Y + 0.6, 2.4), Color(0.75, 0.8, 0.9), 0.5, 7.0)
	Props.light(root, Vector3(0, AXIS_Y + 0.4, -3.8), Color(0.75, 0.8, 0.9), 0.35, 5.0)
	# The Captain, behind his table.
	var captain := Npc.make(root, Cast.CAPTAIN, CAPTAIN_AT, PI)
	captain.name = "Captain"
	return root


## The map table: a plank top on trestles, a map pinned flat, a few
## papers, a cup.
static func _table(root: Node3D) -> void:
	var top := TABLE_AT + Vector3(0, 0.82, 0)
	Props.box(root, Vector3(1.5, 0.06, 0.9), top, WOOD)
	for x in [-0.6, 0.6]:
		Props.box(root, Vector3(0.07, 0.8, 0.75), TABLE_AT + Vector3(x, 0.4, 0), WOOD.darkened(0.25))
	# The map: pale paper, a coastline and a road in darker ink, Geldast a
	# dot.
	Props.box(root, Vector3(1.1, 0.01, 0.62), top + Vector3(0, 0.035, 0), Color(0.78, 0.72, 0.58))
	Props.box(root, Vector3(0.7, 0.012, 0.015), top + Vector3(-0.05, 0.04, -0.12), Color(0.4, 0.34, 0.26), Vector3(0, 18, 0))
	Props.box(root, Vector3(0.5, 0.012, 0.012), top + Vector3(0.12, 0.04, 0.1), Color(0.5, 0.3, 0.22), Vector3(0, -30, 0))
	Props.box(root, Vector3(0.05, 0.014, 0.05), top + Vector3(0.32, 0.042, -0.04), Color(0.55, 0.18, 0.16))
	for p in [Vector3(-0.48, 0, -0.22), Vector3(0.48, 0, 0.22), Vector3(-0.48, 0, 0.22)]:
		Props.cyl(root, 0.012, 0.012, 0.02, top + p + Vector3(0, 0.045, 0), Props.STEEL, Vector3.ZERO, 4)
	Props.box(root, Vector3(0.22, 0.01, 0.3), top + Vector3(0.62, 0.035, -0.22), Color(0.84, 0.8, 0.7), Vector3(0, 12, 0))
	Props.box(root, Vector3(0.22, 0.01, 0.3), top + Vector3(0.6, 0.042, -0.2), Color(0.8, 0.76, 0.66), Vector3(0, -6, 0))
	Props.cyl(root, 0.04, 0.035, 0.09, top + Vector3(-0.6, 0.075, 0.28), Color(0.45, 0.47, 0.5), Vector3.ZERO, 8)


## Crates and a footlocker stacked at the closed end.
static func _crates(root: Node3D) -> void:
	var end := Vector3(0, DECK, -4.1)
	Props.box(root, Vector3(0.7, 0.6, 0.6), end + Vector3(-0.55, 0.3, 0), WOOD.darkened(0.05), Vector3(0, 6, 0))
	Props.box(root, Vector3(0.6, 0.5, 0.55), end + Vector3(-0.5, 0.85, 0.02), WOOD.lightened(0.04), Vector3(0, -10, 0))
	Props.box(root, Vector3(0.8, 0.45, 0.5), end + Vector3(0.5, 0.225, 0.05), Color(0.3, 0.36, 0.46))
	Props.box(root, Vector3(0.82, 0.05, 0.52), end + Vector3(0.5, 0.47, 0.05), Color(0.6, 0.52, 0.3))
	Props.cyl(root, 0.22, 0.22, 0.7, end + Vector3(0.55, 0.82, -0.05), Color(0.38, 0.3, 0.2), Vector3(0, 0, 90), 8)


## The Captain's cot along the +x side, near the tarp end: a frame, a grey
## blanket, a rolled pillow (at -z), boots under it.
static func _cot(root: Node3D) -> void:
	cot_at(root, Vector3(1.0, DECK, 3.1))


## A camp cot (lengthwise along z) standing at `at`; its top is 0.45 up.
static func cot_at(root: Node3D, at: Vector3) -> void:
	Props.box(root, Vector3(0.7, 0.06, 1.9), at + Vector3(0, 0.42, 0), Color(0.3, 0.32, 0.26))
	for dz in [-0.85, 0.85]:
		for dx in [-0.3, 0.3]:
			Props.box(root, Vector3(0.04, 0.42, 0.04), at + Vector3(dx, 0.21, dz), Props.STEEL.darkened(0.3))
	Props.box(root, Vector3(0.66, 0.06, 1.4), at + Vector3(0, 0.48, 0.2), Color(0.42, 0.42, 0.4))
	Props.cyl(root, 0.1, 0.1, 0.55, at + Vector3(0, 0.55, -0.7), Color(0.7, 0.68, 0.62), Vector3(0, 0, 90), 6)
	for dx in [-0.12, 0.12]:
		Props.box(root, Vector3(0.1, 0.18, 0.22), at + Vector3(-0.5 + dx, 0.09, 0.6), Npc.LEATHER.darkened(0.2))


# --- The soldiers' tent, at night ---------------------------------------------------
# (Thiago, 8 Dec) Wyr turns in and asks Aurora about the Mysterious Door.
# The tent by the fire (OutskirtsDecor._tent at (-7, 0, 7.5)), from inside:
# two canvas slopes up to the ridge pole, a groundsheet, three cots (two
# soldiers asleep), a lantern turned low on the pole, packs, the flap shut
# on the night. Roomier than outside, like the fuselage.

const TENT_AT := Vector3(300, 0, 40)
const TENT_HALF := 2.4
const TENT_RIDGE := 3.0
const TENT_LENGTH := 5.6
const CANVAS := Color(0.5, 0.45, 0.36)
## Wyr's cot (on the +x side), and where they sit on its edge, facing the
## aisle (-x).
const WYR_COT := Vector3(1.15, 0, 0.2)
const WYR_SITS := Vector3(0.9, 0, 0.35)
## The sleepers' cots (the -x side).
const SLEEPER_COTS := [Vector3(-1.15, 0, -1.3), Vector3(-1.15, 0, 1.25)]
## Lying down: how far a figure sits above where it lies (as AuroraVision).
const LIE_LIFT := 0.14
const COT_TOP := 0.45
## Where Wyr sits: on the blanket (its top is 0.51), not in it.
const SEAT := 0.53


static func tent_inside(parent: Node3D) -> Node3D:
	var root := Props.node(parent, TENT_AT, 0)
	root.name = "TentInside"
	var slope := sqrt(TENT_HALF * TENT_HALF + TENT_RIDGE * TENT_RIDGE) + 0.06
	var tilt := rad_to_deg(atan2(TENT_RIDGE, TENT_HALF))
	for side in [-1.0, 1.0]:
		Props.box(root, Vector3(slope, 0.05, TENT_LENGTH), Vector3(side * TENT_HALF / 2.0, TENT_RIDGE / 2.0, 0),
				CANVAS.darkened(0.08 if side > 0 else 0.0), Vector3(0, 0, -side * tilt))
		# Seams down the canvas.
		for k in 3:
			Props.box(root, Vector3(slope, 0.02, 0.03), Vector3(side * TENT_HALF / 2.0 - side * 0.03, TENT_RIDGE / 2.0, -1.6 + k * 1.6),
					CANVAS.darkened(0.25), Vector3(0, 0, -side * tilt))
	# The ends: the back closed, the flap at the front shut, a slit of night.
	Props.box(root, Vector3(TENT_HALF * 2.0, TENT_RIDGE, 0.05), Vector3(0, TENT_RIDGE / 2.0, -TENT_LENGTH / 2.0), CANVAS.darkened(0.15))
	Props.box(root, Vector3(TENT_HALF * 2.0, TENT_RIDGE, 0.05), Vector3(0, TENT_RIDGE / 2.0, TENT_LENGTH / 2.0), CANVAS.darkened(0.1))
	Props.glow(root, Vector3(0.05, 1.5, 0.02), Vector3(0.05, 0.75, TENT_LENGTH / 2.0 - 0.04), Color(0.14, 0.17, 0.26))
	# Poles and the ridge.
	for z in [-TENT_LENGTH / 2.0 + 0.1, TENT_LENGTH / 2.0 - 0.1]:
		Props.box(root, Vector3(0.08, TENT_RIDGE, 0.08), Vector3(0, TENT_RIDGE / 2.0, z), Color(0.35, 0.26, 0.17))
	Props.box(root, Vector3(0.1, 0.1, TENT_LENGTH), Vector3(0, TENT_RIDGE - 0.06, 0), Color(0.35, 0.26, 0.17))
	# The groundsheet.
	Props.box(root, Vector3(TENT_HALF * 2.0, 0.04, TENT_LENGTH), Vector3(0, 0.02, 0), Color(0.26, 0.27, 0.22))
	# Cots: Wyr's, and the two sleepers'.
	cot_at(root, WYR_COT)
	for at in SLEEPER_COTS:
		cot_at(root, at)
	# Packs and a helmet at the cots' feet; a canteen.
	Props.box(root, Vector3(0.45, 0.5, 0.3), Vector3(1.2, 0.27, 1.75), Color(0.4, 0.33, 0.22), Vector3(0, 12, 0))
	Props.box(root, Vector3(0.4, 0.45, 0.3), Vector3(-1.6, 0.25, 0.0), Color(0.36, 0.3, 0.2), Vector3(0, -8, 0))
	Props.cyl(root, 0.17, 0.2, 0.16, Vector3(-0.55, 0.1, -2.1), Props.STEEL.darkened(0.2), Vector3.ZERO, 8)
	Props.cyl(root, 0.06, 0.06, 0.2, Vector3(0.6, 0.12, -0.75), Color(0.4, 0.42, 0.36), Vector3.ZERO, 6)
	# The lantern on the ridge, turned low.
	var lantern := Props.node(root, Vector3(0, TENT_RIDGE - 0.45, -0.3))
	lantern.name = "Lantern"
	Props.box(lantern, Vector3(0.01, 0.3, 0.01), Vector3(0, 0.3, 0), Props.STEEL)
	Props.box(lantern, Vector3(0.16, 0.04, 0.16), Vector3(0, 0.14, 0), Color(0.22, 0.2, 0.18))
	Props.glow(lantern, Vector3(0.1, 0.18, 0.1), Vector3(0, 0.03, 0), Color(1.0, 0.72, 0.4))
	Props.box(lantern, Vector3(0.18, 0.04, 0.18), Vector3(0, -0.08, 0), Color(0.22, 0.2, 0.18))
	var light := Props.light(root, lantern.position + Vector3(0, -0.1, 0), Color(1.0, 0.7, 0.42), 1.1, 4.5)
	light.name = "LanternLight"
	# The two asleep, under blankets.
	var k := 0
	for at in SLEEPER_COTS:
		var c := Npc.make(root, Npc.soldier_look(70 + k, {"hat": "none"}), Vector3(at) + Vector3(0, COT_TOP + LIE_LIFT, -0.85), 0.0)
		c.name = "Sleeper%d" % k
		c.rotation.x = PI / 2.0
		Actor.sheathe(c)
		Actor.lie(c)
		c.set_meta("busy", true)  # (no fidgets in their sleep)
		_shut_eyes(c)
		Props.box(root, Vector3(0.68, 0.14, 1.15), Vector3(at) + Vector3(0, COT_TOP + 0.22, 0.4), Color(0.38, 0.38, 0.36))
		k += 1
	return root


## Eyes shut, once the face is on.
static func _shut_eyes(c: Combatant) -> void:
	for k in 3:
		if not c.is_inside_tree():
			return
		await c.get_tree().process_frame
	if Face.of(c):
		Face.of(c).eyes_closed = true
