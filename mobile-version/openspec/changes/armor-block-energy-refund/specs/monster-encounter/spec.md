## ADDED Requirements

### Requirement: Fight log reports armor block refunds
The fight log SHALL add a line after a monster attack the player's armour blocked when that block restored energy, in the player's language, ending with a full stop and wrapped without an orphan word like every fight log line.

#### Scenario: Refund line in English
- **WHEN** the player's armour blocks a monster's attack and restores 1 energy
- **AND** the language is English
- **THEN** the fight log adds "Armor blocked the hit: +1 energy." after the blocked attack

#### Scenario: Refund line in Spanish
- **WHEN** the player's armour blocks a monster's attack and restores 1 energy
- **AND** the language is Spanish
- **THEN** the fight log adds "La armadura bloqueó el golpe: +1 de energía." after the blocked attack

#### Scenario: No line past the cap
- **WHEN** the player's armour blocks a monster's attack after the fight's refunds are used up
- **THEN** the fight log adds no refund line

#### Scenario: Armor help explains the refund
- **WHEN** the player opens the Armor stat help or the tutorial energy page
- **THEN** the text says that an armour block gives back 1 energy, up to 3 times per fight
