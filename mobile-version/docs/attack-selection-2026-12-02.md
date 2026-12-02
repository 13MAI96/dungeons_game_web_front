# Attack selection — 2026-12-02 (DNG-25)

Measurements behind the OpenSpec change `attack-selection`: the player picks one of the unlocked attacks every fight round, and level 1 gets a second attack, **Aimed Strike**. Method and noise levels follow `docs/balance-tuning-2026-12-01.md`.

## Final values

| Attack | Level | Damage | Energy | Mana | Critical | Accuracy bonus |
|---|---|---|---|---|---|---|
| Strike (`basic_attack`) | 1 | 3 | 1 | 0 | 20, +100 % | — (unchanged) |
| **Aimed Strike** (`aimed_strike`, new) | 1 | **2** | 1 | 0 | 20, +100 % | **5** |
| Heavy Attack | 5 | 5 | 2 | 3 | 19, +50 % | — (unchanged, now usable) |
| Arcane Spark (Mage) | 10 | 4 | 1 | 3 | 19, +10 % | — (unchanged, now usable) |

Damage on the buttons includes the Strength bonus (+1 per 2 points above 3).

**Accuracy rule.** `accuracy_bonus` raises the defender's required dodge roll by its value, after the usual bounds and bounded again: `clamp(clamp(20 + attacker Speed / 2 − defender Speed / 2, 14, 20) + bonus, 14, 20)`. Each point is −5 % dodge chance; a natural 20 still always dodges. The armour roll is not affected, so against slow monsters (already at the 5 % minimum dodge) Aimed Strike is just a weaker Strike. The button shows it as "−25% dodge" / "−25% esquiva".

## 1. Matchups: which attack kills with less energy

Tool: `tools/attack_matchups.gd -- samples=300 levels=1,2,3,5,7,10,13` (seed 1). The player has the stats of the playtest bot's `default` build at that level (no class; Strength 5 at level 1, 7 at 3, 9 at 5, 14 at 10, Speed 3). For 300 generated monsters per template, the exact expected energy to kill it from full life is computed from the d20 odds (dynamic programming over the monster's life, the same code the bot uses). "Aimed vs Strike" is how much less energy Aimed Strike alone needs than Strike alone (positive: Aimed Strike is better). "Dodge" is the monster's dodge chance against each attack.

| Monster (dodge vs Strike at L1) | L1 | L2 | L3 | L5 | L7 | L10 | L13 |
|---|---|---|---|---|---|---|---|
| Wasp (30 %) | **+23 %** | **+16 %** | **+23 %** | −6 % | **+11 %** | **+16 %** | **+24 %** |
| Bat (25 %) | **+19 %** | **+8 %** | **+19 %** | +5 % | **+15 %** | **+15 %** | **+22 %** |
| Kobold (20 %) | −28 % | −23 % | **+11 %** | −8 % | **+12 %** | **+11 %** | **+19 %** |
| Wolf (20 %) | −28 % | −22 % | **+13 %** | −5 % | **+13 %** | **+12 %** | **+19 %** |
| Rat (15 %) | +10 % | −3 % | +4 % | +5 % | +5 % | +7 % | +10 % |
| Goblin (15 %) | +9 % | +3 % | −52 % | +11 % | +2 % | +9 % | +5 % |
| Giant Spider (10 %) | +5 % | −4 % | +6 % | −29 % | −2 % | +3 % | +15 % |
| Snake (5 %) | −48 % | −43 % | −3 % | −25 % | −3 % | −4 % | +5 % |
| Golem (5 %) | −48 % | −42 % | −12 % | −12 % | −9 % | −4 % | −2 % |
| Giant Scorpion (5 %) | −48 % | −43 % | −4 % | −24 % | −4 % | −5 % | +4 % |

Reading:

- **High-dodge monsters:** Aimed Strike is clearly better against the Wasp and the Bat at levels 1–3 and from level 7, and against all four high-dodge monsters (Wasp, Bat, Kobold, Wolf) from level 3 except level 5. **Slow monsters:** Strike is better against Snake, Golem and Giant Scorpion at every level up to 10 (by 3 to 48 %).
- **Whole-number breakpoints** explain the exceptions. With 1 damage less, Aimed Strike sometimes needs one more hit: a level-1 Kobold or Wolf has 7 life, Strike (4 damage with Strength 5) kills it in 2 hits, Aimed Strike (3) in 3. At level 5 (6 vs 5 damage) most monsters sit on such a breakpoint. The tool's "best mix" column (pick the better attack each round) always beats both single attacks: e.g. the level-1 Kobold needs 3.87 energy with Strike only, 4.95 with Aimed Strike only, 3.61 mixing (Strike first, Aimed Strike for the last blow). So the choice stays meaningful even where one attack wins on average.
- From level 13 monsters are faster (scaling points into Speed), so most of them dodge 15 % or more and Aimed Strike becomes the better attack against nearly all; Golem stays a Strike monster.

