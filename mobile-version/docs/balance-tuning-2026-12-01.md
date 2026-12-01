# Balance tuning — 2026-12-01 (DNG-26, DNG-27, DNG-28, DNG-32)

Measurements behind the OpenSpec change `balance-tuning-2`. The four changes were approved by the owner after the DNG-15 progression check (`docs/progression-check-2026-11-26.md`). Each change was measured alone against the same baseline, then all four together, and two values were tuned where the combination missed a target.

## Final values

| Ticket | Rule | Before | After |
|---|---|---|---|
| DNG-26 | XP to leave level 1 (`FIRST_LEVEL_EXPERIENCE_THRESHOLD`) | 100 | **70** (level 2 still ends at 200, level 10 at 1000) |
| DNG-27 | Armor per allocated point (`STAT_GROWTH["armor"]`) | 1 | **2** |
| DNG-27 | Class armor per point (Mage / Thief / Knight) | 1 / 1 / 2 | **1 / 2 / 4** |
| DNG-28 | Monster scaling points per level, monster levels 5–9 (`mid_monster_points_per_level`) | 2.0 | **2.75** (owner proposal 2.5, tuned) |
| DNG-32 | Treasure success run XP (`QUEST_REWARD_EXPERIENCE`) | 5 | **12** (level-scaled 10 + 2 × level measured, dropped) |
| DNG-32 | Treasure success energy refill (`QUEST_REWARD_ENERGY_PERCENT`) | 0 | **10 %** of maximum energy |
| DNG-32 | Trap chance / damage | d20 < 10 / 2 life | unchanged |

Unchanged: monster armor growth stays at +1 per point (see DNG-27), levels up to 4 and from 10 keep 2 monster points per level.

## Method

- Tool: `tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>` (10 games × 40 runs = 400 runs per row; the DNG-15 check used 6 games). Same seed and settings for every row. Each candidate ran from its own copy of the project with only that rule changed.
- Allocations: `default` (the sensible mixed player that `tests/verify_balance.gd` measures), `balanced`, `strength`, `tank` (Life/Armor/Energy, no Strength), and the new `armored` (the tank order with Strength in place of the second Life point).
- New bot counters (they observe only, the bot plays the same): per fight round, whether the player's attack was **blocked** by armour (a miss, not a dodge), whether the monster's reply was blocked, and whether **both** were. Also treasures opened and how many were traps.
- Columns: "Runs to L2 / L3 / L5 / L10" is the average number of finished runs before first reaching that level (— = not reached in 40 runs). "Level after 40" is the average level after 40 runs. Rates are shares of all runs; band rows are runs started at that player level.
- **Noise.** Combat rolls use the global RNG, so any rule change reshuffles every later roll. The same baseline with `seed=2` gave: L2 after 3.8 runs (seed 1: 4.3), L10 after 23.6 (23.3), 76.0 % completed (74.0 %), L5–9 completion 83.5 % (91.8 %), L1 completion 57.9 % (37.2 %). Treat differences below about **0.5 run** for L2, **1 run** for L10, **3 points** overall and **8–10 points** inside a level band as noise. A change with no effect gives identical numbers (the `strength` build never buys Armor, and `c2_strength` matches `base_strength` to the action).

## 1. Baseline (current rules)

| Allocation | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died |
|---|---|---|---|---|---|---|
| default | 4.3 / 8.1 / 13.5 / 23.3 | 16.5 | 74.0 % | 21.3 % | 3.3 % | 1.5 % |
| balanced | 5.1 / 8.2 / 14.2 / 24.7 | 16.3 | 73.3 % | 21.5 % | 2.3 % | 3.0 % |
| strength | 5.6 / 9.6 / 17.6 / 38.3 | 8.9 | 17.5 % | 56.0 % | 3.3 % | 19.5 % |
| tank | 5.8 / 11.1 / 29.6 / — | 5.1 | 6.0 % | 54.8 % | 38.8 % | 0.5 % |
| armored | 5.7 / 9.7 / 18.0 / — | 8.3 | 12.8 % | 63.5 % | 22.8 % | 1.0 % |

