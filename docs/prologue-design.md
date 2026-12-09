# Prologue design notes

The Prologue is a short, playable demo of the whole game: cutscenes,
exploring a dungeon, fights that start on the field, menus, saving and a
boss. Answers from Thiago, 18 Nov 2026. Stages 1 to 3 (exploring, field
enemies, fights in the room) and the cutscene system with the opening are
built; see the build order. The **Open questions** are at the bottom.

## The world

- A great war ended modern civilization; humanity was wiped out within
  five days. Some hid in underground **Bunkers** (none survived; the old
  Bunkers now draw treasure hunters, and some are guarded by the kingdoms
  that grew up around their riches). Others uploaded their minds to
  underground and underwater **datacenters**, hoping to be found one day.
- An unknown number of years later, Earth is **Haidran**: radiation-mutated
  flora and fauna, lands that shift, sink and rise, and anthropomorphic
  animals in humanity's place.
- Society is roughly medieval. Finds of **Ancient** technology cause
  sudden jumps, but overall technology barely moves.

## The Prologue's story

- **Wyr** (the Knight; *they*), child of engineers, has enlisted in the
  **Geldarian Kingdom's** army (the King and Queen rule from Geldast;
  it was "the Morath Empire" until 8 Dec). Wyr and two unnamed soldiers are sent to look
  into clandestine treasure hunters raiding a nearby **coal mine**.
- The mine hides an **Ancient Ruin** beneath it, guarded by constructs,
  with a malfunctioning golem-like automaton, the **Haywire Automaton**,
  guarding its main chamber.
- Inside rests **Aurora**, a working AI that once lived with and assisted
  humans. Wyr takes her for a Goddess, and she adapts herself to that. Parts
  of her memory are missing; she urges Wyr to travel to other Ruins to find
  clues about the past.
- **The demo ends** when Wyr leaves the Ruins and meets the other two
  outside.
- **After the demo (Chapter 1 proper):** Wyr reports to the captain, who
  takes them to the King and Queen. Aurora shows herself, calls Wyr her
  "Chosen Warrior" and says her memory holds "answers for everything". The
  King and Queen bless an expedition to find the rest of her memory.

## Cast in the Prologue

- **Wyr** (Knight class): the lead. Mostly silent; picks answers when
  prompted, and other characters remark on Wyr's silence.
