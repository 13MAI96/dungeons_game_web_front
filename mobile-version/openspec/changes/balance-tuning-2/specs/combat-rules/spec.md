## MODIFIED Requirements

### Requirement: Quest location outcome follows web treasure rules
The mobile combat system SHALL apply treasure rules when resolving quest locations, with a success reward worth the trap risk.

#### Scenario: Quest success grants experience
- **WHEN** the player resolves a quest location and the random roll succeeds
- **AND** the D20 roll is between 10 and 20 inclusive
- **THEN** the player gains 12 quest experience as current dungeon experience
- **THEN** the player recovers 10 percent of maximum energy, rounded and capped at maximum energy
- **THEN** the location is marked visited

#### Scenario: Quest failure damages player
- **WHEN** the player resolves a quest location and the random roll fails
- **AND** the D20 roll is below 10
- **THEN** the player loses 2 current life from the quest trap
- **THEN** the location is marked visited

#### Scenario: Quest action consumes energy
- **WHEN** the player opens a treasure or resolves a quest location
- **THEN** the system subtracts 1 from the player's current energy
