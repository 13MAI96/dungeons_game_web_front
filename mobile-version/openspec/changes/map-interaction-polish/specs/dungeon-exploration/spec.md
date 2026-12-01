## ADDED Requirements

### Requirement: Adjacent map cells can be tapped to move
The dungeon exploration view SHALL move the player when they tap a map cell directly up, down, left or right of their location. The move SHALL be the same as pressing the matching direction button. Taps on other cells SHALL do nothing.

#### Scenario: Player taps a neighbouring cell
- **WHEN** the player taps a reachable map cell orthogonally next to their location
- **THEN** the player moves to that cell exactly as with the matching direction button
- **THEN** the move costs the same energy, triggers the same location effects and encounters, and saves the run the same way

#### Scenario: Player taps a cell that is not a neighbour
- **WHEN** the player taps their own cell, a diagonal cell, a cell further away, or a blocked neighbour
- **THEN** the player does not move and no energy is spent

#### Scenario: Tap right after a screen change
- **WHEN** the player taps a neighbouring cell less than 300 ms after a screen, modal or overlay change
- **THEN** the tap is ignored like any other tap during the input cooldown

#### Scenario: Map markers are drawn on the tapped cell
- **WHEN** the tapped neighbour shows the entrance ring, the arrow toward the entrance, or a location icon
- **THEN** the tap still moves the player

#### Scenario: Map cells are drawn small
- **WHEN** the map cells are drawn smaller than 48 logical pixels
- **THEN** each neighbouring cell still accepts taps within at least 48 by 48 logical pixels around its centre

### Requirement: Exploration action buttons keep a fixed layout
The dungeon exploration view SHALL keep the direction buttons, Rest and Retreat at the same position and size whether or not the Collect Treasure action is shown.

#### Scenario: Collect Treasure appears
- **WHEN** the player enters an unresolved `QUEST` location and the Collect Treasure action is shown
- **THEN** the direction buttons, Rest and Retreat keep the same on-screen position and size as on other locations
- **THEN** the map cell size does not change
- **THEN** Collect Treasure is shown in full, on top of the exploration feedback line, which always keeps room for it

#### Scenario: Feedback and Retreat reason with Collect Treasure
- **WHEN** Collect Treasure is shown together with a two-line exploration feedback (a Rest result and the Rest reason) and the Retreat reason
- **THEN** both feedback lines, Collect Treasure and the Retreat reason are fully on screen without overlapping the buttons
