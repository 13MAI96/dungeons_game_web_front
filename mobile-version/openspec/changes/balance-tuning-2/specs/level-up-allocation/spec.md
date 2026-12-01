## MODIFIED Requirements

### Requirement: Level-up stat points apply fixed growth values
The mobile game SHALL apply rule-defined stat growth values for each allocated improvement point unless the selected class progression overrides the conversion.

#### Scenario: Life point increases maximum life
- **WHEN** the player confirms 1 allocated point in life
- **THEN** maximum life increases by 5
- **THEN** current life increases by 5 unless the player is in a dungeon run

#### Scenario: Energy point increases maximum energy
- **WHEN** the player confirms 1 allocated point in energy
- **THEN** maximum energy increases by 5
- **THEN** current energy increases by 5 unless the player is in a dungeon run

#### Scenario: Mana point increases maximum mana
- **WHEN** the player confirms 1 allocated point in mana
- **THEN** maximum mana increases by 4
- **THEN** current mana increases by 4 unless the player is in a dungeon run

#### Scenario: Combat stat points increase permanent stats
- **WHEN** the player confirms allocated points in armor, speed, or strength
- **THEN** each armor point increases maximum armor by 2
- **THEN** each speed point increases maximum speed by 1
- **THEN** each strength point increases maximum strength by 1

#### Scenario: Level Up guide states the armor growth
- **WHEN** the player opens the Level Up screen before choosing a class
- **THEN** the stat guide shows "+2 per point" for Armor
