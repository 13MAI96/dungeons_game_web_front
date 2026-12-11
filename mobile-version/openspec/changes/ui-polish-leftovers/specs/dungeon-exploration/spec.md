## ADDED Requirements

### Requirement: The map uses the available space
The map cell size SHALL be the largest that fits both the width and the height between the HUD and the action area, clamped only to `MAP_CELL_MIN` and `MAP_CELL_MAX`, for every visible window size (5x5, 5x7 and larger dungeons shown through the 5x7 window). When the HUD, the action area or the map area settle after the map was drawn, the map SHALL be redrawn at the size that then fits.

#### Scenario: Level-25 map
- **WHEN** a level-25 dungeon (5x7 visible window) is shown on the S23
- **THEN** the cells are limited by the available height and no space that a larger cell could use is left

#### Scenario: Stale action area
- **WHEN** the map was drawn while the action area measured taller than it ends up
- **THEN** the map is redrawn at the size that fits by the end of the frame

### Requirement: Abandon dialog states the resulting total
When a death penalty is already active and abandoning would not delete the save, the abandon dialog SHALL state the maximum life it adds and the resulting total: "… and 4 more maximum life (−8 in total) until you level up." / "… y 4 de vida máxima más (en total −8) hasta subir de nivel.". Without an active penalty it SHALL state only the maximum life it adds.

#### Scenario: Penalty already active
- **WHEN** a hero with a 4 point penalty (maximum life 36) opens the abandon dialog
- **THEN** it reads "… and 4 more maximum life (−8 in total) until you level up."

### Requirement: Map controls stay on screen around run-safety warnings
After a run-safety warning, also with a death penalty active, the HUD, the map, the arrows, Rest and Retreat SHALL stay inside the window, behind the warning and after Continue.

#### Scenario: Low life after loading with a penalty
- **WHEN** the player loads a run with a death penalty and 1 life, takes one step and closes the "Low life" warning
- **THEN** the HUD, arrows, Rest and Retreat are on screen and the next step works

### Requirement: Low-life warning states the resulting total
When a death penalty is already active and the next death would not delete the save, the low-life warning SHALL state the maximum life a death adds and the resulting total, with the abandon dialog's wording ("… and 2 more maximum life (−6 in total) until you level up." / "… y 2 de vida máxima más (en total −6) hasta que subas de nivel.").

#### Scenario: Penalty already active
- **WHEN** a hero with life 20 and a 4 point penalty reaches 1 life with 12 run XP
- **THEN** the warning says "… (now 12) and 2 more maximum life (−6 in total) until you level up."
