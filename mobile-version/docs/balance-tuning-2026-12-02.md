# Balance tuning — 2026-12-02 (DNG-39; DNG-37 measured, rejected)

Measurements behind the OpenSpec change `balance-tuning-3`. Method and noise levels follow `docs/balance-tuning-2026-12-01.md` and `docs/attack-selection-2026-12-02.md`: differences below about **0.5 run** for level 2, **1 run** for level 10, **3 points** for an overall rate and **8–10 points** inside a level band are noise (combat rolls use the global RNG, so any rule change reshuffles every later roll). In this round the default build's level-1 band moved by 13 points with no rule touching level 1, so read the band columns with care.

## Final values

| Ticket | Rule | Before | After |
|---|---|---|---|
| DNG-39 | Heavy Attack damage / energy / mana | 5 / 2 / 3 | **4** / 2 / **0** |
| DNG-39 | Heavy Attack `strength_bonus_multiplier` (new field) | (1) | **2** |
| DNG-39 | Heavy Attack `armor_piercing` (new field) | 0 | **10** |
| DNG-39 | Arcane Spark damage / energy / mana | 4 / 1 / 3 | **2** / 1 / **2** |
| DNG-39 | Arcane Spark `armor_piercing` | 0 | **10** |

DNG-37 changes nothing: both options measured in section 1 were rejected by the owner (see below).

Unchanged: Strike (3 damage, 1 energy), Aimed Strike (2 damage, 1 energy, accuracy 5), critical values of every attack, monster stats.

**Armour piercing (DNG-39).** `armor_piercing` is an optional attack field like `accuracy_bonus`: the armour roll counts `max(0, defender armour − piercing)`, so it only helps against armoured defenders and never touches the dodge roll. `strength_bonus_multiplier` (default 1) multiplies the Strength damage bonus: Heavy Attack deals 2 × Strike − 2 at every Strength (4 at Strength 3, 10 at 9, 16 at 15), so it stays close to two Strikes as the player levels up instead of falling further behind.

## 1. DNG-37: refund (b) against cheaper rounds (c)

`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>` (400 runs per row), same seed and settings as the previous tunings. Each candidate ran from its own copy of the project with only that rule changed (the Heavy Attack / Arcane Spark values were the old ones). Bands = share of runs completed at player levels 1 / 2–4 / 5–9 / 10+.

- **(b)** refund 1 energy when the player's armour blocks the monster's reply (a "Blocked" counterattack, not a dodge), at most 2 per monster (`b2`).
- **(c)** armor guard: each 6 points of current armour make one fight round per monster cost 1 energy less, at most 3 per monster (`c 6×3`); also tried with at most 5 (`c 6×5`).

| Allocation | Rule | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | Bands completed |
|---|---|---|---|---|---|---|---|---|
| tank | baseline | 3.5 / 10.7 / 29.2 / — | 5.3 | 6.3 % | 49.3 % | 44.5 % | 0.0 % | 20 / 7 / 0 / — |
| tank | (b) refund, cap 2 | 2.7 / 7.6 / 19.1 / — | 6.2 | 8.7 % | 50.7 % | 40.5 % | 0.0 % | 30 / 16 / 0 / — |
| tank | (c) 6×3 | 3.4 / 8.6 / 20.8 / — | 6.3 | 8.7 % | 47.7 % | 43.3 % | 0.3 % | 29 / 14 / 1 / — |
| tank | (c) 6×5 | identical to 6×3 (the tank never has 4 rounds) | | | | | | |
| armored | baseline | 3.4 / 8.4 / 16.9 / — | 8.7 | 11.7 % | 59.8 % | 28.0 % | 0.5 % | 24 / 24 / 3 / — |
| armored | (b) refund, cap 2 | 2.6 / 6.5 / 12.3 / 31.4 | 11.5 | 19.8 % | 63.0 % | 16.8 % | 0.3 % | 62 / 49 / 8 / 0 |
| armored | **(c) 6×3** | 2.6 / 7.0 / 12.9 / **26.9** | **12.8** | **24.5 %** | 64.0 % | **11.5 %** | 0.0 % | 54 / 43 / 26 / 3 |
| armored | (c) 6×5 | 2.7 / 6.5 / 12.1 / 27.2 | 13.3 | 28.5 % | 59.5 % | 11.5 % | 0.5 % | 59 / 57 / 24 / 6 |
| balanced | baseline | 3.3 / 6.8 / 11.2 / 20.6 | 18.1 | 71.5 % | 25.5 % | 1.8 % | 1.3 % | 30 / 77 / 80 / 72 |
| balanced | (b) refund, cap 2 | 2.5 / 6.1 / 10.8 / 20.3 | 18.3 | **82.3 %** | 15.3 % | 0.8 % | 1.8 % | 64 / 92 / 80 / 82 |
| balanced | (c) 6×3 | 3.3 / 6.8 / 11.7 / 21.2 | 18.4 | 73.0 % | 23.7 % | 2.3 % | 0.8 % | 27 / 79 / 77 / 77 |
| default | baseline | 2.6 / 6.5 / 10.7 / 20.6 | 18.5 | 80.0 % | 18.0 % | 0.8 % | 1.3 % | 46 / 81 / 81 / 84 |
| default | (b) refund, cap 2 | 2.6 / **5.6** / 10.2 / 19.8 | 18.7 | 81.8 % | 16.3 % | 0.3 % | 1.8 % | 50 / **95** / 81 / 81 |
| default | (c) 6×3 | identical to the baseline, action for action | | | | | | |