Candidates (group averages of the same table; "hi" = Wasp, Bat, Kobold, Wolf; "lo" = Snake, Golem, Scorpion, Spider):

| Candidate | L1 hi / lo | L3 hi / lo | L5 hi / lo | L7 hi / lo | L10 hi / lo |
|---|---|---|---|---|---|
| 2 dmg, accuracy 3 (dodge only) | −6 / −35 | +13 / −3 | −10 / −22 | +6 / −5 | +6 / −3 |
| 2 dmg, accuracy 4 (dodge only) | −4 / −35 | +15 / −3 | −5 / −22 | +10 / −5 | +10 / −3 |
| **2 dmg, accuracy 5 (dodge only, chosen)** | −3 / −35 | +16 / −3 | −3 / −22 | +13 / −5 | +14 / −3 |
| 2 dmg, accuracy 6 (dodge only) | −3 / −35 | +16 / −3 | −3 / −22 | +14 / −5 | +15 / −3 |
| 2 dmg, accuracy 3 on dodge **and armour** | +14 / −8 | +29 / +16 | +10 / −0 | +22 / +14 | +19 / +13 |
| 2 dmg, accuracy 2 on dodge and armour | +4 / −16 | +20 / +10 | −1 / −7 | +13 / +8 | +11 / +8 |
| 3 dmg, accuracy 4 (dodge only) | +16 / +1 | +17 / +2 | +18 / +4 | +19 / +6 | +20 / +9 |

- **Armour too:** rejected. With the bot's Strength-heavy build, Aimed Strike then beats Strike against the slow monsters as well from level 3 (+8 to +16 % at levels 7–10): Strike would stop being a choice.
- **3 damage:** rejected. Same damage as Strike plus accuracy is never worse, so no choice at all (and the button would show the same damage).
- **Accuracy 5:** 3 and 4 leave some dodge at low levels (Wasp at level 1: +15 % / +19 % against +23 %); 6 equals 5 at levels 1–3 and only removes the last 5 % of dodge from level-10+ Wasps. 5 reads well as "−25% dodge".

## 2. Pacing (playtest bot, 400 runs)

`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>`, same settings as the 2026-12-01 tuning. "Before" is the code before this change (Strike only); its numbers match the final row of `docs/balance-tuning-2026-12-01.md` exactly. Bot attack choice: see section 3.

| Allocation | Rules | Runs to L2 / L3 / L5 / L10 | Level after 40 | Completed | Retreated | Out of energy | Died |
|---|---|---|---|---|---|---|---|
| default | before | 3.2 / 6.5 / 11.4 / 20.8 | 18.6 | 74.8 % | 22.0 % | 0.8 % | 2.5 % |
| default | **after** | **2.6 / 6.5 / 10.7 / 20.6** | **18.5** | **80.0 %** | 18.0 % | 0.8 % | **1.3 %** |
| balanced | before | 3.5 / 7.4 / 12.4 / 22.2 | 17.9 | 69.5 % | 24.8 % | 1.5 % | 3.3 % |
| balanced | **after** | **3.3 / 6.8 / 11.2 / 20.6** | **18.1** | **71.5 %** | 25.5 % | 1.8 % | **1.3 %** |

| By band (default / balanced) | Completed before → after | Died before → after | XP/run before → after |
|---|---|---|---|
| L1 | 34.4 → 46.2 % / 25.7 → 30.3 % | 3.1 → 0.0 % / 8.6 → 0.0 % | 27.0 → 33.5 / 25.1 → 26.4 |
| L2–4 | 81.7 → 81.5 % / 64.0 → 77.2 % | 2.4 → 2.5 % / 4.5 → 1.3 % | 41.1 → 40.0 / 37.5 → 41.9 |
| L5–9 | 76.6 → 80.8 % / 71.4 → 79.8 % | 1.1 → 3.0 % / 1.0 → 0.0 % | 53.7 → 52.7 / 51.7 → 53.5 |
| L10+ | 77.6 → 83.5 % / 79.8 → 72.2 % | 3.1 → 0.0 % / 2.8 → 2.1 % | 73.4 → 75.5 / 72.9 → 70.0 |

Reading, against the noise levels of the previous doc (about 0.5 run for L2, 1 run for L10, 3 points overall, 8–10 points inside a band):

