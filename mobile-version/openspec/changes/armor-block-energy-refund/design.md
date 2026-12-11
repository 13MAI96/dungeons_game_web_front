## Decisions

1. **What "armour fully blocks" means.** `CombatRules.resolve_attack()` has three exclusive results: a critical (the roll reached the attack's critical threshold, always lands), a *miss* (the d20 roll did not beat `get_required_attack_roll()` = bounded `10 + armour / 2 − Strength / 2`), or the roll beat the armour and the defender rolls to dodge (*dodged* or *hit*). Armour has no damage reduction: an attack that beats the armour deals its full damage. So a full armour block is a non-critical monster attack that *missed* the armour check (`CombatRules.is_armor_block()`); the fight log already calls it "bounced off your armor" / "Blocked". A dodge is not a block (that attack beat the armour). There is no partial block in these rules: the closest case, an attack that only just beat the armour, is a normal hit and refunds nothing. Rolls of 1–2 always fail the check (`MIN_REQUIRED_ATTACK_ROLL` = 3); they count as blocks too, as the log already says.

2. **Refund amount, cap and where it lives.** `ARMOR_BLOCK_ENERGY_REFUND` = 1 and `ARMOR_BLOCK_REFUNDS_PER_FIGHT` = 3 in `combat_rules.gd`. The count is a runtime field on the monster (`armor_block_refunds`), so each monster's fight has its own count with no extra player state; `start_fight()` clears it when the player steps on a monster or fights a fled monster again (`main.gd`). Resuming a saved fight keeps the count, so closing and reopening the app does not give three more refunds. The refund is capped at maximum energy; a refund of 0 (energy already full) does not use one of the three.

3. **Failed flee counts.** The monster's attack after a failed flee is a monster attack like the round's reply, so a block there refunds too (same function, one line in `attempt_flee()`).

4. **A refund can save the run.** The round's energy is spent before the monster replies; if that left 0 energy and the reply is blocked, the refund brings energy back to 1 and the run goes on. This is the intended effect: the round "cost nothing".

5. **Log line.** A separate fight log entry (`CombatFeedback.OUTCOME_ENERGY_REFUND`, tag "Energy" / "Energía", player colour, no floating number so it does not cover the "Blocked" float) after the blocked attack. It goes through the fight log's existing `TextWrap.avoid_orphan_word()` layout. A round with a refund has three entries; the log keeps its last four entries and fixed height.

6. **Cap stays at 3.** `tools/playtest.gd -- runs=80 games=6` (480 runs, seed 1), before → after:

   | Allocation | Completed | Retreated | Died | Energy out | Avg level after 80 runs | Refunds |
   |---|---|---|---|---|---|---|
   | default | 76.7 % → 74.8 % | 19.2 % → 21.5 % | 2.9 % → 2.7 % | 1.3 % → 1.0 % | 26.33 → 26.17 | 5 903 |
   | armored | 27.9 % → 30.4 % | 42.1 % → 54.4 % | 0.4 % → 0.2 % | 29.6 % → 14.2 % | 17.33 → 20.00 | 5 677 |
   | tank | 12.3 % → 13.3 % | 19.2 % → 24.4 % | 0.0 % → 0.0 % | 68.5 % → 62.3 % | 6.83 → 8.17 | 3 463 |

   The default build is unchanged within noise. `armored` (Armor with some Strength) halves its out-of-energy runs and levels faster. `tank` (Life and Armor only, no Strength) improves a little but stays far behind: it needs about 14 rounds per kill at levels 5–9 and runs out of energy in 71 % of those runs, so it is limited by damage, not by blocked rounds; a larger cap would only hide that. No clear need to tune the cap.

7. **Playtest bot.** `_count_round()` read the last two log entries as "player attack, monster reply"; it now sets the refund line aside first and counts it (`armor_refunds`). The bot's decisions do not use the refund.
