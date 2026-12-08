class_name HelmetOff
extends RefCounted
## Wyr takes the cracked helmet off (Thiago, 23 Nov; 30 Nov: moved to right
## before the second part of the Haywire fight, after Aurora's vision,
## silent). The good right hand comes up and lifts it slowly off, the ears
## falling free; a breath; held out to the side, then tossed away, and it
## hits the floor with a clank, rolling onto its side; the sword drawn. Off
## for the rest of the Prologue (flag "helmet_off").

## The right arm's poses (degrees, as FigureAnim's extra: [upper arm, elbow
## bend]): the hand at the side of the helmet, lifted off overhead, held
## out to the side with the elbow soft, drawn back by the shoulder and
## flung out (Thiago, 29 Nov: the elbow bends, so the hand really reaches
## the helmet).
const ARM_AT_HELM := [Vector3(-140, 0, -30), -60.0]
const ARM_LIFTED := [Vector3(-170, 0, -10), 0.0]
## (Thiago, 30 Nov: the hand grips the helmet's side, measured: within a few
## cm. Wyr's arms are short: even straight up, the hand only lifts it about
## a tenth of a metre, so it slides the rest of the way up in the hand as
## it comes off.)
const LIFT_EXTRA := 0.14
const ARM_HOLD_OUT := [Vector3(-45, 0, 58), -40.0]
const ARM_WIND := [Vector3(-140, 0, 60), -125.0]
const ARM_FLING := [Vector3(-50, 0, 62), -5.0]
const ARM_DOWN := [Vector3.ZERO, 0.0]
## How the helmet lies once it's landed (on its side).
const LIES := Vector3(0, 40, 80)


## The close shot on Wyr's face for it: [camera position, looking at].
static func face_shot(wyr: Combatant) -> Array:
	var head := WyrGear.helm_point(wyr)
	var fwd := -wyr.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := wyr.global_basis.x.normalized()
	return [head + fwd * 1.5 + right * 0.45 - Vector3(0, 0.15, 0), head - Vector3(0, 0.12, 0)]