- **Level 10 and the level after 40 runs do not move** for the default build (20.8 → 20.6 runs, 18.6 → 18.5). The balanced build reaches L3–L10 about 0.6–1.6 runs earlier, at the edge of the noise.
- **Level 2 comes 0.6 run earlier** (default; balanced 0.2) and level-1 completion rises 6–12 points: the first dungeons are a little easier because Aimed Strike handles the Wasp and the Bat and finishes monsters more surely. Deaths do not rise anywhere (overall 2.5 → 1.3 % and 3.3 → 1.3 %).
- Overall completion +5 points (default) and +2 (balanced); the only band that drops is balanced L10+ (−7.6 points, inside the band noise).
- Blocked rounds: the player's attacks are blocked by armour as often as before (default 25.0 % → 25.0 %, balanced 28.4 % → 28.2 %); accuracy only touches dodge.
- `tests/verify_balance.gd` (12 runs × 6 games, seed 11) still passes with unchanged thresholds: completed 66.7 % (was 61.1 %), died 1.4 % (2.8 %), out of energy 1.4 % (5.6 %), level 2 after 2.8 runs (3.3), no stuck run, no game over.

## 3. Bot attack choice

Each round the bot takes, among the attacks it can pay, the one with the lowest expected energy to finish the monster from its current life, assuming the best attack is also used in later rounds (`PlaytestBot.plan_attacks()`, exact dynamic programming over the monster's remaining life with the odds of `CombatRules.get_attack_outcome_chances()`). This values damage per energy, dodge, armour, criticals and overkill together. Attacks that cost mana are only used while at least **two Rests (10 mana)** stay in reserve.

Attack uses in the final runs: default — Aimed Strike 9 335, Strike 4 275, Arcane Spark 306, Heavy Attack 0; balanced — Aimed Strike 8 317, Strike 5 837, Arcane Spark 337, Heavy Attack 0. Aimed Strike is used in 57–67 % of the rounds, mostly to land the last blow (one hit is enough, so the surer attack wins) and against the fast monsters. Heavy Attack (5 damage for 2 energy and 3 mana) is never better per energy than Strike and is never picked.

**Mana reserve, measured.** With a reserve of one Rest (5 mana), the Mage bot spent its healing mana on Arcane Spark from level 10 and level-10+ completion fell (default 77.6 → 70.5 %, balanced 79.8 → 63.2 %). Controls isolate the cause:

| Run (one-Rest reserve unless noted) | Runs to L2 / L3 / L5 / L10 | Completed | L10+ completed |
|---|---|---|---|
| default, before | 3.2 / 6.5 / 11.4 / 20.8 | 74.8 % | 77.6 % |
| default, Strike + Aimed Strike + Arcane Spark | 2.8 / 6.3 / 11.0 / 21.0 | 73.0 % | 70.5 % |
| default, without Aimed Strike (Strike + Arcane Spark) | 3.2 / 7.2 / 12.0 / 21.7 | 62.5 % | 55.7 % |
| default, two-Rest reserve (chosen) | 2.6 / 6.5 / 10.7 / 20.6 | 80.0 % | 83.5 % |
| balanced, before | 3.5 / 7.4 / 12.4 / 22.2 | 69.5 % | 79.8 % |
| balanced, all attacks | 3.3 / 6.6 / 11.5 / 21.8 | 66.0 % | 63.2 % |
| balanced, without Arcane Spark | 3.0 / 6.9 / 11.4 / 20.9 | 78.0 % | 83.8 % |
| balanced, two-Rest reserve (chosen) | 3.3 / 6.8 / 11.2 / 20.6 | 71.5 % | 72.2 % |

The L10+ drop comes from Arcane Spark eating Rest mana, not from Aimed Strike (without Aimed Strike it is even worse; without Arcane Spark it disappears). This is a bot-policy finding, but it is also a real trade-off for players: a Mage who spams Arcane Spark has less mana to Rest.

## 4. Notes and limits

- One bot personality and the `default` / `balanced` builds. The matchup table uses the `default` build; a player who never buys Strength keeps Strike 3 vs Aimed Strike 2 longer, and for them Aimed Strike is mostly the finisher and the Wasp/Bat pick.
- Monster replies are not modelled in the bot's choice (it minimises energy, the run's limiting resource).
- Heavy Attack and Arcane Spark become usable for the first time with this change; their own values were not tuned (out of scope).

## Reproduce

```bash
G=~/.local/opt/godot/Godot_v4.7.2-stable_linux.x86_64
$G --headless --path . -s res://tools/attack_matchups.gd -- samples=300 levels=1,2,3,5,7,10,13
# Candidates: aimed_damage=<n> aimed_accuracy=<n> aimed_critical_threshold=<n>
for a in default balanced; do
  $G --headless --path . -s res://tools/playtest.gd -- runs=40 games=10 seed=1 dir=user://as_$a allocation=$a
done
```

The "armour too" candidates were measured by temporarily applying the bonus in `CombatRules.get_required_attack_roll()` as well.
