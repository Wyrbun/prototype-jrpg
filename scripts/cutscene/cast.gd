class_name Cast
extends RefCounted
## The Prologue's named characters (besides Wyr, the party's Knight), as
## NPC looks (Npc). Everyone in the Geldarian Kingdom's service wears its colours.

## Albert, the Arcanist: a fox (he), in a blue robe (the soldiers' blue).
const ALBERT := {"species": "fox", "outfit": "robe", "build": "slim", "height": 1.05, "hat": "none",
		"cloth": Npc.KINGDOM_BLUE, "cloth2": Npc.KINGDOM_DARK, "tool": "none", "tool_belt": false, "child": false,
		"sidearm": "book", "weapon": "book", "hair": "tuft",
		"fur": Color(0.72, 0.42, 0.24)}
## Merlowe, the Physician: a domestic cat (she), in a physician's long coat
## with her satchel.
const MERLOWE := {"species": "cat", "outfit": "coat", "build": "average", "height": 0.95, "hat": "none",
		"cloth": Npc.KINGDOM_BLUE, "cloth2": Color(0.62, 0.58, 0.52), "tool": "none", "tool_belt": false, "child": false,
		"sidearm": "short_staff", "weapon": "short_staff", "hair": "bob",
		"fur": Color(0.5, 0.46, 0.42), "light": Color(0.86, 0.83, 0.78)}
## The Captain (name not known yet): a golden retriever (he), in red with
## finer armour.
const CAPTAIN := {"species": "dog", "outfit": "armor", "rank": "captain", "build": "stout", "height": 1.15, "hat": "none",
		"cloth": Npc.KINGDOM_RED, "cloth2": Color(0.3, 0.3, 0.32), "tool": "none", "tool_belt": false, "child": false,
		"sidearm": "sword",
		"fur": Color(0.72, 0.55, 0.33), "light": Color(0.86, 0.76, 0.6)}

## King Aldric: an old lion (he), soft-spoken; a robe in the Kingdom's
## blue, a crown of old gold, the mane gone grey at the edges (Geldast, 9 Dec).
const KING := {"species": "lion", "outfit": "robe", "build": "stout", "height": 1.12, "hat": "crown",
		"cloth": Color(0.3, 0.35, 0.48), "cloth2": Npc.GOLD, "tool": "none", "tool_belt": false, "child": false,
		"fur": Color(0.66, 0.54, 0.38), "light": Color(0.86, 0.8, 0.68), "mane": Color(0.52, 0.44, 0.36)}
## Queen Isolde: a snow leopard (she), sharper and younger; a slate-grey
## robe, a thin circlet (Geldast, 9 Dec).
const QUEEN := {"species": "snow_leopard", "outfit": "robe", "build": "slim", "height": 1.02, "hat": "circlet",
		"cloth": Color(0.36, 0.38, 0.44), "cloth2": Npc.GOLD, "tool": "none", "tool_belt": false, "child": false, "hair": "swept"}

## Sergeant Brask: a boar (he), the Guard's drill sergeant, who trained
## Wyr; gruff, loud, fond of the recruits underneath (Thiago, 9 Dec).
const BRASK := {"species": "boar", "outfit": "armor", "build": "stout", "height": 1.08, "hat": "none",
		"cloth": Color(0.25, 0.45, 0.9), "cloth2": Color(0.38, 0.4, 0.42), "tool": "none", "tool_belt": false, "child": false,
		"sidearm": "sword", "fur": Color(0.4, 0.31, 0.25)}

## Voices (Voice) and the names on their lines before and after they're
## introduced.
const VOICES := {"albert": "albert", "merlowe": "merlowe", "captain": "captain", "wyr": "wyr"}
