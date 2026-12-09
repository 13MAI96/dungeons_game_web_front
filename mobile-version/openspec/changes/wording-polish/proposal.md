## Why

Two wording tickets after the latest playtest:

- **DNG-49**: Spanish fight-log lines were cut with an ellipsis ("la armadura de Araña gigante f…"), the Spanish hit tag "Golpe" collided with the attack named "Golpe" ("Golpe Golpe: 3 de daño a …"), and the player's and the monster's lines both started with an attack name, so it was hard to see who hit whom.
- **DNG-52**: small wording problems: "Te quedan 1 de vida", missing full stops in the depletion lines, "square" instead of "room", the hub back dialog saying "Exit game?" while it only returns to the main menu, translated language names in Settings, "+0 life" after resting, no cost on Collect Treasure, and an unexplained "+41 level XP" after a 36 run XP expedition.

## What Changes

- **Fight log wraps** (`fight_log.gd`): a sentence too long for one line wraps to a second line (`MAX_LINES_PER_ENTRY = 2`), never an ellipsis. The log keeps a fixed height (`LOG_HEIGHT`, now 6 lines of 20 px) so the encounter layout never moves; when wrapped entries do not fit, the oldest are hidden and the newest is always shown in full.
- **Who attacked**: the player's lines start with "Your"/"Tu" ("Your Strike: 3 damage to Kobold", "Tu Golpe: 3 de daño a Kobold"), the monster's lines name the monster's attack first ("Kobold's Bite: 2 damage to you", "Mordida de Kobold: te hizo 2 de daño"). Entries carry a `source` and the log colours the player's sentences in the normal text colour and the monster's in a warm red tint.
- **Hit tag**: Spanish `COMBAT_OUTCOME_HIT` is "Impacto".
- **Singular counts**: the warnings open with `LOW_LIFE_LEFT(_ONE)` / `LOW_ENERGY_LEFT(_ONE)` ("Te queda 1 de vida."); the rest of each warning no longer repeats the amount.
- **Full stops** on `DUNGEON_ENERGY_DEPLETED`, `DUNGEON_LIFE_DEPLETED`, `EXPLORE_RETREAT_DEPLETED`.
- `MAP_TAP_UNREACHABLE`: "Can't reach that room" / "No podés llegar a esa sala".
- `CONFIRM_EXIT_TITLE`: "Back to the main menu?" / "¿Volver al menú principal?".
- Settings language buttons show "English" and "Español" in both languages.
- Rest result built from `EXPLORE_REST_RESULT_LIFE/ENERGY/MANA`, leaving out zero parts.
- `EXPLORE_COLLECT_TREASURE_WITH_COST`: "Collect Treasure · 1 energy" from `CombatRules.ENERGY_QUEST_COST`.
- Dungeon complete: new `DUNGEON_COMPLETED_XP_BREAKDOWN` line "Level XP: 36 run XP + 5 completion bonus (1 per monster)."; the bonus is named `CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER` (value unchanged, 1) and mentioned in the tutorial experience page and the "Monsters left" help.

## Capabilities

### Modified Capabilities
- `monster-encounter`: fight log lines wrap, name the attacker and use a per-side colour; Spanish hit tag.
- `dungeon-exploration`: warnings, depletion lines, unreachable tap, Rest result, Collect Treasure label, completion result.

## Impact

`scripts/fight_log.gd`, `scripts/combat_feedback.gd`, `scripts/main.gd`, `scripts/combat_rules.gd` (named constant only), `scripts/tutorial.gd`, `scripts/stat_help.gd`, both `.po` files (changed texts in place, two keys removed, new keys appended at the end). New `tests/verify_wording_polish.gd`; expected strings updated in seven tests. No rule, data or save-format change.
