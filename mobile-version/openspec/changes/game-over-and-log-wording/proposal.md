## Why

Two wording gaps found after user test 2:

- **DNG-38**: when repeated deaths take maximum life to 0, the save is deleted and the game only says "The save was deleted" ("La partida fue eliminada"). The player does not know why, and nothing warned that the next death would be the last one.
- **DNG-40**: the fight log names the attack in dodged and blocked lines ("Escorpión gigante esquivó tu Golpe certero") but not in hit lines ("Golpeaste a Escorpión gigante: 2 de daño"), so after choosing an attack (DNG-25) the player cannot see which one landed.

## What Changes

- **Game over explains the cause** (`COMBAT_SAVE_DELETED`, same key): "Your maximum life reached 0, so this hero is lost and the save was deleted." / "Tu vida máxima llegó a 0: este héroe se perdió y la partida se borró." It is shown in the death notice and in the "Game over" result.
- **Last-life warning**: new `main.next_death_deletes_save()` asks `CombatRules.apply_death_sequel()` on a copy of the player whether dying now would delete the save (so it never drifts from the rule). When it is true, the low-life warning uses the new `LOW_LIFE_MESSAGE_LAST_LIFE`: "You have {life} life left. If you die now, this hero is lost and the save is deleted: your maximum life would reach 0." / "Te quedan {life} de vida. Si morís ahora, este héroe se pierde y la partida se borra: tu vida máxima llegaría a 0." With the 10 % rule this is when the effective maximum life is 1. Otherwise the warning is unchanged.
- **Hit lines name the attack** (`COMBAT_LOG_PLAYER_HIT`, `COMBAT_LOG_PLAYER_CRITICAL`): "{attack}: {damage} damage to {monster}" / "{attack}: {damage} de daño a {monster}", critical "{attack}: {damage} critical damage to {monster}" / "{attack}: {damage} de daño crítico a {monster}". The attack and the damage come first and the monster last, so the one-line log (DNG-36) only ever trims the monster name.

## Capabilities

### Modified Capabilities
- `player-progression-rules`: the save-deleted death states its cause.
- `dungeon-exploration`: the low-life warning says when the next death deletes the save.
- `monster-encounter`: the player's hit lines name the attack, attack and damage first.

## Impact

`scripts/main.gd` (new `LOW_LIFE_MESSAGE_LAST_LIFE_KEY`, `next_death_deletes_save()`, low-life warning key choice), doc comments in `scripts/combat_feedback.gd` and `scripts/fight_log.gd`, `localization/menu.en.po`, `localization/menu.es.po` (three changed texts, one new key appended at the end). New `tests/verify_game_over_and_log_wording.gd`; expected log lines updated in `verify_combat_feedback`, `verify_attack_selection` and `verify_monster_encounter_transition`. No rule, data or save-format change.
