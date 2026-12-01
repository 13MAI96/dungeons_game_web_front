## ADDED Requirements

### Requirement: Exploration HUD shows the monsters left
The dungeon exploration view SHALL show how many monsters are still alive in the dungeon, counted like the dungeon completion rule, and SHALL explain on tap that the dungeon is complete when every monster is defeated.

#### Scenario: Counter shows the living monsters
- **WHEN** the dungeon exploration view is displayed
- **THEN** the stats HUD shows "Monsters left: N" ("Monstruos restantes: N" in Spanish)
- **THEN** N is the number of monster locations minus the defeated monsters, the same count that decides dungeon completion

#### Scenario: Counter updates after a kill
- **WHEN** the player defeats a monster and the dungeon is not complete
- **THEN** the counter shows one monster less

#### Scenario: Counter survives save and load
- **WHEN** the player loads a saved run
- **THEN** the counter shows the monsters still alive in the saved dungeon

#### Scenario: Counter does not shrink the map
- **WHEN** the counter is shown on a 1080x2220 or 1440x3088 portrait phone
- **THEN** the map cells have the same size as without the counter
- **THEN** the counter is fully on screen and does not cover the stat bars

#### Scenario: Tapping the counter explains the goal
- **WHEN** the player taps the counter
- **THEN** a help popup says that the dungeon is complete when every monster in it is defeated
- **THEN** a tap anywhere closes it

#### Scenario: Tutorial names the counter
- **WHEN** the how-to-play tutorial shows the page about the dungeon
- **THEN** it says that defeating every monster completes the dungeon and that the Monsters left counter shows how many are still alive

### Requirement: Rest reason is shown inside the Rest button
The dungeon exploration view SHALL show why Rest is disabled in a small caption inside the disabled Rest button, under its label, and SHALL NOT show it in the exploration feedback.

#### Scenario: Rest is disabled without enough mana
- **WHEN** the player has less than 5 current mana during dungeon exploration
- **THEN** the Rest button shows "Needs 5 mana" ("Necesitás 5 de maná" in Spanish) under its label
- **THEN** the exploration feedback does not show it

#### Scenario: Rest is disabled at full life and energy
- **WHEN** the player has at least 5 current mana and current life and energy are both at their maximum
- **THEN** the Rest button shows "Life and energy full" ("Vida y energía llenas" in Spanish) under its label

#### Scenario: Reason fits without moving anything
- **WHEN** the Rest reason is shown on a 1080x2220 or 1440x3088 portrait phone
- **THEN** the reason and the Rest label are fully visible and do not overlap
- **THEN** the Rest button keeps its position and size and the map cell size does not change
- **THEN** the Retreat caption under the Rest and Retreat buttons keeps the full row width

#### Scenario: Moving does not leave a stale reason in the feedback
- **WHEN** Rest is disabled and the player moves
- **THEN** the exploration feedback shows only the message of the new location, if any
- **THEN** the Rest reason stays in the Rest button while Rest is disabled
