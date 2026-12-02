## MODIFIED Requirements

### Requirement: Attack accuracy uses bounded half-scaled Strength and armor
The mobile combat system SHALL make half-scaled Strength improve attack accuracy while half-scaled armor and a fixed difficulty oppose the attack, with hit chance bounded between 10 and 90 percent. An attack's armour piercing SHALL lower the defender's armor counted on this roll, never below 0.

#### Scenario: Attack misses
- **WHEN** an attacker rolls a non-critical D20 attack
- **AND** the D20 is below `clamp(10 + floor(max(0, defender armor - armor piercing) / 2) - floor(attacker strength / 2), 3, 19)`
- **THEN** the attack misses
- **AND** the defender loses no life

#### Scenario: Attack can hit
- **WHEN** an attacker rolls a non-critical D20 attack
- **AND** the D20 meets or exceeds `clamp(10 + floor(max(0, defender armor - armor piercing) / 2) - floor(attacker strength / 2), 3, 19)`
- **AND** the defender does not dodge
- **THEN** the attack hits for the selected attack damage

#### Scenario: Piercing against an armoured monster
- **WHEN** a Strength-3 player attacks a monster with 10 armor
- **THEN** Strike needs a 14 or more to get past the armor
- **THEN** Heavy Attack (armour piercing 10) needs a 9 or more

#### Scenario: Piercing against an unarmoured monster
- **WHEN** the defender has 0 armor
- **THEN** armour piercing changes nothing

#### Scenario: Piercing does not affect dodge
- **WHEN** an attack with armour piercing is resolved
- **THEN** the defender's required dodge roll is the same as for an attack without it

### Requirement: Attack definitions own damage
The mobile combat system SHALL use attack definitions to determine base damage and critical damage instead of a persistent player damage statistic, adding a Strength bonus so damage grows with the attacker. An attack's Strength bonus multiplier (1 when absent) SHALL multiply that bonus.

#### Scenario: Attack damage is selected from attack definition
- **WHEN** an actor performs an attack
- **THEN** the selected attack definition provides the base life damage amount
- **THEN** the damage dealt is that amount plus `max(0, floor((attacker strength - 3) / 2))` times the attack's Strength bonus multiplier
- **THEN** the actor's persistent stats do not include a standalone damage stat

#### Scenario: Heavy Attack keeps pace with Strike
- **WHEN** a player of any Strength uses Heavy Attack (4 damage, multiplier 2)
- **THEN** it deals twice Strike's damage minus 2

#### Scenario: Critical damage uses selected attack percent
- **WHEN** an actor lands a critical hit
- **THEN** the selected attack definition provides the critical damage percent
- **THEN** the final damage is the strength-adjusted attack damage plus the configured critical extra damage

#### Scenario: Decimal critical damage is rounded down
- **WHEN** critical damage calculation produces a decimal value
- **THEN** the final damage is rounded down to the lower integer