- **Wyr's look** (Thiago's reference sheet): a lop-eared rabbit with
  grey-beige fur, cream muzzle, chest and ears (pink inside), brown eyes,
  long hair in a ponytail (the sheet's light blue marks under the eyes are
  left out for now),
  a pink scar where the tail joins. Modelled in the same simple style as
  everyone (not more detailed, so Wyr doesn't stand out). Later in the
  story: the hair comes loose (one story beat), the sclera turns blue
  (another), and the helmet is gone early in the game.
- **Albert** (the Mage, *he*): a fox, slim and a little tall, in a blue
  robe. Fights with a spellbook (Thiago: not the Mage's long staff). Chatty, curious, a bit nervous.
- **Merlowe** (the Cleric, *she*): a domestic cat in a long blue coat
  with a satchel; carries a short staff (a short sword's length); the practical one. Introduces herself (cutting Albert off).
- Both are **the Crown's scholars, from the Academy at Geldast** (8 Dec):
  every find of Ancient work gets a pair of them; Wyr is their escort.
  They fight alongside Wyr in some parts of the dungeon (as the Mage and
  the Cleric, in their own looks) and leave the party before the
  Automaton. They are always AI: **you play as Wyr only, for the whole
  Prologue** (Thiago, 22 Nov; no switching to the others).
- **The Captain** (*he*): a golden retriever in red, more intricate armour
  (cape, gold trim, big pauldrons). Name not known yet.
- **The Kingdom's colours** (Thiago, 22 Nov): soldiers wear blue, the same
  blue as Wyr (and steel); **red is for high-ranking officers** like the
  Captain. In the camp, the officers' tent is red.
- Wyr is always *they*. If Thiago's notes say "he" for Wyr, it's a slip
  (Portuguese bleeding through): write *they* anyway.
- **Aurora**: the AI.
- **The Haywire Automaton**: a new boss with simple mechanics and a
  cutscene in the middle of the fight (designed later, with Thiago).
- **Enemies:** treasure hunters in the mine (Ratkin Fighter, Kobold Archer,
  Bandit Arcanist); constructs in the Ruins: the **Defective Sentry** (a
  smaller Living Armor), the **Heavy Sentry** (a smaller golem) and the
  **round sentry** (a sphere with a red eye, plates missing round the eye,
  wires showing; a very simple design), all with much simpler mechanics
  (to be decided). Until then the field uses the Living Armor and golem
  figures. The treasure hunters' Ratkin Fighters are called **Ratkin
  bandits** in the story (same enemy, renamed).

## The dungeon

- About 30% coal mine, then abandoned Ruins for the rest.
- Has chests, simple switch / key puzzles, NPCs to talk to and save points.
- Room by room (loading areas), like older games.

## The opening cutscene (Thiago, 20 Nov)

Plays when a New Game starts. **Narrated by an older Wyr**, looking back
(the narration has its own voice blip, different from Wyr's in-game one).
Thiago's text, with "Treasure Hunters" (confirmed) where the draft said
"Bounty Hunters":

1. *Black screen. Fade in: a shot from high above the world, many city
   lights far away.*
   "Many, many ages ago, lived a civilization that ruled the whole world.
   Haidran. Our world."
2. *The camera pans across a green field: rusted cars, machinery and
   rubble, hints of a road nearby.*
   "However, just as the day turns into night, the whole world went
   silent, and none of that gilded civilization lived to tell the tale."
3. *A couple of anthropomorphic animals dig through a destroyed apartment
   building; a hole leads to a steel door.*
   "All that's left of it are what we could dig up: old relics, machines
   and underground ruins, which led to many advances in technology."
4. *Another city, closer: pieces of a plane used as housing, cars as
   store-fronts, a massive crane holding a platform as an elevator up to
   a partially destroyed two-storey building.*
   "We owe a lot to the Architects, as we called them, for lack of a better
   name. Our lives have been significantly improved by what they left for
   us to glean. However..."
5. *The camera pans across two armies, some riding bikes, holding heavy
   lamp-posts as makeshift lances. They charge; as they meet, fade to
   black.*
   "This also led to a lot of conflict over who controls those bountiful
   sites of technological marvel. Wars have risen, entire Empires have
   laid waste to one another."
6. *Three figures pry open a partially destroyed elevator, one standing
   guard nearby.* They are the treasure hunters the party later finds in
   the mine (a Ratkin bandit, a Kobold, a Bandit Arcanist):
   foreshadowing.
   "And yet, some would thrive off this. Treasure Hunters, they would
   call themselves. Who would delve into these ruins, in hopes of riches.
   Many would never return, for these ruins always demand a price, paid in
   blood."
7. *A long pause. A bus on tank treads rides a partially destroyed
   roadway; the camera closes in and fades to the inside.*
   "Those ruins were also how I ended up involved with the past. And the future of our land..."
8. *Inside the bus: many soldiers, most seated on the benches, some
   standing holding on to the poles; the camera pans to a group of three
   (Wyr, Albert and Merlowe) standing at the back.* The bus dialogue follows (below).

## The bus dialogue (Thiago, 21 Nov; wording tidied)

Names show once they're known: Albert is "Arcanist" and Merlowe
"Physician" until they introduce themselves, Wyr "Knight" until they say
their name.

- Arcanist: "So... any idea how much we'll get paid for this?"
- Physician: "No idea, but if they're mobilizing this many troops... it
  must be quite serious out there."
- Arcanist: "Yeah... Hey, what's the deal with this one here? I thought
  we were going in as a duo?"
- Physician: "We don't know who, or what, is inside, so they sent
  reinforcements."
- Arcanist: "One extra pair of hands to help, I guess. So, what's your
  name?"
- Knight: "It's Wyr."
- Albert: "It's nice to meet you, Wyr. I'm Albert, and this is-"
- Merlowe: "Merlowe. I assume you've been briefed on what sort of mission
  this is, right?"
- **Wyr answers Yes / No.**
  - Yes. Merlowe: "Good. You were one of the best in your class, from
    what the Captain told us. We're in good hands. I just hope we don't
    run into too much resistance down there."
  - No (written by Claude, approved by Thiago). Merlowe: "Then I'll keep
    it short. You're to escort us into the ruins beneath the mine, so we
    can investigate what's down there." Albert: "People have gone missing
    in there, apparently. Treasure hunters, mostly... but still."
    Merlowe: "So keep your eyes open. I'd rather we all walk back out of
    there."
- Albert: "They've been digging there for ages. I'm surprised the whole thing hasn't caved
  in."
- Merlowe: "Let's hope that if it DOES cave in, we're outside."
- *Wyr nods.*
- Albert: "I think we're almost there. Look!"
- *Outside: the bus rolls up the track into the camp outside Geldast's
  Coal Mines; soldiers are still hauling a plane's fuselage into place as
  barracks.*
- *Back inside, stopped.* Merlowe: "Well, I guess this is our stop. Oh,
  the Captain is coming this way."
- *The Captain steps in at the front.* Captain: "Listen up. We are
  approaching Geldast's Coal Mines. Everyone knows their assignments.
  Dismissed!"
  *The other soldiers get off by the door in the middle.*
- *Wyr, Albert and Merlowe go to follow; the Captain raises his hand.*
  Captain: "Wait." *They stop; he walks down the aisle to them.*
- Captain: "You three. Yours is a much more sensitive and dangerous
  mission."
- Captain: "Investigate and report anything unusual. If you meet
  resistance down there, use **non-lethal** methods if possible. We are
  to bring in anyone inside for questioning. King's orders."
- Albert and Merlowe: "Yes, sir!" *They salute and get off.*
- Captain: "As for you... please, keep them safe. They're more than
  capable of handling themselves, but we don't know what's down there. If
  you must, **tell them to back out**. Their safety is paramount."
- *Wyr salutes.*
- Captain: "Good. If you need anything, you may come back to camp to
  **restock and rest**. May the Gods protect you."
- *Wyr gets off; the field opens in the Outskirts.*

Bold phrases are highlighted in the subtitles (written `*like this*` in
the script). The Yes/No answer changes nothing later (a story beat).

## Weapons and moving about (Thiago, 22 Nov)

- Talking on the field: speech balloons over the speaker's head (the
  menus' style); the letterbox only for story scenes. In a story scene the
  party gathers beside Wyr and the camera frames everyone talking. Cutscenes keep the
  subtitles in the bottom bar.
- Secondary NPCs' lines on the field are written by Claude (Thiago gives
  feedback). Keep them in-world: no buttons or menus mentioned.
- Small talk (Thiago, 22 Nov): people chatting among themselves get
  small balloons with no names. Coming close to someone, they say a short
  ambient line from a small rotating pool; they can be talked to right
  away. People busy talking among themselves (the two attacked being
  helped to the campfire, talking over what happened) can't be talked to
  until they're done. Lines by Claude.
- Pushing at the edge of an area, Albert or Merlowe calls Wyr back
  (lines by Claude): "Wyr? The mine's the other way." / "Our orders are
  in the mine, not out there." / "I don't think the Captain meant that
  way." / "Lost already? Follow the rails north." / "Er... are we going
  somewhere?" / "Wyr. The mine. It's behind us."
- NPCs never walk through things (they're routed round them).
- People leaving or arriving fade out / in near the edge of a scene; the
  camera's placed so the edge isn't seen.
- Outside dungeons (the camp, towns) Wyr's sword is sheathed and the
  others' weapons put away (staffs on their backs), so Wyr can talk to
  people; in dungeons they're out. Soldiers not on guard duty carry their
  swords sheathed; guards on duty hold their weapons (spears).
- On the field the party runs by default (faster); Sneak (Shift) walks.

## The Outskirts (the camp)

### What happens at the camp (Thiago's beats, 22 Nov; lines by Claude)

- Arriving: someone walks from the plane's midsection to the transport;
  the Captain gets off after the party and walks slowly to the plane;
  soldiers close to him stop and salute (not those on guard duty); the
  transport leaves.
- Heading for the mine, the quartermaster (by the plane) calls them over:
  - Quartermaster: "Hold on, you three! You're heading into the mine?"
  - "Then you'll want one of these. A field pouch: potions for cuts and
    burns, ethers for when a caster's running on fumes, and a revive
    draught. Pray you don't need that last one."
  - "Use what you must down there. When it runs low, come back up and
    find me. I'll fill it again."
  - Merlowe: "That's generous of you."
  - Quartermaster: "Nothin' to it! Bring yourselves back in
    one piece and we'll call it even."
- At the mine's mouth the guards stop them:
  - Senior Guard: "Hold it. Nobody goes into the mine without the
    Captain's say-so."
  - Guard: "Easy. Look at them. These are the three he told us about.
    The escort."
  - Senior Guard: "...Right. Then you'd better know what you're walking
    into." / "Two weeks back the diggers broke through into the old ruins
    underneath. Since then, the night shift keeps coming up short."
  - Guard: "Five gone, last count. And someone's been slipping in through
    the old air shafts. Lamps gone, ropes cut, the works."
  - Senior Guard: "Treasure hunters, most likely. They can smell old
    ruins from a mile off."
  - (A shout) "Help! Somebody, help us!" Two soldiers come up the road,
    one wounded, leaning on the other.
  - Soldier: "We were jumped on the road! Came out of the brush on both
    sides, never saw their faces!"
  - Wounded Soldier: "...It's not deep. I'm fine. I'm fine."
  - Soldier: "Get him a medic! And someone tell the Captain!" (Everyone
    off duty runs to them; two go out down the road.)
  - Guard: "On the road you just came in on..."
  - Albert: "Should we... help them?"
  - Merlowe: "Their medics have him. We'd only be in the way, and we have
    our own orders."
  - Senior Guard: "She's right. We'll keep this post. Go on in, and watch
    yourselves down there."
- Who attacked them is left open (masks and cloaks, "they took nothing,
  they just wanted us off the road").


"Outskirts of Geldast's Coal Mines": the first room of New Game. The
mine's timber-framed mouth in the cliffs to the north with rails running
out, a dirt track up from the south where the bus is parked, tents (the
officers' one red), a campfire, supplies with a quartermaster, the
fuselage barracks, fences, and soldiers: two guarding the mine, two on
patrol, three round the fire. It's a safe place: no enemies, and coming
back here never respawns enemies inside (unlike save points). Resting and
restocking consumables here comes with the interactables (Stage 4); for
now the camp is where you return after losing.

- **The Architects:** what Haidran's people call the old civilization
  (humanity), "for lack of a better name".
- **No humans among Haidran's people** (NPCs, townsfolk): the main villain
  will be a human. Townsfolk are any animal species; clothing is medieval
  with scavenged old-world pieces (goggles, hard hats, patched hoodies,
  tool belts); children live in the towns.
- Wording fixes applied with Thiago's OK (20 Nov): "a civilization that
  ruled", "for lack of a better name", "glean", "Wars have risen", "Those
  ruins were also how I ended up involved with the past".

## Geldast's Coal Mines, as drawn (Thiago, 22 Nov)

Thiago drew both floors up to the big door into the Ruins. This replaces
the first draft's mine rooms below. Floor 1 is built (each area between
his transition lines is a room, traced from the drawing by
`make_mine.py`, kept outside the repo); Floor 2 is next.

**Floor 1 (the coal mine proper).** No enemies on either floor until the
big door: the party finds it strangely quiet.
- **Tunnel** (`mine_tunnel`): in from the camp, rails all the way, timber
  frames with hanging lamps (the far ones out), cobwebs.
- **Cave** (`mine_cave`): the big working. The rails end at a buffer by a
  loaded cart; crates, tools left where they were dropped, a coal seam in
  the east wall. Two ways on: the top-left (the long way round) and the
  side way (left), jammed by a mine cart.
- **Passage** (`mine_passage`): older workings winding up, over and down
  to the way to Floor 2 (rough steps going down; for now the test hall
  stands in for Floor 2). A sign at the top of the loop (Thiago left its
  text to Claude): "NORTH WORKINGS. Seam four closed by order of the
  foreman. / Keep your lamp lit. Keep clear of the old air shafts." Partway
  down, the cart's back end: Wyr pushes it through into the cave, opening
  the side way as a shortcut back (flag `mine_cart_pushed`).
- An old **air shaft** high in the passage's outer wall, past the sign
  (Thiago, 22 Nov; up the wall so it doesn't look like a door): daylight
  down it and a rope cut from below; whoever came in
  that way didn't want anyone following.
- Thiago, 22 Nov: no pickups on Floor 1 (it's a means to an end, kept
  short). The **save point** is in the bottom-left chamber, before the
  way down: **an old computer terminal** (lost technology that would be
  everyday to us), half dug out of the rock, with a blinking cursor. It
  plays a faint hum with computer chirps so you can tell which way it is.
  Using it types "SESSION STORED", restores HP and sets where a lost fight
  returns; it does **not** refill the pouch (not for now). Later these
  terminals may turn out to be connected to Aurora.
- The party's lines on this floor (Claude): Albert finds the mine quieter
  than he'd thought; in the cave, tools left where they were dropped,
  "strangely quiet"; at the sign, the air shafts are how the treasure
  hunters get in; in the old workings, "not even a rat".

**Floor 2 (found recently: more intricate, less like a coal mine; the
characters say so).**
- Arriving from Floor 1 in the south room, a way north to a six-sided
  hall.
- On the way, a side passage ends in **rubble with a body under it**, a
  hand hanging out, and a backpack with the **Bottomless Marble Bag**.
  The party assumes it's a treasure hunter but can't tell from the hand
  alone.
- East of the hall: the **puzzle room** (built 22 Nov; twice the drawn
  size, Thiago): throw marbles to hit switches out of reach. As built:
  bars across the room with gaps only in the middle, three plates behind
  them (straight ahead, on the diagonal, and in the far corner by a bank
  shot off the far wall). (Claude's proposal, OK'd for now; since 23 Nov the **Use Tool** button, not Confirm, throws
  a marble where Wyr faces; marbles roll and bounce off walls; the
  switches are across a pit or behind bars; hitting them all unlocks the
  west door. The bag never runs out.)
- West of the hall: a door locked until the puzzle is solved. Behind it,
  **three treasure hunters** (one unconscious) and the **Mysterious Door**
  into the Ruins.
- **Screens** (Claude's proposal, not objected to): the arrival room with
  the corridor north and the rubble branch; the six-sided hall; the puzzle
  room with its corridor; the hunters' room with its corridor. The
  doorways are the hall's edges, and the way up at the arrival room's
  south.
- **The treasure hunters** are not the ones slipping in through the air
  shafts. They heard the rumours of ruins down here but couldn't find a
  way in; "something" attacked them and they're stuck, waiting for their
  friend to get better. **Two of them fight the party**: any damage at all
  makes them give up at once; waiting turns also makes them realise the
  party isn't the "something". They comment on it: if you hit them just a
  little, hit them too much, or don't hit them at all.
  - **Who** (Thiago: a Ratkin and a Kobold; the third Claude's choice;
    names proposed by Claude, not objected to): **Gritt**, a Ratkin
    (jumpy, the talker); **Vessa**, a Kobold (calm, an archer); **Tamsin**,
    a mole (their digger, unconscious; goggles pushed up).
  - **Their fight** (Thiago, 22 Nov): they have only one attack each, every
    attack misses, and they keep their distance. Any damage makes them give
    up at once; about 12 seconds without hitting them, and they realise the
    party isn't the "something". Their comments: no hits at all (they
    realise on their own), one small hit ("Alright, alright, we give
    up!"), too much (a big hit, or one just before they'd have given up:
    an indignant line).
  - **How it goes** (Thiago, 23 Nov): a short scene as the party comes
    in (Gritt panics, "it's back!", Vessa draws), then the fight, with no
    escaping. Albert and Merlowe hold back (Merlowe: they're scared, not
    dangerous), so hitting or waiting is Wyr's choice. **No Victory
    screen**: it goes straight back to the scene. Afterwards they tell
    the party about the Mysterious Door: they found it but couldn't open
    it, and that's when "something" came at them. They stay **vague**
    about it (dark, fast, only a glimpse; it left Tamsin like this), so
    what it was can be decided later.
- Past the Mysterious Door: the second part of the dungeon (not designed
  yet).

**Before Aurora** (Thiago, 22 Nov): in fights, **no ground markers** for
enemies' areas, and the Command Bar on top is **simpler, showing only
your own turn**. Once Wyr puts Aurora on their shield, Wyr's eyes glow
blue: from then on the enemy areas show on the ground and the full
Command Bar (as in the Boss Rush) is shown.

## The Abandoned Subterranean Compound (Thiago, 23 Nov)

Its official name, the one the player sees (room names, menus). The
characters still call it **the Ancient Ruins**: the player sometimes
knows more than they do. It has been under the Coal Mines all along. It's
still mostly intact, but time shows: a lot of it has rusted, and the
automatons inside have gone defective. Layout suggested by Claude (room
names are working names), accepted as the plan.

**Through the Mysterious Door.** Wyr, Albert and Merlowe look it over and
it suddenly opens for them. A faded speaker says "Access granted", so old
and broken it can barely be understood: a hint that someone (or
something) is letting them in on purpose.

**The treasure hunters' choice** (Thiago, 23 Nov): right after the door
opens, Merlowe asks Wyr what to do with them: "Send them to the camp"
(Gritt fears being arrested; Albert says to tell the guards Albert sent
them: witnesses, not thieves; the camp's medic sees to Tamsin) or "Let
them go" (Albert's surprised, they were sent down here for people like
them; Merlowe: they've been through enough; they know a way out, the old
air shaft). Either way they leave then, carrying Tamsin, and the room is
empty afterwards. Later only a few lines differ (sent to camp: they're
there at the end, Tamsin maybe awake; let go: a mention that they slipped
away). Flags `hunters_to_camp` / `hunters_let_go`, `hunters_left`.

1. **Stairs down.** Rough rock turns to concrete, then rusted metal
   plates. The party remarks this has been under the mine all this time.
   A dead light flickers on as they pass.
2. **Intake hall** (about 16 x 12 m). Round automatons roll a steady
   circuit on a floor track round a central pillar. One leaves the loop
   and heads for the party; Wyr instinctively throws a marble at it,
   pushing and stunning it for a moment (tools affect enemies on the
   field; puzzles use this later). It spots the group, beeps, a wall
   panel on the side slides open and a **Defective Sentry** attacks (a
   set fight): it goes down fast, doesn't do much damage, and has no
   defensive abilities.
   - **Round automatons only call sentries** (Thiago): they never fight
     themselves. Being seen by one brings a sentry out of a wall alcove.
   - Built (23 Nov): two round automatons on the track; each alcove holds
     one sentry, so once it's beaten a later alarm has nothing left to
     answer. A marble knocks a field enemy back and stuns it for 2.5 s
     (its sight goes out); a sword swing knocks a round automaton back.
3. **Junction** (about 8 x 8 m): one way open (west, to the puzzle), one
   shut (east): a rusted shutter with a status light (three small lamps,
   one per plate, red to green), wires running from it to the open room.
   A worn floor-plan sign, a dead wall panel to examine; a short exchange
   nudging toward the open room. No enemies.
4. **Sorting floor** (the puzzle). The party stands on a raised walkway
   behind a railing, over straight floor tracks. Each round automaton
   rolls back and forth along one; off each track a short spur ends in a
   plate. A marble hitting it as it passes its spur knocks it down the
   spur onto the plate, where it stays. Three, building up: a slow one
   below the walkway; a faster one (timing); one reached only by banking
   off a wall (the aim line makes it fair). These are set to "sorting"
   and don't raise the alarm. Solved: the junction's shutter opens.
   Built (23 Nov): the walkway is level with the floor, behind a railing
   marbles roll under; the spurs leave the tracks northward; the third
   track is behind a low wall, reached by banking off the east wall.
5. **Storage hall** (the sentries): long, shelving and crates, wide gaps.
   One Defective Sentry stands and slowly turns, two walk short loops;
   their sight cones show on the ground, and it's easy to sneak round
   them, or fight them. A marble stuns one for a few seconds and its cone
   goes out meanwhile (blocking its vision); a marble landing near one
   makes it turn toward the sound.
   Built (23 Nov): two shelf rows make three aisles; the guard stands
   before the way west, the walkers pace the side aisles; a clack within
   4.5 m turns an unaware enemy toward it for 3 s.
6. **Terminal room**: small and quiet, the save point a terminal on the
   wall. A cracked window onto the dark assembly hall; distant thuds in
   the walls.
7. **Assembly hall**: big, empty, tall, gantries overhead. Something
   stirs in the walls (dust falling here and there, thuds moving along
   the walls). **All a cutscene from here** (Thiago): a big machine (the
   **Haywire Automaton**) breaks through the wall and chases the party.
   It goes after Albert and Merlowe; Wyr draws its attention and tells
   them to run back to the camp. They hesitate; Wyr insists they'll be
   fine and that their safety comes first. They go back the way they
   came; Wyr runs the other way.
   Built (23 Nov): the Haywire Automaton is a hunched giant (about 4.7 m:
   rusted plates, faded warning stripes, one cracked amber lens, a claw
   and a hammer fist, exhaust stacks); Wyr speaks a few short lines here
   (Wyr rarely talks, so it stands out); Wyr draws it off with a marble.
8. **Service corridor** (still the cutscene): Wyr runs, the machine
   smashing through behind; Wyr is cornered at a dead end and the floor
   gives way. Both fall.
   Built: the camera runs alongside Wyr (a side view); pipes come down as
   the machine passes.
9. **Lower chamber: the boss.** The fall breaks Wyr's helmet and arm;
   the automaton is still active. Wyr, visibly nervous, tells it to come
   at them, and the fight starts.
   - **First part:** Wyr's mind is shaken by the fall: the HUD looks a
     bit glitched and the **Command Bar is invisible**. **Wyr can't
     attack at all**; the automaton nearly beats them to death.
   - **Mid-fight cutscene:** the automaton throws Wyr near a wall; trying
     to get up, Wyr activates something, and **Aurora** speaks to them
     directly, in their mind, in another space. She asks if they can
     still fight. Wyr takes her for a Goddess; she goes along with it,
     heals Wyr's arm and restores the whole HUD.
   - **Second part:** back to the fight, with **Aurora on Wyr's arm**
     (from here: Wyr's eyes glow blue, enemy areas on the ground, the
     full Command Bar).
   - **Aurora replaces Wyr's shield** (Thiago, 23 Nov): an old segmented
     bracer on the forearm, Aurora's round blue core on top (muted steel,
     a soft blue core). When Wyr Defends or Parries the plates fan out
     into a shield, folding back afterwards.
   - **Answers** (Thiago, 23 Nov): in the first part Wyr can only move,
     very slowly, and loses HP every second; the turn comes at low HP
     (a tenth); Aurora's space is a dark void with soft light; the second
     part is a short, fair fight.
   Built: see the CHANGELOG (stage 7). Losing in the second part (Thiago,
   23 Nov): black screen, "..." / "No." / "This is a mistake." / "Try
   again.", and the fight restarts from the end of the cutscene.
   Before the fight Wyr takes the cracked helmet off (a slow close-up; off
   for the rest of the Prologue). In the first part Wyr limps and
   struggles to get up after being knocked down.

## The dungeon, room by room (first draft, Thiago 18 Nov; the mine part is replaced by the drawn floors above, the Ruins part by the Compound above)

Coal mine:

1. **Outskirts:** a square, grassy map; the mine's entrance is to the
   north. The opening cutscene plays here: Wyr and the soldiers arrive in
   their vehicle (a bus on tank treads), their caravan camps here, and
   soldiers guard the mine's entrance.
2. **Mine Entrance:** a long, winding tunnel leading down. Train tracks
   on the ground, cobwebs and hanging lamps on the ceiling lighting the
   way ahead.
3. **Mine Lobby:** a square space with paths east and west.
   - East: a dead end with a cave-in, an abandoned backpack, and a
     treasure hunter's body under the rubble (only his hand shows). The
     backpack holds items and a note: the treasure hunters' plan to break
     into a rumoured ruin inside the mine.
4. **Mines West:** a large tunnel with many side paths to coal veins. A
   dug path ahead leads to a square room whose floor looks very different
   from the rest of the mine. A treasure hunter lies knocked out by a
   wall, and two Ratkin bandits attack the party (a set fight, no
   escape). Afterwards the treasure hunter hints there's something in
   this room. The side paths to the coal veins hold treasure, and more
   bandits in empty, round areas.
5. **Secret Path:** examining the tunnel wall opens a staircase down; the
   rock gives way to metal and concrete.

Ancient Ruins:

6. **Ruins Lobby:** a big square room with broken metal doors and exposed
   wires, lit by emergency lights. Touching a wall panel turns some
   lights on and opens some doors. Two round sentries attack the party
   (a set fight, no escape). The soldiers fight here, and the game
   ~~explains that you can steer them~~ (no: Wyr only for the whole
   Prologue, Thiago 22 Nov).

(More rooms to come, up to the Haywire Automaton's chamber.)

## Exploring (the field)

- **Camera:** free, like in battle (same options), but it snaps back to
  a set angle for each room or loading area on entering it.
- **Followers:** the party walks behind the leader on the field.
- **Field menu:** Item, Equipment, Attacks / Arts (greyed out for now),
  Status, Save (greyed out away from save points), Load, Options. The party
  stands on the right with their 3D models. *Thiago will send a reference
  before this is built.*

## Enemies on the field and how fights start

- Enemies stand on the field with their **line of sight shown**. Each is
  set up on its own, room by room: patrolling a route, or standing guard
  and looking about.
- **Sight:** usually a cone (about 7 m, 70 degrees) plus a short
  all-round radius that only hears running. Some enemies have a full
  detection circle instead: walking or sneaking inside it is fine, only
  running (or touching them) gets you noticed. Cones don't get shorter in
  dark places.
- Enemies that **haven't seen you yet only move when you move, at your
  pace**: standing still freezes them, sneaking slows them.
- **Sneak:** hold the Sneak key (Shift / left trigger) or half-push the
  stick to walk at half speed.
- **The field attack** (Confirm): Wyr swings the sword. Hitting an enemy
  **from behind** before it has noticed you gives the advantage: the party
  starts the fight with 50 AP. A hit from the front or side starts a
  normal fight. (Later the swing also breaks crates and hits switches.)
- **Seen:** the enemy chases you, faster than its patrol. If you outrun it
  for a bit, it gives up and goes back to its patrol area. **Touched:**
  the fight starts with the party knocked down, the enemies ahead on the
  timeline, and the party's AP not recharging until they're back up.
- **Every enemy in the room joins the fight.** Dungeon rooms are small
  enough for this. (Open fields, later: a battle area is drawn around the
  fight and catches every enemy inside it.)
- **Fights happen where you meet the enemy**, in the room itself, after a
  short battle transition (time to change the music: field fights have
  their own battle theme). Rooms will bring elevation later (stairs and
  ledges to climb to reach enemies); for now fights are on flat ground
  and Thiago keeps fights away from height.
- **Escaping:** in the marked zone in front of a door (shown on the floor
  during the fight), keep running out through it for a couple of seconds.
  The room resets (enemies go back to their places).

## Between fights

- HP carries over. AP always starts at 0 (50 after a hit from behind).
- **The item pouch** (Potions, Ethers, Revives) carries over between
  fights instead of refilling every fight.
- **Save points:** heal the party and refill the item pouch, but every
  enemy comes back. Until then, beaten enemies stay beaten, even if you
  leave the room and come back.
- **After a win:** a Victory screen with the experience earned and the
  items found (enemies don't drop Marks, the currency; "Credits" until 9 Dec).
- **Losing:** back to the last save point, or the dungeon's entrance if
  you haven't reached one, healed. Everything you beat stays beaten.
  Bosses allow several retries when the party is defeated.

## Cutscenes

- Figures in cutscenes are lively: they blink, glance about and fidget
  when idle, turn to look at whoever's talking, and show expressions with
  their eyes and brows (a mouth only to help an expression). Wyr's
  expressions are very subtle, only clearly visible when surprised or
  stressed (in danger) (Thiago, 22 Nov).
- Faces stay readable (a general rule, Thiago): eyes never sit on a
  marking of their own colour (the marking gets a lighter or darker
  shade), and brows never match the eyes or what's behind them.

- In-engine, with the 3D figures and text boxes (no portraits).
- Each character has their own voice "blip" while their text appears.
- Dialogue choices for Wyr where prompted.

## Title screen

- A new **New Game** row starts the Prologue. Choosing it first warns that
  it starts a short story set piece, and that Boss Rush and Round Select
  are the places to test the combat system. Boss Rush, Round Select and
  the Tutorial stay as they are.

## Tools (Thiago, 23 Nov)

- Two buttons on the field: **Use Tool** and **Switch Tool**. The
  Bottomless Marble Bag is the first tool; more come later. Confirm stays
  for talking and swinging the sword.

## Music and sound (Thiago, 22 Nov)

- The opening cutscene (before the transport): Town Theme (cynicmusic).
- Inside the transport: only background sounds (engine, road, rattles).
- Outside the Coal Mines (the camp): Exploration2 - Military Base.
- The mine, Floors 1 and 2: Exploration3 - Tha'el Mines.
- Every encounter: Battle Theme A (cynicmusic). The boss: Action1 -
  Encounter With The Witches.
- Footsteps for everyone, faint, slightly different by the walker's size.

## Saving

- Save at save points.
- **Quick Save** anywhere for a break; it is deleted when it's loaded.

## Build order (proposed)

1. **Field movement** (built, see CHANGELOG): two test rooms, walking, the
   room camera with its reset angle, cutaway walls, followers, doors
   between rooms, stairs, New Game on the title screen.
2. **Field enemies** (built): patrols and guards, sight cones and circles,
   moving at your pace, Sneak, chases that give up, the field swing
   (ambush / normal / caught; for now a message, the fight is Stage 3).
3. **Fights in the room** (built): the room becomes the arena (flat
   floor), every enemy joins, ambush / normal / caught starts, escaping,
   the room reset, the Victory screen (experience, items), losing, HP
   and the pouch carrying over, beaten enemies staying gone.
3b. **Height in fights:** stairs and ledges in the battle system.
4. **Interactables:** chests, switches and keys, NPCs, save points.
5. **Menus and saving:** the field menu (after Thiago's reference), save
   points, Quick Save, Load.
6. **Cutscenes** (built early, with the opening): subtitles in letterbox
   bars, typing with per-character voice blips, Confirm to advance, hold
   Esc to skip, camera shots, sets, figures walking and acting, Wyr's
   answers (a choice box), highlighted phrases, names shown once known.
   Still to come: scenes inside the field's rooms.
7. **The dungeon:** the mine and the Ruins, room by room, with the
   story and the companions joining and leaving.
8. **The Haywire Automaton** and the ending.

## Open questions

- Field music: no exploration track yet (the Prologue is silent on the
  field for now), and the field fights' own battle theme (the regular
  battle theme plays until it's picked).
- Experience: what it does (levels?), and the real numbers per enemy and
  drop chances (placeholders in `field_rewards.gd`).
- The Heavy Sentry's mechanics.

## Enemy movesets (Thiago, 6 Dec)

- **Defective Sentry** (110 HP): Swipe (a cone, 9, 1.4 s); Sight Beam (a
  thin 8 m line, 12 magic, 1.6 s, picked when you're 3 m or more away, it
  stops following you just before it fires); Lurch Charge (a 6 m line it
  dashes down, 11, 1.3 s, knocks down, middle range); Spin Sweep (all
  round, 2.6 m, 14, 1.8 s, when two or more are in reach); Malfunction
  (after any move, 1 in 5: sparks and freezes 2 s, a free opening).
- **Haywire Automaton**, second part: Claw Sweep, Hammer Slam, Steam
  Burst, Steam Jet, and Scrap Hurl (a 2 m circle on whoever's furthest,
  18, 2 s; the chunk stays as a rock for 10 s, cover from the Steam Jet).
  Enraged below half its HP: a cue (steam, the amber lens turns red, a
  roar), wind-ups 25% shorter, 40% chance of going straight into the next
  move (never three in a row). The first part is the scripted Crush.
- The field menu's look (Thiago will send a reference).

## Losing to bosses (a theme; Thiago, 23 Nov)

Losing doesn't always mean an instant Game Over. Sometimes you're allowed
to go on, with different results. Sometimes you're put in a new, often
hopeless scenario, with a slight chance of escaping it, or of dying
completely, and then the game ends. Built so far: `FieldFight.defeat`
("retry": black, lines, the same fight again; the Haywire Automaton with
Aurora). Each boss's loss gets its own design question before it's built.

## The ending (Thiago, 23 Nov)

After the boss, Aurora points out an old service door; a short walk up a
service way (no enemies) to a slab in Floor 1's cave wall, by the pushable
cart. Albert and Merlowe are there with two soldiers (lanterns); Wyr tells
them about Aurora (they don't quite believe it). Then the camp at night:
the Captain's word with Wyr, the treasure hunters there if Wyr sent them;
"End of the Prologue" and back to the title. Built: see the CHANGELOG.

## The Prologue's ending: the Captain's debriefing (8 Dec)

The approved script is `claude/prologue-debriefing-script.md` in the
project (and the lore behind it, `claude/lore-pandora.md`). In short:

- After the camp night, Wyr turns in at the soldiers' tent by the fire.
  Inside (two soldiers asleep), Wyr whispers to Aurora: she opened the
  Mysterious Door, not knowing exactly why; she couldn't stop the machines,
  only open doors and watch.
  Next morning (cold, grey, the fire out) they walk to the Captain's
  fuselage. Inside (`DebriefSets`: bigger on the inside, a map table, a
  lamp, crates, a cot), Wyr tells it all again while six **memory panels**
  slide in (`MemoryPanel`, `DebriefPanels`): live 3D comic-style panels,
  the real rooms of the Ruins re-staged, the Captain reacting behind them.
- Wyr sets Aurora's core on the table. The Captain names it: a **Pense** to the scholars (from the Portuguese
  *pensar*, to think), an **Old Mind** to everyone else (Thiago, 9 Dec; it
  was "relic"):
  what the Kingdom has looked for as long as there's been a Kingdom. It
  goes to the King and Queen. **Nothing about Pandora yet.**
- Three questions, each once, or "That's all". The treasure hunters get a
  line or two if they were sent to the camp or let go.
- The transport (the tank-tread bus from the opening) arrives; the party
  boards; "We ride for Geldast."; end card.
- **Geldast** is built of pieces of old human towns, cities and objects,
  repurposed (a plane as housing, cars as store-fronts). It grew up around
  a buried city nobody has found the bottom of. Every kingdom on Haidran
  grew up around something the Ancients left behind.
