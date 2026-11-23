# Handoff notes

Where the project stands, for picking it up in a new chat. Read this first,
then the top of `CHANGELOG.md` (newest first), `battle-design.md` and
`prologue-design.md`.
Last updated: 20 Nov 2026, after the Prologue's opening cutscene.

## The project

- A Godot 4.7 JRPG prototype. So far it is a battle system: a boss rush of
  13 rounds plus a Special Match, a tutorial and Round Select. Fights are
  real time with pause, with timed hits, Parry / Defend and combos.
  PS1 look (vertex snapping, a retro screen filter), furry art style.
- **The Prologue** (New Game) is being built in stages: a short story demo
  with exploring, field enemies, fights in the room, menus, saving,
  cutscenes and a boss. Design and build order: `prologue-design.md`.
- **Version 1.0.1** is the current release (`project.godot`
  `config/version`, `export_presets.cfg`, the README and `RELEASES.md`).
  Versions follow MAJOR.MINOR.PATCH (see `RELEASES.md`). The 1.0.1 builds
  were exported from 1.0.0 plus the 1.0.1 fixes: they **don't include the
  Prologue** (New Game, the field), which is in the repo but unreleased.
- Play-testers: Thiago, and Coryn (19 Nov: requests and a crash report
  that led to the 1.0.1 fixes).
- Thiago's PC: the project is at `C:\Users\thiag\Documents\prototype-jrpg`;
  builds go to `D:\Prototype JRPG Playable Builds`; play-test reports are
  written to `%APPDATA%\Godot\app_userdata\Prototype JRPG\playtests` after
  every fight.
- Repo: <https://github.com/Wyrbun/prototype-jrpg>. Release files are
  named `PrototypeJRPG-<version>-windows.zip` and `-linux.tar.gz`.

## Working preferences (Thiago)

- Thiago commits and pushes (GitHub Desktop) and publishes GitHub Releases
  himself. Give him the commit summary / description and the release text.
- Ask design and story questions in chat; don't assume.
- Keep all files inside the project folder. Ask before downloading
  anything (a Godot 4.7.2 in Claude's own workspace, for the tests, is OK).
- Pronouns: Knight they/them (always "they", even if Thiago says "him"
  or "he": it's a slip from Portuguese), Archer she, Mage she, Assassin he,
  Cleric she, Monk he. The Knight is **Wyr**, the Prologue's lead.
- No 1:1 copies of other games (Nintendo etc.): inspired-by only.
- No humans among NPCs: Haidran's people are animals (the main villain
  will be a human).
- Claude writes the secondary NPCs' lines on the field (Thiago gives
  feedback); in-world, no talk of buttons or menus.
