## Why

- `data/player_abilities.json` defines three level-10 class passives (Mage "Mana Shell", Knight "Shield Wall", Thief "Quick Hands", type `passive`), but no code applied them and no amounts existed, so Knight and Thief differed only in stat growth (Vikunja DNG-56, follow-up of DNG-51).
- The class cards did not mention the passives.
- The class card line "Every 2 levels, free: Mana +4" had to be checked against the real level-up rule (the class data says `"automatic_increments": {"mana": 1}`).

## What Changes

- **Passives implemented (owner decision, DNG-56):** each passive is active from its `unlock_level` (10) for its class only, with its amount in a new `passive_amount` field of the ability data:
  - Mana Shell (`mana_recovery`, 1): +1 mana after every fight round the player attacks in, capped at maximum mana.
  - Shield Wall (`armor_boost`, 2): +2 armor in the fight rolls against the Knight (the armor stat itself is unchanged; only fights read the counted armor).
  - Quick Hands (`energy_recovery`, 1): +1 energy after every won fight, capped at maximum energy. It is applied before the depletion check, so a kill that spent the last energy no longer ends the Thief's run.
- **Feedback:** the victory result shows "Quick Hands: +1 energy." / "Manos rápidas: +1 de energía." when it gave energy (the fight screen closes on a win, so the fight log could not show it). Mana Shell has no log line: one line per round would take half of the four-entry fight log; the mana bar shows it.
- **Class cards:** each card has a passive line, e.g. "Passive from level 10: Shield Wall, +2 armor in fights." (EN/ES). The free bonus line now also names the next level that gives it: "Every 2 levels, free (next at level 12): Mana +4".
- **Free bonus numbers (checked):** the rule (`CombatRules.convert_available_level_ups()` → `_apply_stat_increments()`) gives `automatic_increments[stat]` × the base `STAT_GROWTH[stat]` (not the class growth) on reaching a level that is a multiple of 2, and only with a class chosen. Mage `mana: 1` → +4 mana, Knight → +5 life and +2 armor, Thief → +5 energy and +1 speed: the card numbers were right. Since the class is chosen at level 10 (after that level was converted), the first bonus comes at level 12, which the card now says.
- **Playtest bot:** `class=<id>` option (`tools/playtest.gd`) to measure one class at a time.

## Capabilities

### Modified Capabilities
- `player-classes`: level-10 class passives with data-driven amounts.
- `level-up-allocation`: class cards describe the passive and the next free bonus level.
- `monster-encounter`: victory result reports Quick Hands energy.

## Impact

`data/player_abilities.json` (`passive_amount`), `scripts/combat_rules.gd` (`ABILITY_TYPE_PASSIVE`, `PASSIVE_*`, `get_active_passives()`, `get_passive_amount()`, `get_passive_name()`, `_apply_round_passives()`, `_recover_stat()`, `_get_armor()`, fallback abilities), `scripts/main.gd` (`_get_class_passive_lines()`, `_get_next_class_bonus_level()`, `_format_victory_lines()`, `_show_fight_victory()`), `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest.gd`, `tools/playtest_bot.gd`. Tests: new `tests/verify_class_passives.gd`; `tests/verify_class_choice_ui.gd` updated. No save-format change (passives derive from level and class).
