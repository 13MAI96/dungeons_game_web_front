## MODIFIED Requirements

### Requirement: Adjacent map cells can be tapped to move
The dungeon exploration view SHALL move the player when they tap a map cell directly up, down, left or right of their location. The move SHALL be the same as pressing the matching direction button. A tap on the player's own cell SHALL do nothing; taps on other cells follow "Any reachable map cell can be tapped to walk there".

#### Scenario: Player taps a neighbouring cell
- **WHEN** the player taps a reachable map cell orthogonally next to their location
- **THEN** the player moves to that cell exactly as with the matching direction button
- **THEN** the move costs the same energy, triggers the same location effects and encounters, and saves the run the same way

#### Scenario: Player taps their own cell
- **WHEN** the player taps their own cell
- **THEN** the player does not move and no energy is spent

#### Scenario: Tap right after a screen change
- **WHEN** the player taps a map cell less than 300 ms after a screen, modal or overlay change
- **THEN** the tap is ignored like any other tap during the input cooldown

#### Scenario: Map markers are drawn on the tapped cell
- **WHEN** the tapped neighbour shows the entrance ring, the arrow toward the entrance, or a location icon
- **THEN** the tap still moves the player

#### Scenario: Map cells are drawn small
- **WHEN** the map cells are drawn smaller than 48 logical pixels
- **THEN** each neighbouring cell still accepts taps within at least 48 by 48 logical pixels around its centre

## ADDED Requirements

### Requirement: Any reachable map cell can be tapped to walk there
The dungeon exploration view SHALL walk the player step by step to a tapped map cell that is not next to them, along the shortest path through cells they have seen that are not walls and hold no living monster. The tapped cell itself MAY be a cell with a living monster or a cell not seen yet that is next to such a path. Each step SHALL be a normal move with its usual energy cost and effects.

#### Scenario: Player taps a far reachable cell
- **WHEN** the player taps a far or diagonal cell with a known walkable path to it
- **THEN** the player walks there one step at a time, each step shown on the map
- **THEN** each step costs the same energy, triggers the same effects and saves the run like a direction button move

#### Scenario: Something happens on the way
- **WHEN** a step starts a fight, ends the run, runs out of energy, opens a warning or any dialog, shows a location message, lands on an unresolved treasure or on the entrance
- **THEN** the walk stops on that step

#### Scenario: Player acts during a walk
- **WHEN** the player moves with a direction button, rests, retreats, collects a treasure or taps the map while walking
- **THEN** the rest of the walk is cancelled

#### Scenario: Unseen target turns out to be a wall
- **WHEN** the tapped cell was not seen yet and the step next to it reveals a wall
- **THEN** the walk stops next to it and the feedback line says "That's a wall"

### Requirement: Taps that cannot walk give feedback
The dungeon exploration view SHALL explain on the exploration feedback line why a tapped map cell cannot be walked to, without moving the player or spending energy.

#### Scenario: Player taps a wall
- **WHEN** the player taps a wall they have seen
- **THEN** the feedback line says "That's a wall" ("Eso es una pared" in Spanish)

#### Scenario: Player taps a cell with no known path
- **WHEN** the player taps a cell with no known walkable path to it
- **THEN** the feedback line says "Can't reach that square" ("No podés llegar a ese casillero" in Spanish)
- **THEN** the map keeps its size

### Requirement: Walls look unlike unexplored cells
The dungeon map SHALL draw walls the player has seen clearly unlike unexplored cells.

#### Scenario: A wall is in view
- **WHEN** the map shows a wall the player has seen
- **THEN** it is drawn in a lighter stone colour with a light edge and a brick pattern
- **THEN** unexplored cells, including walls not seen yet, stay dark and plain
