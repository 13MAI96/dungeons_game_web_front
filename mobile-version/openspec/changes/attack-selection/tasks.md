## 1. Rules and data
- [x] 1.1 `data/player_abilities.json`: Aimed Strike (`aimed_strike`, level 1, 2 damage, 1 energy, `accuracy_bonus` 5); same entry (and Heavy Attack) in `CombatRules.FALLBACK_PLAYER_ABILITIES`
- [x] 1.2 `scripts/combat_rules.gd`: `accuracy_bonus` on the dodge roll (`get_required_dodge_roll()`), `get_required_attack_roll()`, `get_attack_outcome_chances()`, `get_expected_attack_damage()`
- [x] 1.3 `get_unlocked_attacks()` / `get_unlocked_attack()` derived from level and class; `attack_monster(..., attack_id)` with `attack_unavailable`, `attack_id`, `attack_name` in the result
- [x] 1.4 `get_attack_block_reason()`, `can_afford_any_attack()`; `can_afford_attack()` takes an optional attack

## 2. Encounter UI
- [x] 2.1 New `scripts/attack_buttons.gd`: one button per attack, two per row, name + icon/number cost line + accuracy note, reason in place of the costs, fixed height
- [x] 2.2 `scripts/main.gd`: builds it around the scene's Fight button, `_refresh_attack_buttons()`, `_fight(attack_id)`, hint only when no attack can be paid; removes the unused `_basic_attack()` / `_heavy_attack()`
- [x] 2.3 `scripts/combat_feedback.gd`: no log line for an unavailable attack; the log names the attack actually used
- [x] 2.4 EN/ES strings (`ENCOUNTER_ATTACK_NEEDS_ENERGY`, `ENCOUNTER_ATTACK_NEEDS_MANA`, `ENCOUNTER_ATTACK_ACCURACY`, `COMBAT_ATTACK_UNAVAILABLE`, `ABILITY_NAME_AIMED_STRIKE`), `ENCOUNTER_FIGHT` removed, how-to-play energy page mentions the attack costs

## 3. Balance
- [x] 3.1 `tools/playtest_bot.gd`: `choose_attack()` / `plan_attacks()` (expected energy to kill, mana kept for a Rest), `attack_uses` counter
- [x] 3.2 New `tools/attack_matchups.gd`: energy each attack needs per monster and level
- [x] 3.3 Playtest before/after (400 runs, default and balanced) and the no-Aimed-Strike control, documented in `docs/attack-selection-2026-12-02.md`

## 4. Verification
- [x] 4.1 New `tests/verify_attack_selection.gd`: unlocked attacks by level/class, old save, buttons and costs (EN/ES), single attack, disabled reasons (EN/ES), tapped attack applied (after the input cooldown), Aimed Strike accuracy, bot choice, layout on 1440x3088 and 1080x2220 stable between rounds
- [x] 4.2 Existing tests that used the single Fight button keep passing (`fight_button` is Strike's button; `_fight()` without an id uses Strike)
- [x] 4.3 `tests/verify_balance.gd` passes with its current thresholds
- [x] 4.4 Full suite (`tools/run_tests.sh`) passing
- [ ] 4.5 `openspec validate attack-selection` and archive (OpenSpec CLI not installed on this machine)
- [ ] 4.6 Manual check on a phone (button readability, icons on the gold buttons)
