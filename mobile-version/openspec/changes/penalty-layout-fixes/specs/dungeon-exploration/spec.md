## ADDED Requirements

### Requirement: Map is sized correctly on entry
The dungeon exploration view SHALL draw the map at the cell size its settled layout allows from the first frame after entering a dungeon, also while the death penalty hint is shown under the life bar.

#### Scenario: Explore with a death penalty
- **WHEN** the player has an active death penalty and taps Explore
- **THEN** the first frame shows the map with the same cell size a step would draw

#### Scenario: Loading a run with a death penalty
- **WHEN** the player has an active death penalty and a saved run is loaded
- **THEN** the first frame shows the map with the same cell size a step would draw
