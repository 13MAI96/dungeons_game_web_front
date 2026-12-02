## ADDED Requirements

### Requirement: Hit lines name the attack used
The fight log line of a player attack that hits or lands a critical SHALL name the attack used and the damage, before the monster name, in the selected language, so that the one-line log trims only the monster name when the line is too long.

#### Scenario: Player hits with a chosen attack
- **WHEN** the player's Aimed Strike hits a Giant Scorpion for 2
- **THEN** the fight log shows "Aimed Strike: 2 damage to Giant Scorpion" ("Golpe certero: 2 de daño a Escorpión gigante")

#### Scenario: Player lands a critical
- **WHEN** the player's attack lands a critical
- **THEN** the fight log shows "{attack}: {damage} critical damage to {monster}" ("{attack}: {damage} de daño crítico a {monster}") next to the "Critical!" tag

#### Scenario: Long monster name on a narrow phone
- **WHEN** a hit line is longer than the fight log line on a 1080x2220 phone
- **THEN** the line stays on one line and ends in an ellipsis
- **THEN** the attack name and the damage stay fully visible
