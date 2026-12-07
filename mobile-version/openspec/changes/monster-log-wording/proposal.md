## Why

**DNG-41**: after DNG-40 the player's hit lines read "{attack}: {damage} damage to {monster}", so the one-line fight log (DNG-36) only cuts the monster name. The monster's lines still started with the monster name ("Escorpión gigante te golpeó con Picadura: 2 de daño"), so on a narrow phone (Galaxy S23, 1080x2220) the ellipsis cut the damage the player took ("Escorpión gigante te golpeó con Golpe: 2 d…"). The dodged and blocked lines also started with the monster or ended with the attack, which a long monster name could push out of view.

## What Changes

Every fight log line starts with the attack; hit lines put the damage right after it, and the monster name goes last where the language allows it. The outcome itself ("Dodged", "Blocked") is already shown by the coloured tag at the start of each row.

| Key | Before (EN / ES) | After (EN / ES) |
|-----|------------------|-----------------|
| `COMBAT_LOG_MONSTER_HIT` | "{monster} hit you with {attack} for {damage}" / "{monster} te golpeó con {attack}: {damage} de daño" | "{attack}: {damage} damage from {monster}" / "{attack}: {damage} de daño de {monster}" |
| `COMBAT_LOG_MONSTER_CRITICAL` | "{monster} landed a critical {attack} for {damage}" / "{monster} te dio un golpe crítico con {attack}: {damage} de daño" | "{attack}: {damage} critical damage from {monster}" / "{attack}: {damage} de daño crítico de {monster}" |
| `COMBAT_LOG_MONSTER_DODGED` | "You dodged {monster}'s {attack}" / "Esquivaste el ataque de {monster} ({attack})" | "{attack}: you dodged {monster}'s attack" / "{attack}: esquivaste el ataque de {monster}" |
| `COMBAT_LOG_MONSTER_BLOCKED` | "Your armor stopped {monster}'s {attack}" / "Tu armadura frenó el ataque de {monster} ({attack})" | "{attack}: your armor stopped {monster}'s attack" / "{attack}: tu armadura frenó el ataque de {monster}" |
| `COMBAT_LOG_PLAYER_DODGED` | "{monster} dodged your {attack}" / "{monster} esquivó tu {attack}" | "{attack}: dodged by {monster}" / "{attack}: {monster} esquivó tu ataque" |
| `COMBAT_LOG_PLAYER_BLOCKED` | "{monster}'s armor stopped your {attack}" / "La armadura de {monster} frenó tu {attack}" | "{attack}: stopped by {monster}'s armor" / "{attack}: la armadura de {monster} frenó tu ataque" |

Spanish avoids gender agreement with the attack or monster name, as DNG-40 did with "de daño crítico" (the adjective agrees with "daño", never with the attack): no article before names and no participle or pronoun that would have to agree with them ("esquivado", "lo frenó"); "el ataque" / "tu ataque" are fixed masculine nouns. `COMBAT_LOG_FLEE_FAILED` ("You tried to flee, but {monster} blocked your way") has no attack or damage and is unchanged.

## Capabilities

### Modified Capabilities
- `monster-encounter`: the monster's hit lines show the attack and the damage before the monster name; every dodged and blocked line starts with the attack.

## Impact

`localization/menu.en.po`, `localization/menu.es.po` (six changed texts each, no new keys), doc comments in `scripts/combat_feedback.gd`, `scripts/fight_log.gd` and `scripts/main.gd`. `tests/verify_game_over_and_log_wording.gd` gains the monster-line checks (shared narrow-phone helpers); expected log lines updated in `verify_combat_feedback`, `verify_attack_selection` and `verify_monster_encounter_transition`. No rule, data or save-format change.