Reading:

**Owner decision (2026-12-02): both options rejected.** Tying the energy cost of a fight to armour does not make sense to the owner, so neither (b) nor (c) is in the game; the armor guard (c), which had been implemented, was removed again. DNG-37 stays open: a different idea (for example armour lowering the energy spent walking) may be measured later under that ticket. The measurements below are kept as a record.

- **(c) was the technical pick.** It is the better fix for the Armor-leaning build and does nothing to the others. `armored` completes 24.5 % of its dungeons (11.7 %), runs out of energy in 11.5 % of its runs (28.0 %) and reaches level 10 after 26.9 runs (never before); balanced is at 71.5–73 %, so it is clearly closer without being dominant. The default build is untouched (armour 5, no cheaper round; the 400 runs are identical to the action) and balanced moves only within noise (+1.5 points; the few changes come from Knights, whose automatic armour reaches 7 at level 12).
- **(b) was the weaker option.** A refund triggers on every blocked monster hit, and every build blocks some (default 32 %, armored 57 % of rounds), so it is a general energy buff with a small Armor tilt: balanced completion +10.8 points, default level 3 a run earlier and its level 2–4 band +14 points, both beyond noise. It also helped `armored` less than (c) (19.8 % completed, 16.8 % out of energy).
- **Cap 3 vs 5:** no difference for the tank (its armour stays below 24 while it stalls around level 6); `armored` gains 4 points with cap 5, within noise. Cap 3 kept a ceiling for high-armour Knights (4 armour per point).
- **The pure tank is still not viable.** (c) and (b) both help it a little (level 5 after ~20 runs instead of 29, completion 6 → 9–10 %), but it still runs out of energy in 43 % of its runs and completes 0–1 % at levels 5–9. With Strength 3 it lands too few blows on level 5+ monsters: its fights are long because it cannot kill, which no energy rule fixes without making Armor the best damage stat. The previous doc already proposed treating "an Armor-leaning mixed build is viable" as the target; `armored` now meets it.

## 2. DNG-39: matchups

`tools/attack_matchups.gd` now compares every unlocked attack (it was Strike against Aimed Strike), can give the player a class (`class=mage`), overrides any attack number (`heavy_attack.damage=4`) and reports the **mix share**: the expected share of the best mix's rounds spent on each attack. 200 generated monsters per template, seed 1; the player is the playtest bot's `default` build at that level. "Best alone" = the attack needing the least expected energy per kill on its own.

**Before (old values):**

| Level | Mix share Strike / Aimed / Heavy / Spark | Best alone |
|---|---|---|
| 5 | 55 / 45 / 0 / — | Aimed: Bat, Goblin, Rat · Strike: the other 7 |
| 7 | 33 / 67 / 0 / — | Aimed: 6 fast monsters · Strike: Scorpion, Spider, Golem, Snake |
| 10 | 29 / 71 / 0 / — | Aimed: 7 · Strike: Scorpion, Golem, Snake |
| 13 | 13 / 87 / 0 / — | Aimed: 9 · Strike: Golem |
| 10, Mage | 12 / 51 / 0 / 37 | Aimed: 6 · Spark: Scorpion, Spider, Golem, Snake |
| 13, Mage | 6 / 62 / 0 / 32 | Aimed: 7 · Spark: Scorpion, Golem, Snake |

