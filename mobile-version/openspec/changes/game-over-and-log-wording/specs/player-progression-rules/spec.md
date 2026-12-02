## MODIFIED Requirements

### Requirement: Dungeon death applies life sequel
The mobile game SHALL reduce the player's maximum life when the player dies in a dungeon, by `DEATH_MAX_LIFE_PENALTY_PERCENT` (10) percent of the current maximum life, rounded up and at least 1. The reduction stacks over several deaths and is fully recovered on the next level up.

#### Scenario: Player dies with remaining maximum life
- **WHEN** the player dies in a dungeon
- **AND** maximum life can remain greater than 0 after the penalty
- **THEN** maximum life is reduced by 10 percent of the current maximum life, rounded up with integer arithmetic (30 maximum life loses exactly 3)
- **THEN** current life is restored to the reduced maximum life for the next valid run
- **THEN** current energy is restored to maximum energy
- **THEN** current mana is restored to maximum mana
- **THEN** current dungeon experience is lost
- **THEN** the death message says "You lost N maximum life until you level up." ("Perdiste N de vida máxima hasta que subas de nivel.") with the amount just taken

#### Scenario: Player dies with no remaining maximum life
- **WHEN** the player dies in a dungeon
- **AND** maximum life would be reduced to 0
- **THEN** the current save is deleted
- **THEN** the death notice and the "Game over" result say "Your maximum life reached 0, so this hero is lost and the save was deleted." ("Tu vida máxima llegó a 0: este héroe se perdió y la partida se borró.")
