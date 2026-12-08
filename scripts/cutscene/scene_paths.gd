class_name ScenePaths
## Walking paths in scenes that don't go through anyone (Thiago, 6 Dec:
## "always check if a character's pathing will collide with another and
## avoid it; if not possible, have the character move out of the way").
##
## A mover: {"from": Vector3, "points": [Vector3, ...], "speed": m/s,
## "delay": seconds before it sets off}. plan() plays everyone's walk
## forward in small steps; where two come closer than GAP (or one walks into
## someone standing still), the one that gives way (the later in the list;
## always the walker, never someone standing) goes round: a corner beside
## the other, on the side away from them, if the room has floor there
## (`free`). With no room either side it waits for the other to pass; and
## someone standing in the way with no room round them steps aside
## (returned, for the scene to move them).

## Closest two people may come, centre to centre (metres).
const GAP := 0.62
const STEP := 0.05
const TRIES := 10


## Where a mover is `t` seconds in.
static func position_at(m: Dictionary, t: float) -> Vector3:
	var at: Vector3 = m["from"]
	var left := t - float(m.get("delay", 0.0))
	if left <= 0.0:
		return at
	var speed := maxf(float(m["speed"]), 0.01)
	for p in m["points"]:
		var to: Vector3 = p
		var leg := Vector2(to.x - at.x, to.z - at.z).length()
		var need := leg / speed
		if left < need:
			return at.lerp(to, left / maxf(need, 0.0001))
		left -= need
		at = to
	return at


## How long a mover takes, its wait included.
static func duration(m: Dictionary) -> float:
	var at: Vector3 = m["from"]
	var total := 0.0
	for p in m["points"]:
		total += Vector2(Vector3(p).x - at.x, Vector3(p).z - at.z).length()
		at = p
	return float(m.get("delay", 0.0)) + total / maxf(float(m["speed"]), 0.01)


## The closest two people come over everyone's walk: [distance, time,
## mover index, other (a mover index, or -1 - the index of someone
## standing)].
static func closest(movers: Array, still: Array) -> Array:
	var end := 0.0
	for m in movers:
		end = maxf(end, duration(m))
	var best := [INF, 0.0, -1, -1]
	var t := 0.0
	while t <= end + STEP:
		var at: Array = []
		for m in movers:
			at.append(position_at(m, t))
		for i in movers.size():
			var a: Vector3 = at[i]
			for j in range(i + 1, movers.size()):
				var d := Vector2(a.x - at[j].x, a.z - at[j].z).length()
				if d < best[0] and not _both_arrived(movers, i, j, t):
					best = [d, t, j, i]  # (the later one gives way)
			for k in still.size():
				var s: Vector3 = still[k]
				var d2 := Vector2(a.x - s.x, a.z - s.z).length()
				# (Someone walking up to a person stands near them: only the
				# way there counts, not where they stop.)
				if d2 < best[0] and t < duration(movers[i]) - 0.05:
					best = [d2, t, i, -1 - k]
		t += STEP
	return best


static func _both_arrived(movers: Array, i: int, j: int, t: float) -> bool:
	return t >= duration(movers[i]) and t >= duration(movers[j])


## Makes everyone's walk clear of everyone else (see the top). `free`:
## whether a spot has floor to stand on (a Callable taking a Vector3; none:
## everywhere). Returns the people standing who have to step aside:
## [[index in `still`, where to], ...].
static func plan(movers: Array, still: Array = [], free := Callable()) -> Array:
	var aside: Array = []
	for _i in TRIES:
		var c := closest(movers, still)
		if c[0] >= GAP or c[2] < 0:
			return aside
		var t: float = c[1]
		var mi: int = c[2]
		var m: Dictionary = movers[mi]
		var other: Vector3 = position_at(movers[c[3]], t) if c[3] >= 0 else still[-1 - c[3]]
		if _detour(m, t, other, free, still):
			continue
		if c[3] >= 0:
			# Nowhere to go round: it waits for the other to go by.
			m["delay"] = float(m.get("delay", 0.0)) + 0.4
			continue
		# Someone standing, no room round them: they step aside.
		var k: int = -1 - c[3]
		var away := _side(m, t, other) * (GAP + 0.3)
		var spot: Vector3 = other + away
		if free.is_valid() and not free.call(spot):
			spot = other - away
		still[k] = spot
		aside.append([k, spot])
	return aside


