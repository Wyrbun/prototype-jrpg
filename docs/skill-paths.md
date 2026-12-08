# Wyr's Skill Paths (built 5 Dec; Accessory Slots 6 Dec; every effect 7 Dec)

Thiago's design, as built in the Prologue. Names are placeholders for now. The source of truth is `scripts/field/skill_paths.gd`.

## The rules

- **Three paths per character:** Edge (Damage), Bulwark (Defense), Oath (Support). Only Wyr has paths. Albert and Merlowe are Prologue-only characters, so they get none and are greyed out.
- **Starting point:** Wyr begins with 1 point spent on Steadfast (Bulwark). It can't be refunded.
- **Points:** 51 in a whole game:
  - 1 from the start.
  - 33 from levels:
    - Lv 2–10: every level
    - Lv 12–30: every 2 levels
    - Lv 33–60: every 3 levels
    - Lv 70, 80, 90 and 99

    That's 19 by Lv 30, and the rest come slowly, so grinding pays off slowly.
  - 10 from bosses. The Haywire Automaton is the first.
  - 7 from clearing Hard dungeons for the first time (later).
- **Path size:** each path costs 23 points, 69 for all three, so nobody gets everything.
- **Accessory slots** (6 Dec): everyone starts with one. Each path has an Accessory Slot node on its main line, never on a fork, about 10 points in, so it can't be missed. Only two of them count, so three slots at most. Accessories are where passives that aren't on any path come from (see Equipment).
- **AP per turn:** each path holds +20, so taking all three would reach 90.
- **Forks:** three per path. You get one side only, and switching sides is free.
- **Respec:** any time, free. A refund takes that node and every node after it on its path.
- **Limits:** capstones cost 3 points. Stacking bonuses have caps, and refunds and speed-ups work once per turn.
- **The Prologue** gives about 6 points (Lv 2–5 and the boss). The only new Ability in reach is **Rampart**, by putting everything into Bulwark. Every node in reach works in fights.
- **Every node works in fights** (7 Dec), including the ones past the Prologue's reach. Notes on how some read in play: Retaliate's free Slash is the first Slash on the bar; Battle Rhythm makes the opening hit Perfect; Last Bastion and Unyielding step in for a hit that would take someone to 0 HP; Rally's AP comes when each ally's next turn starts; Vigil works on allies down within 3 m (not those who fell off the arena); Mending Wall clears burning, off balance, chilled or pinned.
- **Changed from the draft:** Rending Thrust now leaves the target Rent instead of lowering its Defence, because enemies have no Defence.

## Defense path: "Bulwark"

| # | Node | Pts | Effect |
|---|---|---|---|
| 1 | Steadfast *(starting point)* | 1 | Defence +2, max HP +5%. |
| 2 | Hold the Line | 1 | AP per turn +5. |
| 3 | Thick Hide | 1 | Defence +2, Resistance +2. |
| 4 | **Fork** | 1 | **Iron Brace:** While Wyr is Braced, allies within 3 m take 25% less damage too. **or** **Unshaken:** Defending against a Smash lets through 25% of the damage instead of 60%. |
| 5 | **Rampart** (new Ability) | 2 | 35 AP: Wyr plants their shield. For 2 of their turns, allies behind them (a 120° cone at their back) take 30% less damage. |
| 6 | Hold the Line II | 1 | AP per turn +5. |
| 7 | Sturdy | 1 | Max HP +8%. |
| 8 | **Fork** | 1 | **Retaliate:** A Parry while Braced makes Wyr's next Slash cost 0 AP (once per turn). **or** **Shield Wall+:** Shield Wall's barrier goes from 10% to 20% of max HP. |
| 9 | Guardian's Poise | 1 | Brace costs 10 AP instead of 20. |
| 10 | **Accessory Slot** | 1 | One more accessory slot. (Every path has one; two of them count at most.) |
| 11 | Hold the Line III | 1 | AP per turn +5. |
| 12 | Martyr's Call | 2 | While Taunt is up, each strike Wyr takes raises the party's max AP by 3 (at most +30 per Taunt). |
| 13 | Iron Will | 1 | Defence +3, Resistance +3. |
| 14 | **Fork** | 1 | **Holdfast:** Guard Strike's halt goes from 0.5 s to 0.8 s. **or** **Provoking Blow:** Guard Strike draws aggro for 2 turns instead of 1. |
| 15 | Bedrock | 1 | Defence +3. While Braced, Wyr can't be knocked back. |
| 16 | Hold the Line IV | 1 | AP per turn +5. |
| 17 | Unyielding | 2 | Once per fight, a hit that would knock Wyr down from above 25% HP leaves them at 1 HP. |
| 18 | **Capstone: Last Bastion** | 3 | Once per fight, when an ally would be knocked down, Wyr steps in and takes the hit at half damage. |

Total: 23 points.

## Damage path: "Edge"

