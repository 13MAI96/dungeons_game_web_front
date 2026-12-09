## ADDED Requirements

### Requirement: Exploration and fight life bars show the maximum after the death penalty
The exploration view and the fight panel SHALL draw the player's life bar against the maximum life after any death penalty and SHALL show the penalty hint under it while a penalty is active. Monster life bars SHALL be unchanged.

#### Scenario: Life bar after a death
- **WHEN** the player has 10 trained life, a death penalty of 4 and 6 current life
- **THEN** the exploration and fight panel life bars read "6/6" with a full track
- **THEN** a hint under each reads "(max −4 until level up)" ("(máx. −4 hasta subir de nivel)" in Spanish)

#### Scenario: Sanctuary fills the bar
- **WHEN** the player with a death penalty enters a sanctuary
- **THEN** the life bar is full after the "fully restored" message

## MODIFIED Requirements

### Requirement: Low life is warned before it ends the run
The low-life warning SHALL fire when current life is above zero and at or below 30 percent of the maximum life after any death penalty, once per run.

#### Scenario: Threshold uses the reduced maximum
- **WHEN** the player has 10 trained life and a death penalty of 4 (maximum 6)
- **AND** current life drops to 3
- **THEN** no low-life warning is shown (3 is above 30 percent of 6, rounded up: 2)
- **WHEN** current life then drops to 2
- **THEN** the low-life warning is shown
