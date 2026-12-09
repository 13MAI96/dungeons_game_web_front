## Why

DNG-54 (owner decision 2026-12-09): "Abandon must be like a death". On the dungeon map, Android back → "Abandon" refilled life, energy and mana with no death penalty, even on the last life; only the run XP was lost. A player in trouble could abandon instead of dying and skip the maximum life penalty (and, on the last life, the save deletion).

## What Changes

- **Abandon = death:** accepting the abandon dialog ends the run through the same code path as life reaching 0 (`main._begin_death_exit`, also used by `_exit_dungeon_if_player_depleted`): `CombatRules.apply_death_sequel()` loses the run XP, lowers maximum life by `get_death_life_penalty()` until the next level up, and deletes the save when maximum life reaches 0 (Game over on the main menu). The death notification over the map and the Defeat / Game over result show "You abandoned the expedition: it counts as a death." plus the lost run XP and the maximum life lost.
- **Dialog warns:** "Abandon the expedition?" now says "Abandoning counts as a death: you lose your run XP ({experience}) and {penalty} maximum life until you level up." On the last life (`next_death_deletes_save()`) it says the hero would be lost and the save deleted. The accept button reads "Abandon" / "Abandonar".
- **Shared confirmation:** `_show_confirmation()` takes optional `message_args` to fill `{named}` placeholders (re-translated on a language change).
- **Unchanged:** abandon is still blocked during a fight; closing or killing the app mid-dungeon still saves the run and Load resumes it (no penalty).
- **Texts:** `TUTORIAL_RETREAT_BODY` adds "Abandoning anywhere else (Back button) counts as a death."; `RESULT_ABANDONED_MESSAGE` reworded; new `CONFIRM_ABANDON_MESSAGE_LAST_LIFE`, `CONFIRM_ABANDON_ACCEPT` (EN/ES).
- **Playtest bot:** classifies a result starting with the abandon line as "abandoned" before the Defeat title check (the bot never abandons today).

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: abandoning an expedition is a death; the abandon dialog states the cost.

## Impact

`scripts/main.gd`, `localization/menu.en.po`, `localization/menu.es.po`, `tools/playtest_bot.gd`. Tests: new `tests/verify_abandon_as_death.gd`; `verify_release_fixes.gd` (abandon check) and `verify_stat_labels.gd` (the abandon result no longer names run XP; the lost-XP line follows it) updated. No save format change.
