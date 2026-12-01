## ADDED Requirements

### Requirement: Way back to the entrance is shown
The dungeon exploration view SHALL show, away from the entrance, how many steps the shortest known walkable path to the entrance takes and how much energy getting out needs (those steps plus Retreat), without changing the map cell size.

#### Scenario: Player is away from the entrance
- **WHEN** the player is in a dungeon location that is not the entrance
- **THEN** the caption under the Retreat action reads "Retreat at the green entrance: 6 steps · 7 energy" ("Retirate en la entrada verde: 6 pasos · 7 energía" in Spanish), with "1 step" ("1 paso") for a single step
- **THEN** the steps count only cells the player has seen that are not walls and hold no living monster
- **THEN** the energy is the steps times the movement cost plus the Retreat cost
- **THEN** the map cell size is the same as on the entrance

#### Scenario: Energy is tight for the way back
- **WHEN** the player's current energy is at most the energy needed to get out plus two steps
- **THEN** the way back caption is shown in the warning colour

#### Scenario: No known path
- **WHEN** no known walkable path reaches the entrance
- **THEN** the caption says "Return to the green entrance to retreat"

### Requirement: Turn back warning
The dungeon exploration view SHALL warn the player once per dungeon run when the energy left is within two steps of the energy needed to walk back to the entrance and retreat.

#### Scenario: Energy is just enough to get out
- **WHEN** an action leaves the player away from the entrance with energy above zero and at most the energy needed to get out plus two steps
- **THEN** the app shows a "Turn back now" warning with the energy needed, the energy left, and that all the run XP is lost if energy reaches 0, with its current amount
- **THEN** the low-energy warning is not shown later in that run

#### Scenario: Turn back warning is shown once per run
- **WHEN** the turn back warning was already shown in the current run, including a resumed run
- **THEN** the app does not show it again

### Requirement: Low life is warned before it ends the run
The dungeon exploration view SHALL warn the player once per dungeon run when current life drops to 30 percent of maximum life or below.

#### Scenario: Life drops to the warning threshold
- **WHEN** an action during a dungeon run leaves current life above zero and at or below the larger of 1 and 30 percent of maximum life, rounded up
- **THEN** the app shows a low life warning with the life left and that all the run XP is lost if life reaches 0, with its current amount
- **THEN** the warning suggests Rest when Rest can be used, a sanctuary, or going back to the entrance to Retreat

#### Scenario: Low life warning is shown once per run
- **WHEN** the low life warning was already shown in the current run, including a resumed run
- **THEN** the app does not show it again

#### Scenario: Run saved before the warning existed
- **WHEN** a run saved without the low life or turn back warning flags is resumed
- **THEN** the run loads and those warnings can still be shown

### Requirement: Run safety warnings do not stack
The dungeon exploration view SHALL show at most one run safety warning per action and SHALL never cover a run result or the fight victory result with one.

#### Scenario: Several warnings meet their condition in one action
- **WHEN** one action meets the conditions of more than one run safety warning
- **THEN** only the first by priority is shown: turn back, then low life, then low energy
- **THEN** the others are shown after a later action that still meets their condition

#### Scenario: Action ends the run or wins a fight
- **WHEN** the action completes the dungeon or depletes life or energy
- **THEN** no run safety warning is shown
- **WHEN** the action wins a fight that does not end the run
- **THEN** the warning is shown after the victory result is dismissed

### Requirement: Low energy warning says all run XP is lost
The low energy warning SHALL say that all the run XP is lost if energy reaches 0, including the XP earned after the warning, and SHALL give the current amount.

#### Scenario: Warning with run XP
- **WHEN** the low energy warning is shown with 20 run XP earned
- **THEN** it says "If it reaches 0, the expedition ends and you lose all your run XP (now 20)." ("Si llega a 0, la expedición termina y perdés toda tu XP de expedición (ahora 20)." in Spanish)

#### Scenario: Warning without run XP
- **WHEN** the low energy warning is shown before any run XP is earned
- **THEN** it says that all the run XP earned from then on is lost if energy reaches 0