## Which way is "aside" from a mover's walk at `t`, away from `other`.
static func _side(m: Dictionary, t: float, other: Vector3) -> Vector3:
	var a := position_at(m, maxf(t - 0.1, 0.0))
	var b := position_at(m, t + 0.1)
	var dir := Vector3(b.x - a.x, 0, b.z - a.z)
	if dir.length() < 0.001:
		dir = Vector3(other.x - a.x, 0, other.z - a.z)
	dir = dir.normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	var here := position_at(m, t)
	if side.dot(Vector3(here.x - other.x, 0, here.z - other.z)) < 0.0:
		side = -side
	return side


## A corner round `other` into the mover's points, at the leg it's on at
## `t`: the shortest of a few, either side and further out, whose two legs
## keep clear of everyone standing (`still`) and have floor (`free`).
## False if there's none.
static func _detour(m: Dictionary, t: float, other: Vector3, free: Callable, still: Array = []) -> bool:
	var side := _side(m, t, other)
	# The leg it's on at t.
	var left := t - float(m.get("delay", 0.0))
	var at: Vector3 = m["from"]
	var leg_i := 0
	var points: Array = m["points"]
	for p in points:
		var need := Vector2(Vector3(p).x - at.x, Vector3(p).z - at.z).length() / maxf(float(m["speed"]), 0.01)
		if left < need:
			break
		left -= need
		at = p
		leg_i += 1
	if leg_i >= points.size():
		return false  # (already there: someone's walking into it)
	var prev: Vector3 = m["from"] if leg_i == 0 else points[leg_i - 1]
	var next: Vector3 = points[leg_i]
	var best := Vector3.INF
	var best_len := INF
	for out in [GAP + 0.25, GAP + 0.6, GAP + 1.0, GAP + 1.5]:
		for s in [side, -side]:
			var corner: Vector3 = other + s * out
			corner.y = next.y
			if Vector2(corner.x - next.x, corner.z - next.z).length() < GAP:
				continue  # (round them to where they're going: no good)
			if free.is_valid() and not free.call(corner):
				continue
			if not _leg_clear(prev, corner, still, next) or not _leg_clear(corner, next, still, next):
				continue
			var length := prev.distance_to(corner) + corner.distance_to(next)
			if length < best_len:
				best_len = length
				best = corner
		if best != Vector3.INF:
			break
	if best == Vector3.INF:
		return false
	points.insert(leg_i, best)
	return true


## A straight leg keeps GAP from everyone standing (but someone right by
## where the walk ends doesn't count: walking up to them).
static func _leg_clear(a: Vector3, b: Vector3, still: Array, end: Vector3) -> bool:
	for p in still:
		var q: Vector3 = p
		if Vector2(q.x - end.x, q.z - end.z).length() < GAP + 0.3:
			continue
		var c := Geometry3D.get_closest_point_to_segment(Vector3(q.x, a.y, q.z), a, Vector3(b.x, a.y, b.z))
		if Vector2(c.x - q.x, c.z - q.z).length() < GAP - 0.01:
			return false
	return true


## Walks something along a planned mover with one tween: a FieldWalker
## (its facing turned leg by leg) or any other Node3D (turned on Y).
## Returns the tween.
static func run(node: Node3D, m: Dictionary) -> Tween:
	var tween := node.create_tween()
	if float(m.get("delay", 0.0)) > 0.0:
		tween.tween_interval(float(m["delay"]))
	var at: Vector3 = m["from"]
	for p in m["points"]:
		var to: Vector3 = p
		var leg := Vector3(to.x - at.x, 0, to.z - at.z)
		if leg.length() < 0.02:
			continue
		var yaw := atan2(-leg.x, -leg.z)
		tween.tween_callback(func():
			if node is FieldWalker:
				(node as FieldWalker).facing = yaw
			else:
				node.rotation.y = yaw)
		tween.tween_property(node, "global_position", to, leg.length() / maxf(float(m["speed"]), 0.01))
		at = to
	# (Already there: an empty tween is an engine error, and anyone waiting
	# on it still needs it to finish. Found by the whole-Prologue run.)
	tween.tween_interval(0.0)
	return tween
