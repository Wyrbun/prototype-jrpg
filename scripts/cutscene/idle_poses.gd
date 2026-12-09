class_name IdlePoses
## Idle poses (Thiago, 6 Dec): what someone standing about does now and
## then. Everyone shares a set (Actor's three fidgets, plus brushing the dust
## off, looking around, thinking and a stretch), and the Prologue's three
## have one of their own: Wyr checks the shield strap and glances at Aurora
## on their arm, Albert takes out his book and leafs through it, Merlowe
## licks a paw and wipes it over an ear.
##
## Played by Face on idle figures in scenes, and by FieldWalker on the party
## once you've stood still a while (stopped as soon as you move).
## Sitting or kneeling, only the ones that use the hands and head.

## Pats the dust off: the left sleeve with the right hand, then the front
## with the left, looking down at it.
const BRUSH := {"len": 2.5, "impact": 0.6, "keys": [
	[0.35, {"ArmR": Vector3(-42, 0, -42), "ForearmR": Vector3(-72, 0, 0), "ArmL": Vector3(-8, 0, -10), "Head": Vector3(14, -14, 0), "Chest": Vector3(0, -8, 0)}],
	[0.55, {"ArmR": Vector3(-30, 0, -38), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-8, 0, -10), "Head": Vector3(14, -14, 0), "Chest": Vector3(0, -8, 0)}],
	[0.75, {"ArmR": Vector3(-42, 0, -42), "ForearmR": Vector3(-72, 0, 0), "ArmL": Vector3(-8, 0, -10), "Head": Vector3(14, -14, 0), "Chest": Vector3(0, -8, 0)}],
	[0.95, {"ArmR": Vector3(-30, 0, -38), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-8, 0, -10), "Head": Vector3(14, -14, 0), "Chest": Vector3(0, -8, 0)}],
	[1.35, {"ArmL": Vector3(-22, 0, 18), "ForearmL": Vector3(-58, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(20, 0, 0), "Chest": Vector3(6, 0, 0)}],
	[1.55, {"ArmL": Vector3(-12, 0, 15), "ForearmL": Vector3(-40, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(20, 0, 0), "Chest": Vector3(6, 0, 0)}],
	[1.75, {"ArmL": Vector3(-22, 0, 18), "ForearmL": Vector3(-58, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(20, 0, 0), "Chest": Vector3(6, 0, 0)}],
	[1.95, {"ArmL": Vector3(-12, 0, 15), "ForearmL": Vector3(-40, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(12, 0, 0), "Chest": Vector3(3, 0, 0)}],
]}

## Looks one way, then the other, the shoulders turning a little with it.
const LOOK_AROUND := {"len": 3.6, "impact": 0.8, "keys": [
	[0.8, {"Head": Vector3(-2, 36, 0), "Chest": Vector3(0, 12, 0)}],
	[1.5, {"Head": Vector3(-4, 38, 0), "Chest": Vector3(0, 12, 0)}],
	[2.4, {"Head": Vector3(-2, -36, 0), "Chest": Vector3(0, -12, 0)}],
	[3.0, {"Head": Vector3(-4, -38, 0), "Chest": Vector3(0, -12, 0)}],
]}

## Thinking: the right hand to the chin, the left arm folded under its
## elbow, the head tilted.
const THINK := {"len": 3.4, "impact": 0.6, "keys": [
	[0.6, {"ArmR": Vector3(-30, 0, -22), "ForearmR": Vector3(-128, 0, 0), "ArmL": Vector3(-22, 0, 28), "ForearmL": Vector3(-82, 0, 0), "Head": Vector3(-4, 0, 10)}],
	[1.6, {"ArmR": Vector3(-32, 0, -22), "ForearmR": Vector3(-132, 0, 0), "ArmL": Vector3(-22, 0, 28), "ForearmL": Vector3(-82, 0, 0), "Head": Vector3(-8, 8, 12)}],
	[2.6, {"ArmR": Vector3(-30, 0, -22), "ForearmR": Vector3(-128, 0, 0), "ArmL": Vector3(-22, 0, 28), "ForearmL": Vector3(-82, 0, 0), "Head": Vector3(-6, -4, 10)}],
]}

## A stretch: both arms up, head back, then a roll of the shoulders.
const STRETCH := {"len": 2.9, "impact": 0.7, "keys": [
	[0.7, {"ArmL": Vector3(-168, 0, -14), "ArmR": Vector3(-168, 0, 14), "ForearmL": Vector3(-28, 0, 0), "ForearmR": Vector3(-28, 0, 0), "Head": Vector3(-16, 0, 0), "Chest": Vector3(-6, 0, 0), "lean": Vector3(-4, 0, 0)}],
	[1.3, {"ArmL": Vector3(-174, 0, -10), "ArmR": Vector3(-174, 0, 10), "ForearmL": Vector3(-20, 0, 0), "ForearmR": Vector3(-20, 0, 0), "Head": Vector3(-18, 0, 0), "Chest": Vector3(-7, 0, 0), "lean": Vector3(-5, 0, 0)}],
	[1.9, {"ArmL": Vector3(-8, 0, -8), "ArmR": Vector3(-8, 0, 8), "Head": Vector3(0, 0, 9), "Chest": Vector3(0, 0, 3)}],
	[2.4, {"ArmL": Vector3(-6, 0, -6), "ArmR": Vector3(-6, 0, 6), "Head": Vector3(0, 0, -9), "Chest": Vector3(0, 0, -3)}],
]}

## Wyr, shield on the arm: lifts the left forearm, tugs the strap, then
## looks down at Aurora there.
const SHIELD_CHECK := {"len": 2.7, "impact": 0.5, "keys": [
	[0.5, {"ArmL": Vector3(-40, 0, 18), "ForearmL": Vector3(-76, 0, 0), "ArmR": Vector3(-38, 0, -44), "ForearmR": Vector3(-62, 0, 0), "Head": Vector3(18, -14, 0), "Chest": Vector3(0, -6, 0)}],
	[0.75, {"ArmL": Vector3(-40, 0, 18), "ForearmL": Vector3(-76, 0, 0), "ArmR": Vector3(-34, 0, -40), "ForearmR": Vector3(-56, 0, 0), "Head": Vector3(18, -14, 0), "Chest": Vector3(0, -6, 0)}],
	[1.0, {"ArmL": Vector3(-40, 0, 18), "ForearmL": Vector3(-76, 0, 0), "ArmR": Vector3(-38, 0, -44), "ForearmR": Vector3(-62, 0, 0), "Head": Vector3(18, -14, 0), "Chest": Vector3(0, -6, 0)}],
	[1.5, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
	[2.1, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
]}
## Wyr, shield on the back (exploring): the right hand to the strap at the
## left shoulder and a tug, then the glance at Aurora on the left arm.
const SHIELD_CHECK_BACK := {"len": 2.7, "impact": 0.5, "keys": [
	[0.5, {"ArmR": Vector3(-72, 0, -40), "ForearmR": Vector3(-112, 0, 0), "Head": Vector3(6, -22, 0), "Chest": Vector3(0, -6, 0)}],
	[0.75, {"ArmR": Vector3(-64, 0, -38), "ForearmR": Vector3(-102, 0, 0), "Head": Vector3(6, -22, 0), "Chest": Vector3(0, -6, 0)}],
	[1.0, {"ArmR": Vector3(-72, 0, -40), "ForearmR": Vector3(-112, 0, 0), "Head": Vector3(6, -22, 0), "Chest": Vector3(0, -6, 0)}],
	[1.5, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
	[2.1, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "ArmR": Vector3(-4, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
]}

## Wyr without the shield, Aurora on the left arm: the forearm up, a look
## at her, and down.
const BRACER_GLANCE := {"len": 2.2, "impact": 0.5, "keys": [
	[0.6, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
	[1.5, {"ArmL": Vector3(-44, 0, 20), "ForearmL": Vector3(-84, 0, 0), "Head": Vector3(24, -18, 0), "Chest": Vector3(0, -6, 0)}],
]}

## Albert: the right hand down to the book on his belt (taken at
## BOOK_TAKE), up in front to read, the left hand turning pages, and back
## to the belt (left there at BOOK_LEAVE).
const BOOK_TAKE := 0.4
const BOOK_LEAVE := 3.55
const BOOK_FLIP := {"len": 4.2, "impact": 0.4, "keys": [
	[0.4, {"ArmR": Vector3(8, 0, -14), "ForearmR": Vector3(-62, 0, 0), "Head": Vector3(14, 0, 0)}],
	[0.9, {"ArmR": Vector3(-46, 0, -16), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-40, 0, 22), "ForearmL": Vector3(-62, 0, 0), "Head": Vector3(22, -6, 0)}],
	[1.4, {"ArmR": Vector3(-46, 0, -16), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-46, 0, 30), "ForearmL": Vector3(-74, 0, 0), "Head": Vector3(22, -6, 0)}],
	[1.8, {"ArmR": Vector3(-46, 0, -16), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-40, 0, 22), "ForearmL": Vector3(-62, 0, 0), "Head": Vector3(22, -4, 0)}],
	[2.3, {"ArmR": Vector3(-46, 0, -16), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-46, 0, 30), "ForearmL": Vector3(-74, 0, 0), "Head": Vector3(22, -4, 0)}],
	[2.7, {"ArmR": Vector3(-46, 0, -16), "ForearmR": Vector3(-58, 0, 0), "ArmL": Vector3(-40, 0, 22), "ForearmL": Vector3(-62, 0, 0), "Head": Vector3(20, -4, 0)}],
	[3.55, {"ArmR": Vector3(8, 0, -14), "ForearmR": Vector3(-62, 0, 0), "Head": Vector3(10, 0, 0)}],
]}

## Merlowe: licks the back of her right paw, then wipes it over her ear.
const PAW_LICK := {"len": 3.1, "impact": 0.5, "keys": [
	[0.5, {"ArmR": Vector3(-58, 0, -22), "ForearmR": Vector3(-132, 0, 0), "Head": Vector3(12, -10, 0)}],
	[0.7, {"ArmR": Vector3(-58, 0, -22), "ForearmR": Vector3(-132, 0, 0), "Head": Vector3(19, -10, 0)}],
	[0.9, {"ArmR": Vector3(-58, 0, -22), "ForearmR": Vector3(-132, 0, 0), "Head": Vector3(12, -10, 0)}],
	[1.1, {"ArmR": Vector3(-58, 0, -22), "ForearmR": Vector3(-132, 0, 0), "Head": Vector3(19, -10, 0)}],
	[1.6, {"ArmR": Vector3(-150, 0, 8), "ForearmR": Vector3(-92, 0, 0), "Head": Vector3(10, 8, -12)}],
	[1.9, {"ArmR": Vector3(-142, 0, 2), "ForearmR": Vector3(-80, 0, 0), "Head": Vector3(10, 8, -12)}],
	[2.2, {"ArmR": Vector3(-150, 0, 8), "ForearmR": Vector3(-92, 0, 0), "Head": Vector3(10, 8, -12)}],
	[2.5, {"ArmR": Vector3(-142, 0, 2), "ForearmR": Vector3(-80, 0, 0), "Head": Vector3(8, 4, -8)}],
]}

const SHARED := [BRUSH, LOOK_AROUND, THINK, STRETCH]
const SEATED := [LOOK_AROUND, THINK]


## Who this is, for a pose of their own: "wyr", "albert", "merlowe" or "".
static func who(c: Combatant) -> String:
	if c.class_id == "knight":
		return "wyr"
	var body := c.get_node_or_null("Body") as Node3D
	var weapon := body.find_child("WeapR", true, false) as Node3D if body else null
	if weapon:
		match String(weapon.get_meta("carry", "")):
			"book":
				return "albert"
			"short_staff":
				return "merlowe"
	return ""


## Their own pose (none for everyone else).
static func own(c: Combatant) -> Dictionary:
	match who(c):
		"wyr":
			# The shield gone (broken in the Ruins): no reaching for its strap
			# (Thiago, 9 Dec: the right arm up at the left shoulder, for
			# nothing, looked wrong). Just the glance at Aurora, if she's on
			# the arm.
			if c.has_meta("gear_broken") or c.has_meta("aurora_arm"):
				return BRACER_GLANCE if c.has_meta("aurora_arm") else {}
			return SHIELD_CHECK_BACK if Actor.is_sheathed(c) else SHIELD_CHECK
		"albert":
			return BOOK_FLIP
		"merlowe":
			return PAW_LICK
	return {}


## Meta: this figure has a part in the cutscene playing (it's spoken): no
## idle fidgets till the scene ends. (Chats on the field don't set it.)
const STILL := "scene_still"


## Everything they might pick: Actor's fidgets, the shared set and their own
## (sitting or kneeling: the hand-and-head ones).
static func choices(c: Combatant, low := false) -> Array:
	# Something in hand (a lantern, a tool, a drawn weapon): nothing that
	# swings the arms about (Thiago's rule: no scratching the head with a
	# sword in hand), only shifting weight and looking round.
	if hands_full(c):
		return [LOOK_AROUND] if low else [Actor.SHIFT, LOOK_AROUND]
	var out: Array = (Actor.SEATED_FIDGETS + SEATED) if low else (Actor.FIDGETS + SHARED)
	var mine := own(c)
	if not mine.is_empty():
		out.append(mine)
	return out


## Plays one at random. Returns it ({} if it couldn't).
static func play_random(c: Combatant, rng: RandomNumberGenerator, low := false) -> Dictionary:
	if c == null or not is_instance_valid(c) or c.anim == null:
		return {}
	# Speaking in a cutscene: still (Thiago, 8 Dec).
	if c.has_meta(STILL):
		return {}
	# Lying down: nothing at all (Thiago, 6 Dec: Wyr, on their back, put
	# their hands behind their head).
	if lying(c):
		return {}
	var seq := pick_from(choices(c, low), rng)
	play(c, seq)
	return seq


## How often each comes up, against 1 for the rest: the stretch is the
## rarest (Thiago, 6 Dec).
const RARE := {"STRETCH": 0.25}
static func weight(seq: Dictionary) -> float:
	return RARE["STRETCH"] if seq == STRETCH else 1.0


## One of `pick` at random, by weight.
static func pick_from(pick: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0.0
	for s in pick:
		total += weight(s)
	var r := rng.randf() * total
	for s in pick:
		r -= weight(s)
		if r <= 0.0:
			return s
	return pick[pick.size() - 1]


## Plays one (Albert's book comes off his belt and goes back if it was there).
static func play(c: Combatant, seq: Dictionary) -> void:
	c.anim.play_sequence(seq)
	c.set_meta("idle_pose", seq)
	if seq == BOOK_FLIP and Actor.is_sheathed(c):
		var mark := Time.get_ticks_msec()
		c.set_meta("idle_book", mark)
		Actor._after(c, BOOK_TAKE, func():
			if c.get_meta("idle_book", -1) == mark and Actor.is_sheathed(c):
				Actor.sheathe(c, false)
				Sfx.play("draw_blade", -24.0))
		Actor._after(c, BOOK_LEAVE, func():
			if c.get_meta("idle_book", -1) == mark:
				c.remove_meta("idle_book")
				Actor.sheathe(c, true))
	Actor._after(c, float(seq["len"]), func():
		if c.get_meta("idle_pose", {}) == seq:
			c.remove_meta("idle_pose"))


## Holding something in a hand: a held tool or lantern, or a weapon out
## (anything on the right wrist that isn't put away).
static func hands_full(c: Combatant) -> bool:
	var body := c.get_node_or_null("Body") as Node3D
	if body == null:
		return false
	var held := body.find_child("WeapR", true, false) as Node3D
	return held != null and held.get_parent() != body and held.visible


## Lying down (Actor.lie), or held still.
static func lying(c: Combatant) -> bool:
	return c.has_meta("lying") or (c.anim != null and c.anim.still and not c.has_meta("seated"))


## Whether one is playing.
static func playing(c: Combatant) -> bool:
	return c != null and is_instance_valid(c) and c.has_meta("idle_pose")


## Stops one that's playing, easing back to standing (`seconds`); Albert's
## book goes straight back on his belt.
static func stop(c: Combatant, seconds := 0.2) -> void:
	if not playing(c):
		return
	c.remove_meta("idle_pose")
	if c.has_meta("idle_book"):
		c.remove_meta("idle_book")
		if not Actor.is_sheathed(c):
			Actor.sheathe(c, true)
	if c.anim:
		c.anim.ease_out_sequence(seconds)