## Plays it (awaitable): the helmet lands at `land` (world; its floor
## height) under `drop_in`. The camera's the caller's (face_shot());
## `before_draw` (awaited, if given) runs as the sword comes out (a wider
## shot for it).
static func play(wyr: Combatant, land: Vector3, drop_in: Node3D, before_draw := Callable()) -> void:
	var tree := wyr.get_tree()
	Actor.sheathe(wyr)  # (the sword away: the one good hand's needed)
	await tree.create_timer(1.4).timeout
	# The hand up to the helmet (Thiago, 23 Nov: the hand holds it and
	# tosses it; it used to float off on its own).
	await arm_to(wyr, ARM_AT_HELM, 0.6)
	var helm := WyrGear.take_off(wyr)
	var hand := right_hand(wyr)
	if hand:
		helm.reparent(hand, true)  # (in the hand from here: it goes where the hand goes)
	# The ears tucked under it, falling free as it lifts.
	var ears := WyrGear.ears(wyr)
	var hang: Array = ears.map(func(e): return (e as Node3D).rotation.z)
	for k in ears.size():
		(ears[k] as Node3D).rotation.z = hang[k] * 0.2
	var free := wyr.create_tween().set_parallel()
	for k in ears.size():
		free.tween_property(ears[k], "rotation:z", hang[k], 0.9).set_delay(0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var in_hand := helm.transform
	var off := helm.create_tween().set_parallel()
	off.tween_method(func(k: float):
		if is_instance_valid(helm):
			helm.transform = in_hand
			helm.global_position += Vector3.UP * LIFT_EXTRA * k, 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await arm_to(wyr, ARM_LIFTED, 1.5)
	await tree.create_timer(0.7).timeout
	# Down and out to the side, a look at it; then tossed away to the right.
	await arm_to(wyr, ARM_HOLD_OUT, 0.8)
	await tree.create_timer(0.6).timeout
	await arm_to(wyr, ARM_WIND, 0.2)
	arm_to(wyr, ARM_FLING, 0.16)
	await tree.create_timer(0.08).timeout
	helm.reparent(drop_in, true)  # (let go)
	land += Vector3(0, 0.12, 0)
	var from := helm.global_position
	var spin_from := helm.rotation_degrees
	var arc := wyr.create_tween()
	arc.tween_method(func(k: float):
		if not is_instance_valid(helm):
			return
		var p := from.lerp(land, k)
		p.y += sin(k * PI) * 0.45
		helm.global_position = p
		helm.rotation_degrees = spin_from.lerp(LIES * 0.6 + Vector3(0, 0, 160), k), 0.0, 1.0, 0.6)
	await arc.finished
	var lowered := [false]
	(func():
		await arm_to(wyr, ARM_DOWN, 0.6)
		lowered[0] = true).call()
	Sfx.play("enemy_defend")
	var roll := helm.create_tween().set_parallel()
	roll.tween_property(helm, "rotation_degrees", LIES, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	roll.tween_property(helm, "global_position:y", land.y + 0.05, 0.12)
	roll.chain().tween_property(helm, "global_position:y", land.y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await roll.finished
	Sfx.play("land_light")
	while not lowered[0] and is_instance_valid(wyr):
		await tree.process_frame  # (the arm all the way down first)
	if wyr.anim:
		wyr.anim.extra.erase("ArmR")
		wyr.anim.extra.erase("ForearmR")
	FieldState.set_flag("helmet_off")
	await tree.create_timer(0.4).timeout
	if before_draw.is_valid():
		await before_draw.call()
	Actor.draw_weapon(wyr, true, 0.55)  # (a draw you see: Thiago, 5 Dec)
	await tree.create_timer(0.7).timeout


## Where the helmet goes: a little ahead of Wyr and out to their right.
static func toss_spot(wyr: Combatant, out := 1.5, ahead := 0.5) -> Vector3:
	var fwd := -wyr.global_basis.z
	fwd.y = 0.0
	var right := wyr.global_basis.x
	right.y = 0.0
	var at := wyr.global_position + right.normalized() * out + fwd.normalized() * ahead
	return Vector3(at.x, wyr.global_position.y, at.z)


## A point at Wyr's right hand, moving with the arm (the sword's away at
## the hip, so not the sword's own node: where it sits in the hand).
static func right_hand(wyr: Combatant) -> Node3D:
	var weapon := wyr.find_child("WeapR", true, false) as Node3D
	var arm: Node3D = null
	var at := Transform3D.IDENTITY
	if weapon and weapon.has_meta("hand"):
		var was: Array = weapon.get_meta("hand")
		arm = was[0]
		at = was[1]
	elif weapon:
		arm = weapon.get_parent()
		at = weapon.transform
	if arm == null:
		arm = wyr.find_child("ArmR", true, false) as Node3D
	if arm == null:
		return null
	var grip := Node3D.new()
	grip.name = "HelmGrip"
	arm.add_child(grip)
	grip.position = at.origin
	return grip


## Moves Wyr's right arm to a pose ([upper arm, elbow bend]) over some
## seconds (awaitable).
static func arm_to(wyr: Combatant, to: Array, seconds: float) -> void:
	if not (is_instance_valid(wyr) and wyr.anim):
		return
	var from_arm: Vector3 = wyr.anim.extra.get("ArmR", Vector3.ZERO)
	var from_fore: float = Vector3(wyr.anim.extra.get("ForearmR", Vector3.ZERO)).x
	var t := wyr.create_tween()
	t.tween_method(func(k: float):
		if is_instance_valid(wyr) and wyr.anim:
			wyr.anim.extra["ArmR"] = from_arm.lerp(to[0], k)
			wyr.anim.extra["ForearmR"] = Vector3(lerpf(from_fore, float(to[1]), k), 0, 0)
			wyr.anim.snap_extra(), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