- Look: PS1-style low poly, furry characters, smooth (not stepped)
  animation, muted colours that are easy on the eyes. Keep everyone in the
  same simple style (Wyr shouldn't stand out). Eyes must never sit on a
  marking of their own colour; brows never match the eyes or what's
  behind them.
- Every change gets a CHANGELOG entry, and tests where it can be tested.

## Tests

- `tests/_*.gd`, run headless one by one:
  `godot --path . --headless --audio-driver Dummy --fixed-fps 60 -s tests/_x.gd`.
  Each prints `FAILS: n` (the tutorial run, `_tut.gd`, prints "Tutorial
  complete!" instead). Run `godot --import` first after adding new classes
  or audio files.
- Files named `_shot*`, `_gif*`, `_cam*` (but `_camspeed` is a test),
  `*sim` are recorders, not tests. `_shot*` need a window (in Claude's
  workspace: `xvfb-run`, which falls back to OpenGL).
- Known flaky: `_aidodge` under CPU load (passes on a rerun); `_steer`
  times its hold with the real clock, so it can fail on a fast machine
  (not a game bug).

## The cast

- Party (shortest to tallest): Cleric (squirrel lady, crusader armour,
  robes and helmet), Knight (Wyr; grey-beige lop-eared rabbit, cream ears and muzzle,
  brown eyes, ponytail; follows
  Thiago's reference sheet), Mage (goat
  lady, purple hair), Assassin (grey wolf, scar, red eyes), Archer (tall
  brown bear lady, green clothes), Monk (tall snapping turtle).
- Prologue only: the Empire's soldiers Albert (the Mage, he; a fox in a
  blue robe, a spellbook) and Merlowe (the Cleric, she; a domestic cat in
  a long blue coat, a short staff), who fight as the Mage and Cleric in their own looks
  (`Npc.restyle`); the Captain (he; a golden retriever in red armour,
  name not known yet); `Cast` in `scripts/cutscene/cast.gd`. Soldiers
  wear blue like Wyr; red is for high-ranking officers. Aurora (an AI). The Haywire Automaton
  (boss).
- Enemies: Ratkin Fighter (rat), Kobold Archer (lizard), Ogre Warrior
  (boar), Desert Shaman (hyena), Bandit Arcanist (raccoon); monsters:
  golems, Living Armor, Dragon Hatchling, Gust and Shadow Sprites, the Gale
  Maw (an original ram spirit in the cliff wall).

## Where things are

- Battle: `scripts/battle/battle_arena.gd` (the fight, party AI, camera,
  the finale), `combatant.gd`, `ragdoll.gd`, `arena_scenery.gd` (each
  arena's setting), `pause_menu.gd` (also the field's pause menu,
  `field_mode`), `end_screen.gd`, `tutorial.gd`.
- Field (Prologue): `scripts/field/` (`field_scene.gd` the field and room
  changes, the swing and fight starts, `field_walker.gd` leader and
  followers, `field_camera.gd`, `field_room.gd` how to build a room,
  `field_door.gd`, `field_enemy.gd` patrols, sight, chases,
  `field_state.gd` the Prologue's progress, `field_fight.gd` +
  `field_fight_director.gd` a fight on the field inside the battle scene
  (`BattleArena.field_fight`), `field_result_panel.gd` Victory / defeat,
  `field_rewards.gd`, `field_transition.gd`);
  `scenes/field/field.tscn`, rooms in `scenes/field/rooms/`.
- Cutscenes: `scripts/cutscene/` (`cutscene.gd` the player and its
  helpers, `cutscene_ui.gd` subtitles / bars / skip, `voice.gd` the blips,
  `props.gd` low-poly set pieces, `actor.gd` figures in scenes (tools,
  digging / prying, pose sequences, fidgets), `face.gd` expressions,
  blinking, head turns and idle life, `npc.gd` generated townsfolk,
  `cast.gd` the named characters' looks, `intro_cutscene.gd` +
  `intro_sets.gd` the opening and the bus scene);
  `scenes/cutscene/intro.tscn`. The Outskirts camp:
  `scenes/field/rooms/outskirts.tscn` + `scripts/field/outskirts_decor.gd`
  (rooms are generated by a script kept outside the repo; edit the
  .tscn directly).
- Figures and animation: `figure.gd`, `enemy_figure.gd`, `figure_anim.gd`,
  `move_anims.gd`.
- Sound: `scripts/sfx.gd` (`Sfx`: sounds, music, volume, the menu duck),
  `scripts/battle/battle_sounds.gd`; files in `audio/` (all CC0, credited
  in `audio/CREDITS.md`). Unused candidates are in `audio_picks/` (about
  88 MB, not meant for the repo; `PICKS.md` lists them).
- Input: `scripts/keybinds.gd` (keys and pad buttons, rebinding,
  device-aware hint text; the middle and side mouse buttons can be bound
  too, as codes from `Keybinds.MOUSE_BASE`), `scripts/pad.gd`
  (controller, Xbox layout).
- Options: `scripts/settings.gd` (screen filter, Move details, Command
  timing, Party AI, master / music / sound volume, camera speed, mouse
  sensitivity, Invert camera X / Y / both, Renderer on Windows: Vulkan
  (default) or Direct3D 12, written to `user://renderer.cfg` and loaded
  at the next start through `config/project_settings_override`).
- Title screen: `scripts/ui/title_menu.gd` (New Game and its page, the
  controller notice at start-up), `scripts/ui/title_backdrop.gd` (a random
  arena turning behind the menu).
- Data: `data/boss_rush.tres` (the rounds) and the other `data/` files.

## Done recently (see CHANGELOG)

- Geldast's Coal Mines, Floor 1 from Thiago's drawing: tunnel, cave,
  passage (rooms traced by `make_mine.py`, outside the repo; dressed by
  `scripts/field/mine_decor.gd`); no enemies, the party's "strangely
  quiet" lines, the sign, the cart shortcut. The way down leads to
  Floor 2.
- Tools have their own buttons: Use Tool (L / RT) and Switch Tool (I /
  LS click); `scripts/field/field_tools.gd` (marbles anywhere; the tool
  panel), `FieldState.tools`.
- The marble puzzle reworked (a step plate, a hole, a groove round the
  room) with hold-to-aim (a dotted line) and throws that snap to the hole
  or the funnel; the terminal's camera turns to its screen.
- Fixes from Thiago's play: the mine guards turn to face the party in
  the briefing; a sign's words get a box when there's no letterbox
  (`CutsceneUI.bottom_box`); the terminal's text wraps inside its glass.
- Music for the Prologue (the opening, the camp, the mine, fights, the
  boss; the transport has only its engine), rooms' own music and ground,
  footsteps for everyone (`scripts/footsteps.gd`, lower for bigger
  walkers), background sounds made in code (`scripts/ambience.gd`).
- Floor 2's rooms (arrival, hall, puzzle, hunters; `mine2_decor.gd`):
  cut stone, the body under the rubble and the Bottomless Marble Bag, the
  hall's shut west door, the Mysterious Door; the marble puzzle (the Use
  Tool button throws; three plates behind bars; the room twice the drawn
  size).
