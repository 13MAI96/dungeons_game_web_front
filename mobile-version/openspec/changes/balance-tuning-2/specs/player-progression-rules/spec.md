## MODIFIED Requirements

### Requirement: Experience thresholds scale by level
The mobile game SHALL calculate required experience for each player level using the game progression formula, with a shorter first level, growing by a bounded percentage after level ten.

#### Scenario: Experience threshold through level ten
- **WHEN** the player is level 1 through level 10
- **THEN** level 1 requires 70 experience
- **THEN** level 2 through level 10 require the level multiplied by 100 experience
- **THEN** level 2 requires 200 experience
- **THEN** level 10 requires 1000 experience

#### Scenario: Experience threshold after level ten
- **WHEN** the player level is greater than 10
- **THEN** the required experience increases from the previous threshold by `(10 + level / 10)` percent
- **THEN** level 11 requires 1111 experience

## ADDED Requirements

### Requirement: Saved experience thresholds follow the current rule
The mobile game SHALL recompute the experience needed for the next level from the current rule when a saved game is loaded.

#### Scenario: Level-one save from before the shorter first level
- **WHEN** the player loads a level-1 save that stores 100 as the next-level experience
- **THEN** the next-level experience is 70
- **AND** a level-up is offered when the saved experience is 70 or more