| # | Node | Pts | Effect |
|---|---|---|---|
| 1 | Honed | 1 | Strength +2. |
| 2 | Quick Hands | 1 | AP per turn +5. |
| 3 | Keen Edge | 1 | Perfect hits do 10% more damage (on top of Luck's bonus). |
| 4 | **Fork** | 1 | **Follow Through:** A Thrust straight after a Slash on the Command Bar costs 10 AP instead of 15. **or** **Rending Thrust:** Thrust leaves the target Rent for 2 of its turns: the party's hits on it do 5% more damage per Rent (stacks 3 times). |
| 5 | Quick Hands II | 1 | AP per turn +5. |
| 6 | Momentum | 2 | Each Perfect in a combo adds 5% damage to the rest of that combo (at most +40%). |
| 7 | Honed II | 1 | Strength +3. |
| 8 | **Fork** | 1 | **Executioner:** 30% more damage to enemies under 30% HP. **or** **Sunder:** Smash and Crusader's Edge also fill 25% of a Stagger bar. |
| 9 | Swift Feet | 1 | Speed +0.5. |
| 10 | **Accessory Slot** | 1 | One more accessory slot. (Every path has one; two of them count at most.) |
| 11 | Quick Hands III | 1 | AP per turn +5. |
| 12 | **Blade Oath** (new Ability) | 2 | 30 AP: the next Art Wyr plays this turn costs 10 AP less and can't be Countered. |
| 13 | Unbroken Line | 1 | If every hit of Crusader's Edge is Perfect, 20 AP comes back (once per turn). |
| 14 | **Fork** | 1 | **Heavy Hand:** Smash always knocks back, 6 m instead of 4. **or** **Clean Cuts:** Double Slash gets a third, lighter hit (0.6x). |
| 15 | Honed III | 1 | Strength +3, Luck +1. |
| 16 | Quick Hands IV | 1 | AP per turn +5. |
| 17 | Battle Rhythm | 2 | A Parry makes the first hit of Wyr's next combo Perfect by itself (once per turn). |
| 18 | **Capstone: Relentless** | 3 | After a combo where every hit was Perfect, Wyr's next turn comes 25% sooner (with Haste, at most 40% sooner). |

Total: 23 points.

## Support path: "Oath"

| # | Node | Pts | Effect |
|---|---|---|---|
| 1 | Kind Heart | 1 | Magic +2 (Light Heal grows with Magic). |
| 2 | Shared Breath | 1 | AP per turn +5. |
| 3 | Guarding Light | 1 | Light Heal also heals the ally with the lowest HP by 50% of what it healed Wyr. |
| 4 | **Fork** | 1 | **Wide Guard:** Taunt's guard covers allies within 4.5 m instead of 3 m. **or** **Cover:** Wyr's Block and Parry cover an ally within 2 m even without Taunt. |
| 5 | Shared Breath II | 1 | AP per turn +5. |
| 6 | **Rally** (new Ability) | 2 | 30 AP: allies within 6 m get 10 more AP on their next turn. |
| 7 | Steady Soul | 1 | Resistance +3, Magic +2. |
| 8 | **Fork** | 1 | **Vigil:** Light Heal lifts a downed ally within 3 m back up at 10% HP (once per fight for each ally). **or** **Shared Brace:** Brace also lands on the nearest ally. |
| 9 | Warm Hands | 1 | Light Heal heals 25% of max HP instead of 20%. |
| 10 | **Accessory Slot** | 1 | One more accessory slot. (Every path has one; two of them count at most.) |
| 11 | Shared Breath III | 1 | AP per turn +5. |
| 12 | Banner | 2 | While Wyr is standing, the party's Perfects raise max AP by 2 more. |
| 13 | **Fork** | 1 | **Mending Wall:** Shield Wall's barrier also clears one ailment. **or** **Lasting Wall:** Shield Wall's barrier stays until it's broken. |
| 14 | Watchful | 1 | Resistance +3. Taunt lasts 1 more turn. |
| 15 | Shared Breath IV | 1 | AP per turn +5. |
| 16 | Second Oath | 2 | A Potion Wyr gives an ally also heals Wyr by half as much. |
| 17 | Steady Soul II | 1 | Resistance +3, Magic +3. |
| 18 | **Capstone: Sworn Shield** | 3 | Allies within 3 m of Wyr always take 15% less damage. |

Total: 23 points.

## Combos to watch (game-breaking on purpose, but hard to reach)

- **Martyr's Call + Banner + Taunt:** max AP climbs fast while Wyr tanks.
- **Momentum + Unbroken Line + Relentless:** a Wyr who lands every hit Perfect gets more turns, AP back and big damage.
- **Guarding Light + Vigil + Kind Heart:** Light Heal becomes a party heal and a revive.

## The window

- **Getting there:** a Skills row in the field menu, under Arts.
- **Layout:** Wyr's shield emblem on the left, with the three paths fanning out to the right in muted red, blue and green.
- **Nodes:** small diamonds, bigger for 2 and 3 points. A new Ability has a dot inside and a capstone has a ring around it. A fork splits into a Y.
- **States:** taken nodes glow, the nodes you can take next pulse, and the rest stay dim.
- **Side panel:** the selected node, its cost and effect, and whether it can be taken. Refusals show in red.
- **Controls:** arrows move, and up/down also pick a fork's side. Confirm takes a node, Tab refunds it, and Esc closes the window.
- **Opening animation:** the very first time, the paths draw out from the emblem and the taken nodes light up one by one (2.6 s; any key skips it). After that, a quick 0.55 s version plays.