- The first save point: an old terminal in the mine (hums so you can find
  it; restores HP, sets the return point, not the pouch). Save files
  aren't written yet.
- The mine's hill and its timbered mouth (earth heaped over it, the way
  going down), heads straight again after scenes, people turning back
  after a chat, Albert's book visible at his hip.
- Small talk on the field (`FieldScene.chatter`; small nameless
  balloons), ambient lines from rotating pools, the two attacked helped
  to the campfire talking it over; scene shots check they fit everyone.
- Fixed: Confirm (J / Enter / A) talks and swings again on the field (the
  subtitles were taking it). "J: Talk" prompt. People walk round things
  (`FieldNav`); Albert / Merlowe call Wyr back from the camp's edge.
- Speech balloons over heads on the field (`CutsceneUI.anchor`), the
  letterbox only for story scenes.
- The camp's scenes on the field (arriving: the Captain's walk and the
  salutes, the transport leaving; the quartermaster and the pouch, refills;
  the guards' briefing and the wounded soldiers), talking to people with
  Confirm outside dungeons, field scenes (`FieldScene.scene_begin` /
  `say`), story flags, the dithered fade (`Actor.fade`).
- Weapons away outside dungeons (`FieldRoom.dungeon`: Wyr's sword
  sheathed, staffs on backs; soldiers' swords sheathed, guards with
  spears), the Captain's "Wait." and the bus's middle door, seated and
  standing soldiers in the bus, a faster run on the field (Sneak walks).
- Cutscene faces (expressions from eyes and brows, a mouth only when an
  expression needs it, blinking; Wyr subtle except when surprised or
  stressed), heads turning to the speaker, idle glances and fidgets
  (`Face`). Wyr's new look from Thiago's reference sheet.
- The bus scene (Thiago's dialogue; a Yes/No answer for Wyr, names shown
  once known, highlighted phrases, the camp arriving, the Captain's
  orders), Albert, Merlowe and the Captain, the Empire's soldiers, the
  Outskirts camp as New Game's first room, Albert and Merlowe in their
  own looks on the field and in fights.

- NPC generator for cutscenes (22 species, heights, builds, children,
  outfits, hats, tools; seeded crowds), digging and prying animations in
  the opening.