| default by band | Runs | Completed | Retreated | Out of energy | Died | XP/run | Both blocked | Player blocked |
|---|---|---|---|---|---|---|---|---|
| L1 | 43 | 37.2 % | 53.5 % | 7.0 % | 2.3 % | 25.9 | 18.6 % | 40.8 % |
| L2–4 | 92 | 66.3 % | 29.3 % | 3.3 % | 1.1 % | 34.7 | 16.4 % | 36.5 % |
| L5–9 | 98 | 91.8 % | 7.1 % | 0.0 % | 1.0 % | 50.7 | 13.3 % | 30.1 % |
| L10+ | 167 | 77.2 % | 16.8 % | 4.2 % | 1.8 % | 59.8 | 7.8 % | 20.7 % |

## 2. Each change alone (default allocation, plus balanced)

| Candidate | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Out of energy | Died | L1 / L2–4 / L5–9 / L10+ completed | L10+ XP/run |
|---|---|---|---|---|---|---|---|
| Baseline | 4.3 / 8.1 / 13.5 / 23.3 | 16.5 | 74.0 % | 3.3 % | 1.5 % | 37 / 66 / 92 / 77 % | 59.8 |
| DNG-26: L1 = 70 XP | **3.3** / 7.4 / 12.7 / 22.9 | 16.9 | 77.5 % | 1.5 % | 2.0 % | 36 / 78 / 92 / 77 % | 61.7 |
| DNG-27: Armor +2 | 4.7 / 8.1 / 13.6 / 24.0 | 16.6 | 75.7 % | 3.0 % | 0.8 % | 32 / 69 / 93 / 81 % | 63.3 |
| DNG-28: levels 5–9 at 2.5 | 5.0 / 8.5 / 14.1 / 24.8 | 16.1 | 68.3 % | 2.5 % | 3.3 % | 26 / 65 / **87** / 71 % | 58.5 |
| DNG-32: treasure 10 + 2 × level XP, +10 % energy | 3.7 / 6.8 / 11.3 / **19.2** | **21.0** | 75.7 % | 2.0 % | 3.8 % | 41 / 83 / 91 / 74 % | **109.2** |
| DNG-32: treasure 12 XP, +10 % energy (chosen) | 4.0 / 6.7 / 11.7 / 20.9 | 18.3 | 80.0 % | 0.3 % | 3.0 % | 38 / 81 / 94 / 81 % | 72.9 |

| Candidate (balanced) | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Died | L5–9 completed |
|---|---|---|---|---|---|
| Baseline | 5.1 / 8.2 / 14.2 / 24.7 | 16.3 | 73.3 % | 3.0 % | 88.6 % |
| DNG-26 | 3.6 / 8.4 / 13.2 / 23.3 | 16.5 | 72.0 % | 1.5 % | 88.1 % |
| DNG-27 | 6.2 / 9.6 / 15.0 / 24.9 | 16.2 | 70.8 % | 3.5 % | 89.9 % |
| DNG-28 (2.5) | 5.2 / 8.6 / 14.1 / 25.2 | 15.7 | 65.8 % | 2.3 % | 79.3 % |
| DNG-32 (10 + 2 × level) | 4.6 / 7.2 / 12.2 / 20.1 | 21.2 | 74.8 % | 2.5 % | 89.9 % |
| DNG-32 (12 flat, chosen) | 4.1 / 6.7 / 11.2 / 20.5 | 18.4 | 78.0 % | 1.5 % | 82.8 % |

Reading, change by change:

