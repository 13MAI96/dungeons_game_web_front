## ADDED Requirements

### Requirement: Explore asks about unspent level points
Explore SHALL ask "You have N unspent points. Spend them in Progression first?" when level points are unspent (reserve plus levels ready to convert), with Spend (opens Progression) and Explore anyway (starts the run). System back SHALL only close the dialog. Without unspent points Explore SHALL start the run at once.

#### Scenario: New hero
- **WHEN** a new hero with 5 starting points presses Explore
- **THEN** the dialog asks about 5 unspent points
- **WHEN** the player presses Explore anyway
- **THEN** the expedition starts

### Requirement: Hub warns on the last life
The hub SHALL show "Last life: one more death, or abandoning a dungeon, deletes this hero." under the level while the next death would take maximum life to 0, and hide it otherwise.

#### Scenario: Last life
- **WHEN** the hero has 1 maximum life left after death penalties
- **THEN** the hub shows the last-life warning before Explore

### Requirement: Wide stat values keep the hub layout
A stat value wider than the fixed value column SHALL shrink its font (down to 10) instead of widening the column, so the portrait and the buttons do not move.

#### Scenario: Large XP numbers
- **WHEN** the level XP reads "5000/5328"
- **THEN** the hub portrait, stats column and Explore button keep the rects they have at "0/100"