- The Prologue's opening cutscene (eight shots, narrated by an older Wyr)
  and the cutscene system (subtitles in letterbox bars, voice blips, hold
  Esc to skip). New Game plays it before the field. Before that, fixes
  from Thiago's play-test: the field walk cycle on fast screens, the
  escape zone in front of doors, ragdolls hitting room walls, followers
  after a fight.
- v1.0.1 (released 19 Nov): Shield Bash is a real charge; mouse buttons
  as keys; Single Target / Area icons on attacks and Arts; Jump and
  Teleport show their reach; Energy spells say when to tap; the Renderer
  option (Vulkan is now the default on Windows); Ogre's Shout stuns until
  Sword Spin lands; the Golem raises the arm on the side it will smash;
  AI allies no longer run on the spot. Tests `_mousekeys.gd`,
  `_shieldbash.gd`, `_v101fight.gd`.
- Prologue Stage 3: fights start where you meet the enemy (battle
  transition, the room as the arena, every enemy joins, ambush / normal /
  caught), escaping to a door, the Victory screen (experience, items),
  losing sends you to the entrance, HP / pouch carry over, beaten enemies
  stay gone until a save point. Flat floor only.
- Prologue Stage 2: field enemies (patrols / guards, sight cones and
  circles, moving at the leader's pace, chases that give up), the Sneak
  key, the field swing (ambush / normal / caught; a placeholder message
  until Stage 3).
- Prologue Stage 1: New Game on the title screen (with its "this is a
  story" page), the field: leader and followers, the room camera with a
  set angle per room, cutaway walls, doors between rooms, stairs, the
  field's pause menu. Two grey-box test rooms.
- v1.0.0: the PS1 look for everyone and every arena, an animation for
  every move, knockdowns and ragdolls, sound and music, full controller
  support, Change Keys in the pause menu, camera and volume options, the
  slow-motion finale on the last enemy, a living title screen, a gorge
  past the Gale Maw's drop.
- README (after 1.0.0): new animated WebPs, a new title image
  (`title-v1.png`) and a controller column in Controls.

## Open / next

- **Waiting on Thiago:** feedback on the camp's lines (the guards'
  briefing, the attack, Albert's and Merlowe's reaction).
- **Prologue next: the rest of Floor 2** (see `prologue-design.md`, "as
  drawn"): the fight display before Aurora (no ground markers, a simple
  Command Bar showing only your own turn) and the treasure hunters' fight
  (Gritt, Vessa; Tamsin unconscious; one attack each, always missing; any
  damage or ~12 s of waiting ends it). Wyr only, for the whole Prologue.
- **Prologue next:** resting at the camp (healing) is still to come; the
  quartermaster already refills the pouch. The camp never respawns
  enemies. Stage 3b (height in fights) or Stage 4
  (interactables: chests, switches, NPCs, save points; set fights). See
  `prologue-design.md` for the order and the open questions (field music
  and the field battle theme, experience / levels, the field menu
  reference, the Automaton, the three sentries).
- Balance: Rounds 1-6 play easy (play-tests); waiting for Thiago's reports
  for Rounds 7-13 before a balance pass.
- From the play-test logs: "ai ledge steps" jitter in Round 5 (it also
  made the Mage lose Focus); the Round 4 report files counter damage
  under "Counter stance".
- Boss Rush: music is still silent after a defeat and after finishing
  the Boss Rush.
  Thiago wants 8-bit menu versions of tracks later (`Sfx.duck` already
  swaps to `<track>_8bit` if the file exists).
- A Windows build exported outside Godot on Thiago's PC lacks the exe's
  version details (no rcedit); exporting on his PC fixes it.
- Coryn's crash (game closed without an error mid-fight in Round 11, log
  cut off): likely the graphics driver. 1.0.1 moved Windows to Vulkan by
  default with a Direct3D 12 option; check whether it happens again.
- Backlog: Command List previews showing the real figures; Mage 2-element
  Art effects; Dragon AI positioning; Living Armor may be too easy;
  Lifeline use in sims; Mage Arts' own gameplay effects; Arcane Barrier /
  Teleport rework; a narrower dodge for Archer / Assassin; Shadowflare
  spike damage.