- **DNG-26** does what it should: level 2 comes a run earlier (4.3 → 3.3; balanced 5.1 → 3.6) and level 10 does not move beyond noise (23.3 → 22.9). Level 3 moves only 0.7 run, because the second level now needs 130 XP instead of 100.
- **DNG-27** has no measurable effect on the mixed builds (they put 1 point in 8 or 1 in 6 into Armor). For the Armor builds see section 4.
- **DNG-28 at 2.5** lowers L5–9 completion only from 92 % to 87 % (balanced 89 → 79 %). The owner's target is about 70 %.
- **DNG-32 with level-scaled XP** makes treasures worth it at level 1 (L1 XP/run 25.9 → 32.1), but monster XP does not grow with level and dungeons from level 10 hold 3 treasures, so XP per run from level 10 almost doubles (59.8 → 109.2) and level 10 comes 4 runs earlier. That breaks "later pacing unchanged". The flat 12 XP reward chosen in section 3 still speeds pacing, less: XP per run from level 10 rises from 60 to 73 and level 10 comes about 2.5 runs earlier (23.3 → 20.9; balanced 24.7 → 20.5). Each treasure success is worth 7 XP more and a level-10 dungeon has 3 treasures.

## 3. All four together, and the tuning

| Combination (default) | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Out of energy | Died | L5–9 completed / died | L10+ completed / died | L10+ XP/run |
|---|---|---|---|---|---|---|---|---|
| Baseline | 4.3 / 8.1 / 13.5 / 23.3 | 16.5 | 74.0 % | 3.3 % | 1.5 % | 91.8 / 1.0 % | 77.2 / 1.8 % | 59.8 |
| As proposed (70 XP, +2, 2.5, 10 + 2 × level) | 3.1 / 6.8 / 11.4 / **18.9** | 21.7 | 74.8 % | 0.8 % | 3.5 % | **86.7** / 1.3 % | 74.9 / 5.2 % | **118.9** |
| level-scaled treasure, 5–9 at 3.0 | 2.8 / 7.0 / 11.5 / 20.7 | 20.7 | 62.3 % | 2.0 % | 5.5 % | 57.6 / 3.3 % | 61.7 / 8.3 % | 107.9 |
| level-scaled treasure, 5–9 at 3.5 | 2.9 / 6.5 / 11.3 / 22.0 | 20.0 | 61.8 % | 2.0 % | 4.8 % | 37.4 / 9.3 % | 72.2 / 5.0 % | 110.0 |
| level-scaled treasure, 5–9 at 4.0 | 3.1 / 7.0 / 11.5 / 23.7 | 19.6 | 52.8 % | 1.5 % | 6.5 % | 23.0 / 13.1 % | 70.6 / 5.5 % | 110.9 |
| treasure 12 flat, 5–9 at 2.5 | 2.8 / 6.9 / 11.5 / 21.2 | 18.3 | 77.8 % | 1.3 % | 2.0 % | 79.4 / 1.0 % | 81.9 / 2.1 % | 74.7 |
| treasure 12 flat, 5–9 at 3.0 | 2.9 / 6.6 / 11.4 / 22.9 | 17.4 | 66.8 % | 1.0 % | 3.3 % | 53.9 / 5.2 % | 72.5 / 2.9 % | 70.6 |
| **Chosen: treasure 12 flat, 5–9 at 2.75** | **3.2 / 6.5 / 11.4 / 20.8** | **18.6** | 74.8 % | 0.8 % | 2.5 % | **76.6 / 1.1 %** | 77.6 / 3.1 % | 73.4 |

| Chosen, balanced | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Died | L5–9 completed / died |
|---|---|---|---|---|---|
| Baseline | 5.1 / 8.2 / 14.2 / 24.7 | 16.3 | 73.3 % | 3.0 % | 88.6 / 2.9 % |
| As proposed | 3.4 / 7.3 / 11.9 / 20.1 | 21.2 | 72.8 % | 2.8 % | 80.5 / 2.4 % |
| **Chosen** | **3.5 / 7.4 / 12.4 / 22.2** | **17.9** | 69.5 % | 3.3 % | **71.4 / 1.0 %** |