Heavy Attack is never in the best mix: 5 + Strength bonus for 2 energy is always less damage per energy than Strike. Arcane Spark (4 + bonus for 1 energy) beats Strike everywhere and takes a third of a Mage's rounds, paid with mana a Rest needs.

**After (final values):**

| Level | Mix share Strike / Aimed / Heavy / Spark | Best alone |
|---|---|---|
| 5 | 49 / 37 / 14 / — | Aimed: Bat, Goblin, Rat · Strike: the other 7 |
| 7 | 28 / 47 / 25 / — | Aimed: 6 · Strike: Spider, Golem, Snake · **Heavy: Scorpion** |
| 10 | 26 / 51 / 23 / — | Aimed: 7 · Strike: Snake · **Heavy: Scorpion, Golem** |
| 13 | 12 / 69 / 18 / — | Aimed: 9 · Strike: Golem |
| 10, Mage | 23 / 43 / 23 / 11 | Aimed: 7 · Strike: Snake · **Spark: Scorpion, Golem** |
| 13, Mage | 11 / 61 / 19 / 9 | Aimed: 8 · **Spark: Scorpion, Golem** |

Level 10, energy per kill (default build, Strength 14):

| Monster (avg armour, dodge) | Strike (8 dmg) | Aimed (7) | Heavy (14, 2 energy) | Best mix | Mix share Strike / Aimed / Heavy |
|---|---|---|---|---|---|
| Golem (8.8, 10 %) | 5.86 | 6.14 | **5.56** | 5.04 | 27 / 18 / 55 % |
| Giant Scorpion (8.9, 13 %) | 5.67 | 6.00 | **5.52** | 4.89 | 30 / 17 / 54 % |
| Snake (5.6, 13 %) | **5.24** | 5.45 | 5.63 | 4.77 | 33 / 31 / 36 % |
| Bat (5.7, 32 %) | 5.56 | **4.71** | 5.97 | 4.53 | 10 / 88 / 2 % |

Each attack now has its own matchups: **Aimed Strike** fast monsters, **Strike** the slow lightly armoured ones (Snake, Spider, levels 5–7 Golem), **Heavy Attack** the armoured ones (Giant Scorpion, Golem) from level 7, and for a Mage **Arcane Spark** takes the armoured ones for 1 energy and 2 mana. From level 13 monsters are fast enough that Aimed Strike wins most matchups (as in the previous doc).

