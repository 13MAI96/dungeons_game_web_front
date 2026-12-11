## ADDED Requirements

### Requirement: Armor blocks refund energy
The mobile combat system SHALL give the player 1 energy back when the player's armour fully blocks a monster's attack, without exceeding maximum energy, at most 3 times per fight. A full armour block SHALL be a non-critical monster attack whose d20 roll did not beat the player's armour check. A dodged attack SHALL NOT count as an armour block.

#### Scenario: Armor fully blocks the monster's attack
- **WHEN** the monster attacks the player in a fight round or after a failed flee
- **AND** the attack is not a critical and its roll does not beat the player's armour
- **AND** fewer than 3 refunds were given in this fight
- **AND** current energy is below maximum energy
- **THEN** the player takes no life damage
- **THEN** the system restores 1 current energy
- **THEN** the result reports the energy restored

#### Scenario: Attack gets past the armour
- **WHEN** the monster's attack beats the player's armour, or is a critical
- **THEN** the system restores no energy

#### Scenario: Player dodges the attack
- **WHEN** the monster's attack beats the player's armour and the player's dodge roll avoids it
- **THEN** the system restores no energy

#### Scenario: Refund cap per fight
- **WHEN** the player's armour fully blocks a monster's attack
- **AND** 3 refunds were already given in this fight
- **THEN** the system restores no energy
- **THEN** a new fight, including a new encounter with a monster the player fled from, allows 3 refunds again

#### Scenario: Refund at maximum energy
- **WHEN** the player's armour fully blocks a monster's attack at maximum energy
- **THEN** current energy remains at maximum energy
- **THEN** the refund does not count against the cap