Why the two tuned values:

- **Treasure XP: flat 12 instead of 10 + 2 × level.** The goal of DNG-32 is that a success is clearly worth the trap. 12 XP is 2.4 times the old reward and about two monster kills (monsters give 4 or 8), and the energy refill pays back the opening cost with interest. A flat reward follows the rest of the XP economy (monster XP and the completion bonus are flat too). The level-scaled reward was the source of the "level 10 four runs earlier" result above. With 12 flat, XP per run from level 10 is 73 instead of 119 (baseline 60), level 10 comes after 20.8–22.2 runs (baseline 23.3–24.7) and the level after 40 runs is 18.6 (baseline 16.5). That is still faster than before, because every treasure is worth more: about 2–2.5 runs earlier at level 10, the same as the flat treasure alone (section 2). If the owner wants level 10 back at ~23 runs, the knob is `QUEST_REWARD_EXPERIENCE` (each XP point of reward is worth roughly 0.3 run at level 10); 10 XP would still be twice the old reward.
- **Monster levels 5–9: 2.75 instead of 2.5.** Together with the other three changes, 2.5 left L5–9 at 79–87 % completed, short of the ~70 % target. 3.0 overshot (54 %) and raised L5–9 deaths from 1 % to 5 %. 2.75 gives 76.6 % (default) and 71.4 % (balanced) with deaths unchanged at about 1 %, the "harder without a sharp rise in deaths" the owner asked for. 2.75 is still a rate between the proposed 2.5 and the 3.0 the DNG-15 check hinted at. Spending is rounded down over all levels: a level-5 monster gets 11 points (was 8), level 9 gets 22 (was 16).

Targets with the chosen values:

| Target | Result |
|---|---|
| DNG-26: level 2 in clearly fewer runs than ~4.7 | ✅ 3.2 runs (default), 3.5 (balanced); baseline 4.3 / 5.1 |
| DNG-26: later pacing unchanged | ✅ for the threshold alone (L10 22.9 vs 23.3). Combined, L10 is 2.5 runs earlier, all of it from the bigger treasure (12 XP alone: 20.9) |
| DNG-27: tank about on par with balanced, not dominant | ❌ not reached, see section 4. Not dominant ✅ |
| DNG-27: player's attacks not blocked more often | ✅ see section 4 |
| DNG-28: L5–9 completion from ~87 % toward ~70 %, no sharp rise in deaths | ✅ 76.6 % / 71.4 %, deaths 1.1 % / 1.0 % (with 2.75; 2.5 alone was not enough) |
| DNG-32: success clearly worth it, trap chance unchanged | ✅ 12 XP + 10 % energy; trap rate measured 43.8 % of 755 treasures (expected 45 %) |

Watch item: L10+ deaths are 3.1 % (baseline 1.8 %, within noise of the seed-2 baseline at 2.4 %). Players at levels 10–12 still meet monsters of levels 7–9, and with the 5–9 rate a level-9 monster (22 points) is now stronger than a level-10 one (18 points). This is the literal reading of "levels 5–9 only". If it matters in play, the alternative is to make the extra 0.75 point apply only to the level steps 5–9 (a level-10 monster would then have 21 points), which touches every monster from level 10 up.

## 4. DNG-27: Armor +2 per point

