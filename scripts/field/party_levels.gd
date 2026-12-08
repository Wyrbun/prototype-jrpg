class_name PartyLevels
extends RefCounted
## The Prologue's levels (Thiago, 1 Dec; to be tuned as the game grows).
## The party shares one experience total, so everyone is the same level.
## Lv 2 at 30 experience, Lv 3 at 70, Lv 4 at 120, Lv 5 at 180, Lv 6 at
## 250: each step needs 10 more than the one before. Each level past the
## first adds 8% of a fighter's base max HP.

const FIRST_STEP := 30
const STEP_GROWTH := 10
const MAX_LEVEL := 99
const HP_PER_LEVEL := 0.08


## The experience needed to reach `level` (Lv 1: 0).
static func needed(level: int) -> int:
	var total := 0
	for l in range(1, clampi(level, 1, MAX_LEVEL)):
		total += FIRST_STEP + STEP_GROWTH * (l - 1)
	return total


static func level(experience: int) -> int:
	var l := 1
	while l < MAX_LEVEL and experience >= needed(l + 1):
		l += 1
	return l


## Experience still needed for the next level (0 at the top).
static func to_next(experience: int) -> int:
	var l := level(experience)
	return 0 if l >= MAX_LEVEL else needed(l + 1) - experience


## A fighter's max HP at a level, from the base in its scene.
static func max_hp(base: int, at_level: int) -> int:
	return roundi(base * (1.0 + HP_PER_LEVEL * (at_level - 1)))


## The party's level now.
static func now() -> int:
	return level(FieldState.experience)
