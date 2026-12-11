## Why

Follow-up of DNG-56 (class passives) and DNG-37 (armor block energy refund), Vikunja DNG-58:

- The fight panel showed a level-10+ Knight's armor without Shield Wall's +2, so the number on screen was not the armor the fight rolls use.
- The Mage card said "+1 mana after every fight round", but Mana Shell only works in rounds where the player attacks (a flee attempt is not one).
- The Armor help (with the player-only energy refund sentence) was also shown for a monster's armor in fights.
- A round with a refund used three of the fight log's four lines ("Blocked" line + "Energy: Armor blocked the hit: +1 energy.").

## What Changes

- **Fight armor (a):** the player's armor bar on the fight panel shows the armor counted in the fight rolls, Shield Wall included: a level-10+ Knight with 16 armor reads "18/18". Hub, exploration HUD and Level Up keep the base stat ("16/16"); `player_state` is unchanged (the panel reads a copy, `get_fight_player_stat_source()`). Tapping that bar adds "Shield Wall adds +2 armor in fights; this bar already counts it." / "Muro de escudos suma +2 de armadura en los combates; esta barra ya lo cuenta." to the Armor help.
- **Mage card (b):** "+1 mana after each round you attack (up to your maximum)." / "+1 de maná después de cada ronda en la que atacás (hasta tu máximo)."
- **Armor help (c):** the help is split into the base sentence (`STAT_ARMOR_HELP`) and the refund sentence (`STAT_ARMOR_REFUND_HELP`). A monster's armor bar shows only the base sentence; the player's armor (hub, HUD, Level Up guide, fight panel) shows both. The stat help popup takes a help context per bar (`StatHelp.HELP_CONTEXT_*`).
- **Fight log (d):** the refund is folded into the blocked monster attack's line: "Rat's Bite: bounced off your armor, +1 energy" / "Mordida de Rata: rebotó en tu armadura, +1 de energía" (`COMBAT_LOG_MONSTER_BLOCKED_REFUND`). A round with a refund takes two lines like any other round. The separate refund entry (`OUTCOME_ENERGY_REFUND`, "Energy" tag, `COMBAT_LOG_ARMOR_ENERGY_REFUND`) is removed; the blocked entry carries the refund in `energy_refund` (`CombatFeedback.energy_refund()`). Like every attack line it has no final full stop.
- **Playtest bot:** counts `armor_refunds` from the blocked reply entry instead of a separate line.

## Capabilities

### Modified Capabilities
- `monster-encounter`: fight panel armor with Shield Wall; Armor help per owner; refund folded into the blocked line.
- `player-classes`: Mage card wording matches the Mana Shell rule.

## Impact

`scripts/main.gd` (`get_fight_player_stat_source()`, `_get_fight_player_help_context()`, help context through `_populate_stat_bars()` / `_create_stat_bar()`), `scripts/stat_help.gd` (help context, `_get_armor_extra_sentences()`), `scripts/combat_feedback.gd` (`ENTRY_ENERGY_REFUND`, `MONSTER_BLOCKED_REFUND_TEXT_KEY`, `energy_refund()`; `OUTCOME_ENERGY_REFUND` removed), `scripts/combat_rules.gd` (comment only), `tools/playtest_bot.gd`, `localization/menu.en.po`, `localization/menu.es.po`. Tests: new `tests/verify_passive_refund_polish.gd`; `verify_armor_energy_refund.gd`, `verify_combat_feedback.gd`, `verify_monster_encounter_transition.gd`, `verify_class_passives.gd` updated. No save-format change.

Depends on `armor-block-energy-refund` and `class-passives` (not archived yet): archive those first, then this change.
