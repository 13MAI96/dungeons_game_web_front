## MODIFIED Requirements

### Requirement: Fight log lines are complete and show who attacked
The fight log SHALL show every visible entry in full, wrapping a long sentence to a second line instead of cutting it, while the log keeps a fixed height. Each sentence SHALL name its attacker first and the log SHALL colour the player's and the monster's sentences differently.

#### Scenario: Long Spanish line
- **WHEN** the player's Strike bounces off a Giant Spider's armor in Spanish
- **THEN** the log shows "Tu Golpe: rebotó en la armadura de Araña gigante" in full, on one or two lines, without an ellipsis

#### Scenario: Log full of wrapped entries
- **WHEN** the entries do not fit in the fixed log height
- **THEN** the oldest entries are hidden, the newest is shown in full and the encounter layout does not move

#### Scenario: Player and monster lines
- **WHEN** a round has the player's hit and the monster's hit
- **THEN** the log shows "Your Strike: 3 damage to Kobold" and "Kobold's Bite: 2 damage to you" ("Tu Golpe: 3 de daño a Kobold", "Mordida de Kobold: te hizo 2 de daño") in different colours

#### Scenario: Spanish hit tag
- **WHEN** an attack named "Golpe" hits in Spanish
- **THEN** the tag reads "Impacto", never "Golpe Golpe"