| Allocation | Rule | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Out of energy | Died | Both blocked | Player blocked | Monster blocked |
|---|---|---|---|---|---|---|---|---|---|
| tank | baseline | 5.8 / 11.1 / 29.6 / — | 5.1 | 6.0 % | 38.8 % | 0.5 % | 26.4 % | 48.5 % | 46.6 % |
| tank | Armor +2 | 5.7 / 11.7 / 30.6 / — | 4.8 | 5.5 % | 42.3 % | 0.3 % | 30.6 % | 48.4 % | 54.7 % |
| tank | all four (final) | 3.7 / 11.3 / 30.0 / — | 5.2 | 6.8 % | 43.0 % | 1.0 % | 31.5 % | 48.9 % | 55.6 % |
| armored | baseline | 5.7 / 9.7 / 18.0 / — | 8.3 | 12.8 % | 22.8 % | 1.0 % | 20.3 % | 36.7 % | 43.7 % |
| armored | Armor +2 | 4.9 / 9.4 / 20.3 / — | 7.6 | 13.3 % | 25.8 % | 0.8 % | 25.4 % | 36.9 % | 54.3 % |
| armored | all four (final) | 3.1 / 7.6 / 16.2 / 38.0 | 8.7 | 11.0 % | 26.8 % | 0.3 % | 24.9 % | 35.9 % | 57.1 % |
| balanced | baseline | 5.1 / 8.2 / 14.2 / 24.7 | 16.3 | 73.3 % | 2.3 % | 3.0 % | 12.6 % | 29.1 % | 33.2 % |
| balanced | Armor +2 | 6.2 / 9.6 / 15.0 / 24.9 | 16.2 | 70.8 % | 3.0 % | 3.5 % | 12.6 % | 29.7 % | 33.6 % |
| default | baseline | 4.3 / 8.1 / 13.5 / 23.3 | 16.5 | 74.0 % | 3.3 % | 1.5 % | 10.9 % | 26.3 % | 32.3 % |
| default | Armor +2 | 4.7 / 8.1 / 13.6 / 24.0 | 16.6 | 75.7 % | 3.0 % | 0.8 % | 11.1 % | 26.5 % | 32.6 % |
| default | all four (final) | 3.2 / 6.5 / 11.4 / 20.8 | 18.6 | 74.8 % | 0.8 % | 2.5 % | 10.2 % | 25.0 % | 32.9 % |

**Blocked rounds (the user-test complaint).** The player's attacks are not blocked more often: "Player blocked" stays at 48–49 % (tank), 36–37 % (armored), 29–30 % (balanced) and 25–27 % (default). The extra armour only makes the monster's attacks miss more (tank 47 → 55 %), so "both blocked" rounds rise for Armor builds (tank 26 → 31 %) because the *monster* is stopped more. That is the stat doing its job. Monster armor growth was deliberately left at +1 per point; doubling it too would have raised the player-blocked rate. With all four changes the default player's attacks are blocked in 25.0 % of rounds (baseline 26.3 %); inside L5–9 it is 33.2 % (baseline 30.1 %), which comes from the stronger level 5–9 monsters (DNG-28), not from Armor.

**Target missed: tank on par with balanced.** +2 armor per point does not overshoot; it barely changes the Armor builds at all. The tank completes 5–7 % of dungeons (balanced 70–73 %) and still stalls around level 5. The bot data shows why: the tank almost never dies (0.3–1 %); it fails because 42–58 % of its runs end out of energy. Every fight round costs 1 energy whether the attack lands or not, and with Strength 3 half of its attacks are blocked, so fights last too long. Armor reduces damage taken, not fight length, so no Armor value fixes this. The `armored` build (one Strength point in five) shows the same pattern at a smaller scale (27 % out of energy, 11–13 % completed).

Proposed alternatives (not implemented; each needs an owner decision and its own measurement):

