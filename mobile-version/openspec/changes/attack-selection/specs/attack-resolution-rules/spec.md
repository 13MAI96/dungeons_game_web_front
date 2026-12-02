## MODIFIED Requirements

### Requirement: Dodge uses bounded half-scaled opposed Speed
The mobile combat system SHALL resolve dodge using half-scaled opposed Speed with dodge chance bounded between 5 and 35 percent. An attack's accuracy bonus SHALL raise the bounded required dodge roll by its value, bounded again to at most 20, so a natural 20 always dodges.

#### Scenario: Defender dodges
- **WHEN** a non-critical attack passes its accuracy check
- **AND** the D20 meets or exceeds `clamp(clamp(20 + floor(attacker speed / 2) - floor(defender speed / 2), 14, 20) + accuracy bonus, 14, 20)`
- **THEN** the defender dodges and loses no life

#### Scenario: Defender fails to dodge
- **WHEN** the D20 is below the bounded required dodge roll
- **THEN** the attack is not dodged

#### Scenario: Accurate attack against a fast monster
- **WHEN** a level-1 player (Speed 3) attacks a Speed-12 monster
- **THEN** Strike (no accuracy bonus) is dodged on a 15 or more
- **THEN** Aimed Strike (accuracy bonus 5) is dodged only on a 20

#### Scenario: Accurate attack against a slow monster
- **WHEN** the defender's required dodge roll is already 20
- **THEN** the accuracy bonus changes nothing

#### Scenario: Accuracy does not affect armour
- **WHEN** an attack with an accuracy bonus is resolved
- **THEN** the roll needed to beat the defender's armour is the same as for an attack without one
