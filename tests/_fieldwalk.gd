extends SceneTree
# The walk cycle on the field when the screen draws faster than physics
# runs (a 144 Hz monitor: most frames show no movement). Physics at 20
# ticks a second against 60 frames recreates it: the legs must still move
# (FigureAnim.speed_override), for the leader, the followers and a
# patrolling enemy; standing still, they stop.
var f: FieldScene
var n := 0
var sums := [0.0, 0.0, 0.0, 0.0]
var k := 0
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	Engine.physics_ticks_per_second = 20
	FieldScene.fights_on = false
	f = load(FieldScene.SCENE).instantiate()
	root.add_child(f)
func _process(_d):
	n += 1
	if n == 50:
		f.leader.place(Vector3(-6.5, 0, 4.5), 0.0)
		f.camera.yaw = 0.0
		var rat: FieldEnemy = f.enemies[0]
		rat._wait = 0.0
		rat._point_i = 1
		Input.action_press("move_right")
	if n > 75 and n <= 120:
		var rat: FieldEnemy = f.enemies[0]
		var parts := [f.leader, f.party[1], f.party[2]]
		for i in 3:
			sums[i] += parts[i].figure.anim._walk
		sums[3] += rat.figure.anim._walk
		k += 1
	if n == 120:
		Input.action_release("move_right")
		check(sums[0] / k > 0.8, "the leader's legs move (walk %.2f)" % (sums[0] / k))
		check(sums[1] / k > 0.5 and sums[2] / k > 0.5, "the followers' legs move (%.2f, %.2f)" % [sums[1] / k, sums[2] / k])
		check(sums[3] / k > 0.2, "the patrolling Ratkin's legs move (%.2f)" % (sums[3] / k))
	if n == 200:
		check(f.leader.figure.anim._walk < 0.05, "standing still: the walk stops (%.2f)" % f.leader.figure.anim._walk)
		print("FAILS: ", fails)
		quit()
		return true
	return false
