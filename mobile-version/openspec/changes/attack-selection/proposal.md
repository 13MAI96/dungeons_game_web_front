## Why

Owner decision on DNG-14 for 1.0: the only combat-depth feature is choosing the attack. Today the Fight button ("Combatir") always uses the player's first attack, so Heavy Attack (level 5) and Arcane Spark (level-10 Mage) exist in `data/player_abilities.json` but can never be used, and a level-1 player has nothing to decide in a fight. Vikunja task DNG-25.

## What Changes

- **Attack buttons:** the encounter shows one button per unlocked attack (Strike, Aimed Strike, Heavy Attack from level 5, Arcane Spark for a level-10 Mage) above Flee, two per row, each with the attack name and its damage, energy and mana as icon + number (the stat-bar icons), plus "−25% dodge" / "−25% esquiva" for an accurate attack. One attack fills its row, so the screen stays as simple as the old Fight button. Buttons are 56 px (`UiTheme.PRIMARY_HEIGHT`, above `BUTTON_HEIGHT`).
- **Unaffordable attacks:** disabled with the reason in place of the costs, like the Rest button (DNG-36): "Needs 3 mana" / "Necesitás 3 de maná", "Needs 2 energy" / "Necesitás 2 de energía". The old hint line only appears when no attack can be paid.
- **Stable layout:** fixed button height, the reason replaces the cost line, and the number of buttons only changes on level up or class choice (outside fights). The fight log stays at its fixed 80 px. A level-10 Mage (four buttons) fits 1440x3088 and 1080x2220 in Spanish.
- **Aimed Strike:** new level-1 attack for everyone: 2 damage, 1 energy, `accuracy_bonus` 5. Strike is unchanged (3 damage, 1 energy).
- **Accuracy rule (data-driven):** optional `accuracy_bonus` on attacks; each point raises the defender's required dodge roll by 1 (−5 % dodge), applied after the usual 14–20 bounds and bounded again (a natural 20 still dodges). It does not touch the armour roll, so it only pays off against fast monsters.
- **Rules API:** `CombatRules.attack_monster(..., attack_id)`, `get_unlocked_attacks()`, `get_attack_block_reason()`, `can_afford_any_attack()`, `get_required_attack_roll()`, `get_required_dodge_roll()`, `get_attack_outcome_chances()`, `get_expected_attack_damage()`.
- **Playtest bot:** picks, every round, the affordable attack that needs the least expected energy to finish the monster (exact dynamic programming over the monster's life from the d20 odds), keeping 10 mana for two Rests. New tool `tools/attack_matchups.gd` reports the energy each attack needs per monster.
- **Localization:** EN/ES strings `ENCOUNTER_ATTACK_NEEDS_ENERGY`, `ENCOUNTER_ATTACK_NEEDS_MANA`, `ENCOUNTER_ATTACK_ACCURACY`, `COMBAT_ATTACK_UNAVAILABLE`, `ABILITY_NAME_AIMED_STRIKE` ("Golpe certero"); `ENCOUNTER_FIGHT` removed (the buttons show attack names); the how-to-play energy page says each attack button shows its cost.
- **Saves:** nothing new is saved. Unlocked attacks are derived from level and class, so old saves get every attack their level unlocks.

## Capabilities

### Modified Capabilities
- `monster-encounter`: one button per unlocked attack with costs; per-attack disabled reasons; stable layout.
- `attack-resolution-rules`: dodge roll raised by the attack's accuracy bonus.
- `player-abilities`: optional `accuracy_bonus`; Aimed Strike at level 1; unlocked attacks follow level and class.
- `combat-rules`: the round uses the attack the player picked.

## Impact

`data/player_abilities.json` (Aimed Strike), `scripts/combat_rules.gd`, `scripts/main.gd`, new `scripts/attack_buttons.gd`, `scripts/combat_feedback.gd`, `scenes/main.tscn` (Fight button text), `localization/menu.*.po`, `tools/playtest_bot.gd`, new `tools/attack_matchups.gd`, new `tests/verify_attack_selection.gd`, `README.md`, new `docs/attack-selection-2026-12-02.md`. Balance: pacing measured with `tools/playtest.gd` (see the doc). No save-format change.
