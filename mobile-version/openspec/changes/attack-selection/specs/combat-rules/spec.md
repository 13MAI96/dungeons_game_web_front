## ADDED Requirements

### Requirement: Player chooses the attack each round
The mobile combat system SHALL resolve a fight round with the attack the player picked among their unlocked attacks, spending that attack's energy and mana cost.

#### Scenario: Chosen attack is used
- **WHEN** the player fights a round with one of their unlocked attacks
- **THEN** that attack's energy and mana costs are spent
- **THEN** its damage, critical threshold, critical damage and accuracy bonus are used

#### Scenario: Locked attack is refused
- **WHEN** a round is requested with an attack the player has not unlocked
- **THEN** nothing happens: no cost is spent and the monster does not reply

#### Scenario: Chosen attack cannot be paid
- **WHEN** a round is requested with an attack whose energy or mana cost is above the player's current energy or mana
- **THEN** nothing happens and the result reports insufficient resources

#### Scenario: No attack given
- **WHEN** a round is requested without naming an attack
- **THEN** the player's first attack (Strike) is used, as before attack selection
