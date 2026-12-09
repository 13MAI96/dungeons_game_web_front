## MODIFIED Requirements

### Requirement: Player can abandon an expedition
The dungeon exploration view SHALL let the player abandon the expedition from any cell outside an encounter. Abandoning (system back on the dungeon map, then Abandon) SHALL end the run exactly like life reaching 0 (DNG-54): the run XP is lost, maximum life drops by the death penalty until the next level up, and the save is deleted when maximum life reaches 0. Abandon SHALL NOT be offered during a fight. Closing or killing the app during a run SHALL NOT count as abandoning: the run is saved and resumed.

#### Scenario: Abandon applies the death penalty
- **WHEN** the player with 7 run XP and no penalty abandons the expedition
- **THEN** the run XP is lost and the level XP is unchanged
- **THEN** maximum life drops by `CombatRules.get_death_life_penalty()` until the next level up
- **THEN** the Defeat result starts with "You abandoned the expedition: it counts as a death." and says the run XP and maximum life lost

#### Scenario: Abandon on the last life
- **WHEN** the next death would take maximum life to 0 and the player abandons
- **THEN** the save is deleted and Game over is shown on the main menu

#### Scenario: Dialog states the cost
- **WHEN** the player presses back on the dungeon map
- **THEN** the dialog says abandoning counts as a death and states the run XP and the maximum life it costs, with an "Abandon" button ("Abandonar" in Spanish)
- **WHEN** the next death would delete the save
- **THEN** the dialog says the hero would be lost and the save deleted

#### Scenario: Abandon is cancelled
- **WHEN** the player cancels the abandon confirmation
- **THEN** exploration continues unchanged

#### Scenario: No abandon during a fight
- **WHEN** the player presses back during a monster encounter
- **THEN** no abandon dialog is shown

#### Scenario: Closing the app is not an abandon
- **WHEN** the app is closed during a run and the game is loaded again
- **THEN** the run resumes with its run XP and no death penalty
