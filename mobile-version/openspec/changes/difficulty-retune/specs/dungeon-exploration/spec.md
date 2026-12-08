## MODIFIED Requirements

### Requirement: Dungeon map follows level-scaled sparse generation rules
The dungeon exploration view SHALL generate a traversable map with bounded objectives and empty traversal locations based on player level, keeping the monster count completable at every level. Every dungeon for a player below level 5 SHALL have one sanctuary; from level 5 a dungeon SHALL have one sanctuary with a 50 percent chance.

#### Scenario: Early dungeon is generated
- **WHEN** a level 1 player starts exploration
- **THEN** the dungeon contains between 5 and 7 monsters
- **AND** includes empty traversable cells
- **AND** includes one quest and one sanctuary
- **AND** every required objective is reachable from the entrance

#### Scenario: Dungeon for levels 1 to 4 always has a sanctuary
- **WHEN** a player of level 1 to 4 starts exploration
- **THEN** the dungeon includes exactly one sanctuary when there is a free cell for it

#### Scenario: Dungeon from level 5 sometimes has a sanctuary
- **WHEN** a player of level 5 or higher starts exploration
- **THEN** the dungeon includes one sanctuary with a 50 percent chance and none otherwise
- **AND** a sanctuary that is there still fully restores life, energy and mana on every entry

#### Scenario: Early player makes partial progress
- **WHEN** the player cannot afford to complete every encounter
- **THEN** the player can return to the entrance and retreat with experience already earned from defeated monsters
- **AND** receives no completion reputation

#### Scenario: Dungeon scale increases
- **WHEN** the player is level 10 or higher
- **THEN** each map dimension is selected randomly from 5 through the player level, never above 25
- **AND** the dungeon contains between `5 + floor((level - 1) / 3)` and two more monsters, limited by the free cells
- **AND** map dimensions do not exceed 25 columns by 25 rows

## ADDED Requirements

### Requirement: How to play states the sanctuary chance
The how-to-play guide SHALL state how often a dungeon has a sanctuary, with the numbers taken from the generator.

#### Scenario: How to play states the sanctuary chance
- **WHEN** the player opens the how-to-play sanctuary and treasure page
- **THEN** it says a sanctuary restores 100 percent of life, energy and mana every time it is entered
- **THEN** it says that from level 5 only about 50 percent of dungeons have one ("From level 5, only about 50% of dungeons have one." / "Desde el nivel 5, solo alrededor del 50% de las mazmorras tiene uno.")
- **THEN** the level and the percent come from the generator constants