Candidates for Heavy Attack (mix share at levels 5 / 7 / 10 / 13, Heavy's best-alone monsters at 7 and 10):

| Candidate (energy 2, mana 0) | Heavy mix share | Heavy best alone (L7 · L10) | Notes |
|---|---|---|---|
| 6 dmg, ×2 Strength, pierce 6 | 15–75 % | Golem, Scorpion, Snake… | equal to two Strikes plus piercing: Strike's share falls to 1–10 %, rejected |
| 5 dmg, ×2, pierce 8 (first candidate) | 28 / 36 / 34 / 23 | Scorpion, Golem · Scorpion, Golem | measured in play, too strong (section 3) |
| **4 dmg, ×2, pierce 10 (chosen)** | 14 / 25 / 23 / 18 | Scorpion · Scorpion, Golem | |
| 4 dmg, ×2, pierce 8 | 14 / 25 / 21 / 18 | Scorpion · Golem | 12 and 14 equal 10 (monster armour rarely exceeds 10) |
| 5 dmg, ×1 (old) + any piercing | 0 | — | the single Strength bonus falls behind from level 5 |

Candidates for Arcane Spark (level-10 Mage, with the chosen Heavy Attack): 2 damage with piercing 10 (chosen) takes Golem and Scorpion and 11–14 % of the rounds; 3 damage + piercing beats Strike against 8 of 10 monsters (Strike's share 0–1 %); a high critical chance (threshold 13–17) wins every matchup; accuracy instead of piercing overlaps Aimed Strike and wins 8–10 monsters. Mana 2 instead of 3: a Rest (5 mana) now pays for 2.5 Sparks, and the bot's two-Rest reserve leaves room for one Spark at 12 mana.

## 3. Pacing (playtest bot, 400 runs)

"final" = the values shipped: DNG-39 only, no armor guard (re-measured after the guard was removed; `runs=40 games=10 seed=1`).

| Allocation | Rules | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died | Bands completed |
|---|---|---|---|---|---|---|---|---|
| default | before | 2.6 / 6.5 / 10.7 / 20.6 | 18.5 | 80.0 % | 18.0 % | 0.8 % | 1.3 % | 46 / 81 / 81 / 84 |
| default | DNG-39 alone, Heavy 5 / pierce 8 | 2.9 / 6.6 / 11.3 / 19.9 | 18.8 | 86.5 % | 10.8 % | 1.3 % | 1.5 % | 48 / 82 / 93 / 91 |
| default | **final** | 3.0 / 6.6 / 11.1 / 20.7 | 18.5 | **82.5 %** | 14.8 % | 1.3 % | 1.5 % | 40 / 85 / 85 / 87 |
| balanced | before | 3.3 / 6.8 / 11.2 / 20.6 | 18.1 | 71.5 % | 25.5 % | 1.8 % | 1.3 % | 30 / 77 / 80 / 72 |
| balanced | DNG-39 alone, Heavy 5 / pierce 8 | 3.1 / 6.9 / 11.4 / 20.9 | 18.6 | 83.0 % | 14.2 % | 1.3 % | 1.5 % | 35 / 76 / 92 / 90 |
| balanced | **final** | 2.9 / 6.4 / 11.0 / 20.9 | 18.6 | **83.5 %** | 13.5 % | 0.8 % | 2.3 % | 41 / 85 / 82 / 90 |
| armored | before | 3.4 / 8.4 / 16.9 / — | 8.7 | 11.7 % | 59.8 % | 28.0 % | 0.5 % | 24 / 24 / 3 / — |
| armored | Heavy 5 / pierce 8 + armor guard (rejected) | 3.1 / 6.7 / 13.0 / 26.9 | 13.0 | 24.3 % | 65.5 % | 10.0 % | 0.3 % | 45 / 44 / 24 / 4 |
| armored | final values + armor guard (rejected) | 3.0 / 6.7 / 12.9 / 26.8 | 12.9 | 26.3 % | 62.7 % | 10.5 % | 0.5 % | 47 / 49 / 26 / 5 |
| armored | **final** | 3.5 / 8.2 / 17.0 / — | 8.7 | **11.7 %** | 60.8 % | **27.5 %** | 0.0 % | 29 / 23 / 3 / — |
| tank | before | 3.5 / 10.7 / 29.2 / — | 5.3 | 6.3 % | 49.3 % | 44.5 % | 0.0 % | 20 / 7 / 0 / — |
| tank | Heavy 5 / pierce 8 + armor guard (rejected) | 2.8 / 7.8 / 21.7 / — | 6.2 | 10.2 % | 47.2 % | 42.3 % | 0.3 % | 50 / 14 / 1 / — |
| tank | final values + armor guard (rejected) | 2.9 / 7.6 / 20.0 / — | 6.3 | 10.0 % | 45.8 % | 44.0 % | 0.3 % | 41 / 16 / 0 / — |
| tank | **final** | 4.1 / 11.8 / 28.5 / — | 5.7 | **6.5 %** | 52.0 % | 41.0 % | 0.3 % | 22 / 7 / 0 / — |

Attack uses (whole 400 runs):

| Allocation | Before: Strike / Aimed / Heavy / Spark | Final: Strike / Aimed / Heavy / Spark |
|---|---|---|
| default | 4 275 / 9 335 / 0 / 306 | 3 870 / 7 798 / **1 022** / 121 |
| balanced | 5 837 / 8 317 / 0 / 337 | 4 926 / 6 097 / **1 725** / 223 |
| armored | 4 020 / 3 721 / 0 / 0 | 3 575 / 2 861 / **598** / 0 |
| tank | 6 993 / 1 521 / 0 / 0 | 6 933 / 1 406 / **90** / 0 |

Reading:

- **Level pacing does not move:** level 10 after 20.7 / 20.9 runs (20.6 / 20.6 before), level after 40 runs 18.5 / 18.6 (18.5 / 18.1), level 2 +0.4 / −0.4 run (noise: nothing changed at level 1 for these builds).
- **Completion rises:** default +2.5 points (noise), balanced +12.0 points, mostly at levels 5–9 (default 81 → 85 %, balanced 80 → 82 %) and 10+ (84 → 87 %, 72 → 90 %). Retreats fall (18.0 → 14.8 %, 25.5 → 13.5 %): Heavy Attack kills armoured monsters in fewer rounds, so the player takes fewer counterattacks and turns back hurt less often. Deaths stay at 1.5–2.3 % (1.3 % before; noise level).
- **The first Heavy Attack candidate (5 damage, piercing 8) was stronger:** default 86.5 %, balanced 83.0 % and levels 5–9 at 92–93 % completed, which would undo the DNG-28 tuning (target about 70 % at levels 5–9). Dropping one damage point and raising piercing to 10 keeps the armoured-monster niche and cuts Heavy Attack's mix share by a third.
- **Heavy Attack is used:** 1 022–1 725 times per 400 runs for the mixed builds (never before). **Arcane Spark** is used less (121–223, was 306–337) and costs 2 mana instead of 3, so Sparks take about 74 % less mana from Rest (918 → 242 mana in the default runs).
- **Armor builds are back where they were (DNG-37 not fixed):** without the rejected armor guard, `armored` completes 11.7 % (11.7 % before) and runs out of energy in 27.5 % of its runs (28.0 %); `tank` 6.5 % and 41.0 % (6.3 %, 44.5 %), all within noise. DNG-39 alone does not help them: Heavy Attack is used 598 / 90 times. The rows "+ armor guard (rejected)" show what option (c) gave on top of DNG-39 (`armored` 26.3 % completed, 10.5 % out of energy); they are kept as a record only. (One `tank` run in 400 was stuck by a level-1 map with no path, `no_path@L1`; map generation, unrelated to this change.)

## 4. Regression gate (`tests/verify_balance.gd`)

12 runs × 6 games, seed 11, default allocation. Thresholds unchanged (completed ≥ 15 %, died ≤ 15 %, level 2 within 10 runs, no stuck run, no game over).

| | Completed | Died | Out of energy | Runs to L2 |
|---|---|---|---|---|
| Before (attack-selection doc) | 66.7 % | 1.4 % | 1.4 % | 2.8 |
| Final | 75.0 % | 0.0 % | 4.2 % | 2.5 |

## 5. Player-visible texts

| Where | English | Spanish (voseo) |
|---|---|---|
| Heavy Attack / Arcane Spark button note | −10 armor | −10 armadura |

Every attack button's cost line fits its half-width button on a 390 px wide screen (`tests/verify_armor_and_attacks.gd`). The Armor help (`STAT_ARMOR_HELP`) is unchanged.

## 6. Notes and limits

- One bot personality; it picks attacks by expected energy per kill.
- The matchup tool ignores mana and the monster's replies; the pacing runs include both.
- Open (DNG-37): Armor-leaning builds still end many runs out of energy (section 3); the owner rejected both fight-energy options and may consider a walking-energy idea later.
- Open: the pure `tank` build (no Strength) stays non-viable; the mixed builds complete more dungeons at levels 5–9 than the DNG-28 target. If the owner wants levels 5–9 back near 80 %, the knob is `DungeonGenerator.mid_monster_points_per_level` (2.75 now; `tools/playtest.gd mid_monster_points=3.0`), not measured here.

## Reproduce

```bash
G=~/.local/opt/godot/Godot_v4.7.2-stable_linux.x86_64
$G --headless --path . -s res://tools/attack_matchups.gd -- samples=200 levels=5,7,10,13
$G --headless --path . -s res://tools/attack_matchups.gd -- samples=200 levels=10,13 class=mage
# Candidates: heavy_attack.damage=5 heavy_attack.armor_piercing=8 arcane_spark.damage=3 ...
for a in default balanced tank armored; do
  $G --headless --path . -s res://tools/playtest.gd -- runs=40 games=10 seed=1 dir=user://bt3_$a allocation=$a
done
```

Option (b) was measured with a temporary refund in `CombatRules.attack_monster()` and option (c) with the armor guard (`armor_per_free_round=` / `free_round_cap=` playtest overrides); both were removed after the owner rejected them. The "before" rows ran from a copy of the code before this change.