1. **Accept that a build needs Strength, and keep +2.** Armor is now worth a visible point (each point moves the monster's d20 target by 1; before, every odd point did nothing) and makes mixed builds safer, without becoming dominant. Change the DNG-27 target to "an Armor-leaning mixed build is viable" and test with `allocation=armored`.
2. **Give a blocked monster attack an energy refund** (for example +1 energy when the player's armour stops the attack). This targets exactly what kills the tank (energy) and rewards the stat for the event the player sees ("Blocked"). Risk: a very high-armour build could fight almost for free, so it needs a cap or a check against the `tank` and `default` bots.
3. **Armor reduces the energy cost of fighting** (for example 1 energy per round, 0 every Nth round above some armour). Similar effect to 2, harder to explain.

Classes: with the base at +2, the class growth keeps its old proportion to the base. The Mage had 0.5 armor (half of the base) until an earlier fix rounded it up to 1 because class growth must be whole numbers; with a base of 2, half is exactly 1, so the Mage stays at 1. The Thief had the base value (1) and gets 2. The Knight had double (2) and gets 4. The Knight's automatic increment (+1 armor point every 2 levels) is multiplied by the base growth, so it now gives +2 armor every 2 levels. Classes unlock at level 10, so the bot's 40-run games show little of this.

## 5. DNG-32: treasures

| | Success | Trap |
|---|---|---|
| Before | +5 run XP, message "You obtained experience" | −2 life, message "You fell into a trap" |
| After | +12 run XP and +10 % of maximum energy (+3 at level 1), message "Treasure! +12 run XP, +3 energy" / "¡Tesoro! +12 de XP de expedición, +3 de energía" | −2 life, message "It was a trap: −2 life" / "Era una trampa: −2 de vida" (feedback line and damage overlay) |

The trap chance is unchanged (`QUEST_SUCCESS_ROLL` 10: 9 of 20 rolls are traps, 45 %). Measured with the final rules: 331 traps in 755 treasures (43.8 %, default allocation). Three traps in a row still happen in about 9 % of three-treasure sequences; now each success pays for about two traps' worth of risk (12 XP and 3 energy against 2 life), and the trap message says what it cost. The expected value of opening a treasure at level 1 goes from +2.75 XP to +6.6 XP and +1.65 energy, minus 0.9 life.

The how-to-play page (sanctuary and treasure) reads the numbers from the constants: "on a d20 roll of 10 or more you gain 12 run XP and recover 10% of your energy; otherwise a trap takes 2 life."

## 6. Regression gate (`tests/verify_balance.gd`)

12 runs × 6 games, seed 11, default allocation. Thresholds unchanged (completed ≥ 15 %, died ≤ 15 %, level 2 within 10 runs, no stuck run, no game over).

| | Completed | Died | Out of energy | Runs to L2 / L3 / L5 |
|---|---|---|---|---|
| Baseline | 48.6 % | 2.8 % | 4.2 % | 4.8 / 7.7 / 11.0 |
| Final | 61.1 % | 2.8 % | 5.6 % | 3.3 / 6.8 / 10.7 |

No threshold had to change: the targets moved in the direction the gate already allows (faster level 2, more dungeons completed early).

## 7. Notes and limits

- One bot personality (fights every monster, rests below 50 % life, flees below 30 %), basic attack only.
- Stuck runs are a bot limit, not a rule problem. `no_path` (the bot finds no reachable target, 0–4 per 400 runs) and `action_limit` (the Strength-only build trading blows for 3000 actions at levels 7–9: 15 per 400 runs in the baseline, 87 with the final rules because level 5–9 monsters are tougher) are counted and skipped. `verify_balance` (default allocation) has none.
- Strength-only stays the worst mixed-up build and gets worse at L5–9 with tougher monsters (deaths 29 → 34 % of L5–9 runs). That matches DNG-15: Strength alone is not a viable build.

## Reproduce

```bash
G=~/.local/opt/godot/Godot_v4.7.2-stable_linux.x86_64
for a in default balanced strength tank armored; do
  $G --headless --path . -s res://tools/playtest.gd -- runs=40 games=10 seed=1 dir=user://bt_$a allocation=$a
done
# Candidate monster rate for levels 5-9:
$G --headless --path . -s res://tools/playtest.gd -- runs=40 games=10 seed=1 dir=user://bt_mid mid_monster_points=3.0
```

A default or balanced run of 400 runs takes about 12–25 minutes of one CPU core; the Armor and Strength builds about 7–8 minutes. Use a distinct `dir=` per parallel run.
