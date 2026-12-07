## ADDED Requirements

### Requirement: Monster hit lines show the attack and the damage first
The fight log line of a monster attack that hits or lands a critical SHALL show the attack used and the damage taken before the monster name, in the selected language, so that the one-line log trims only the monster name when the line is too long.

#### Scenario: Monster hits the player
- **WHEN** a Giant Scorpion's Sting hits the player for 2
- **THEN** the fight log shows "Sting: 2 damage from Giant Scorpion" ("Picadura: 2 de daño de Escorpión gigante")

#### Scenario: Monster lands a critical
- **WHEN** a Giant Scorpion's Sting lands a critical for 4
- **THEN** the fight log shows "Sting: 4 critical damage from Giant Scorpion" ("Picadura: 4 de daño crítico de Escorpión gigante") next to the "Critical!" tag

#### Scenario: Long monster name on a narrow phone
- **WHEN** a monster hit line is longer than the fight log line on a 1080x2220 phone
- **THEN** the line stays on one line and ends in an ellipsis
- **THEN** the attack name and the damage stay fully visible

### Requirement: Dodged and blocked lines start with the attack
The fight log line of an attack that is dodged or blocked by armor, by the player or by the monster, SHALL start with the attack name; the outcome is also shown by the row's tag.

#### Scenario: Player dodges a monster attack
- **WHEN** the player dodges a Giant Scorpion's Sting
- **THEN** the fight log shows "Sting: you dodged Giant Scorpion's attack" ("Picadura: esquivaste el ataque de Escorpión gigante")

#### Scenario: Player armor stops a monster attack
- **WHEN** the player's armor stops a Giant Scorpion's Sting
- **THEN** the fight log shows "Sting: your armor stopped Giant Scorpion's attack" ("Picadura: tu armadura frenó el ataque de Escorpión gigante")

#### Scenario: Monster dodges or blocks the player's attack
- **WHEN** a Giant Scorpion dodges, or its armor stops, the player's Aimed Strike
- **THEN** the fight log shows "Aimed Strike: dodged by Giant Scorpion" ("Golpe certero: Escorpión gigante esquivó tu ataque") or "Aimed Strike: stopped by Giant Scorpion's armor" ("Golpe certero: la armadura de Escorpión gigante frenó tu ataque")
