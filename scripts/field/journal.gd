class_name Journal
extends RefCounted
## The Journal (Thiago, 9 Dec): Albert's notebook, given to Wyr at the
## goodbye at the Academy's door. A page in the field menu with three tabs:
## what to do now, the reports for the Queen (one per ruin, in Wyr's plain
## words, added as each ruin's done), and the story so far (Albert's notes,
## a little dry, one per chapter, added as each is reached).
##
## Drafts for Thiago's review: docs/lines-to-review-geldast.md.

const FLAG := "journal"
const TABS := ["Goals", "Reports", "Story so far"]


## Whether Wyr has it yet.
static func owned() -> bool:
	return FieldState.flag(FLAG)


## What to do now: [title, words], from the story flags.
static func goals() -> Array:
	if not FieldState.flag("geldast_audience"):
		return [["To the Castle", "Their Majesties are waiting. Up the main street, through the north gate."]]
	return [
		["South, to the Fields", "Find the ruins and what Aurora has lost. The road starts at the south gate: the Southern Geldast Fields."],
		["Before you go", "Hedda, Tobin and Mirelle sell weapons, armour and charms for Marks. Pell's inn, The Sleeping Engine, heals and refills your Potions; sign her book to save."],
		["The Harbor", "Closed by the Royal Guard. A boat came back with nobody aboard."],
	]


## The reports for the Queen: [flag, title, words], one per ruin, in Wyr's
## words ("Every ruin. Every word she says.").
const REPORTS := [
	["geldast_audience", "The Coal Mines of Geldast",
			"Treasure hunters in the mine, as reported. Under the second floor, a door that should not have been there. Behind it, an Architects' compound, whole. Sentries still working. A large machine guarded the lowest hall. It is broken now. Behind it was Aurora. Her memory is broken too. She thinks the pieces are in other ruins like this one. - Wyr"],
]

## The story so far, in Albert's notes: [flag, title, words].
const NOTES := [
	["camp_arrival", "The coal mines",
			"Sent with one escort, Wyr, to look into treasure hunters in Geldast's coal mines. Wyr is quiet. Merlowe says I talk enough for the both of us. She is not wrong."],
	["hunters_left", "The treasure hunters",
			"Found them on the second floor: a Ratkin, a Kobold and a girl knocked out cold. Wyr dealt with them fairly. Behind them, a door that should not be there."],
	["compound_stairs_seen", "The Ruins under the mine",
			"Under the mine, an Architects' compound, whole. Sentries still walking their rounds after who knows how many centuries. I have filled half a notebook already."],
	["compound_fell", "Separated",
			"A giant machine broke through the assembly hall wall and cornered us. Wyr drew it off and ordered us back to camp. Merlowe did not want to leave them. Nor did I. We ran for help anyway."],
	["aurora", "Aurora",
			"What Wyr found below, Wyr told us afterwards: a machine guarding the deepest room, and behind it, her. Aurora. A Pense, awake. I have waited my whole life to write that sentence."],
	["reunion", "The way out",
			"Wyr came back up through an old service way, with a bracer on their arm and a voice only they can hear. I did not cry. Merlowe will tell you otherwise."],
	["prologue_morning", "The debriefing",
			"The Captain heard it all in the old plane by the camp. He did not shout. Then the transport, and the road to Geldast."],
	["geldast_audience", "Geldast",
			"The audience. Our machine worked, mostly. Off the bracer, she goes quiet; she cannot be kept in a vault. The King made Wyr her keeper; the Queen will read every report. Merlowe and I are back at the Academy. This notebook is Wyr's now. - A."],
]


## A tab's entries now: [title, words] each, newest last.
static func entries(tab: int) -> Array:
	match tab:
		0:
			return goals()
		1:
			return _unlocked(REPORTS)
		2:
			return _unlocked(NOTES)
	return []


static func _unlocked(list: Array) -> Array:
	var out: Array = []
	for e in list:
		if FieldState.flag(String(e[0])):
			out.append([e[1], e[2]])
	return out
