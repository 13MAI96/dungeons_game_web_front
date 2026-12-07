## MODIFIED Requirements

### Requirement: Exploration resolves special location effects
The dungeon exploration view SHALL apply rule-derived location effects when the player enters or uses actions in special dungeon locations.

#### Scenario: Entering sanctuary restores player status
- **WHEN** the player moves into a `SANCTUARY` location
- **THEN** the system restores current life, energy and mana to their maximum
- **THEN** the exploration feedback says the sanctuary fully restored life, energy and mana ("Sanctuary: life, energy and mana fully restored" / "Santuario: vida, energía y maná restaurados al máximo")
- **THEN** the sanctuary location remains unvisited so the effect triggers again on every future visit

#### Scenario: Re-entering the same sanctuary
- **WHEN** the player leaves a sanctuary and enters it again in the same run
- **THEN** life, energy and mana are restored to their maximum again
- **THEN** the sanctuary message is shown again
- **THEN** a tap-to-walk path that reaches the sanctuary stops there

#### Scenario: Quest location exposes collect action
- **WHEN** the player moves into an unresolved `QUEST` location
- **THEN** the lower action area shows a collect-treasure action
- **THEN** the quest is not resolved until the user selects the collect-treasure action

#### Scenario: Resolving quest location consumes energy and marks visited
- **WHEN** the player resolves a `QUEST` location
- **THEN** the system subtracts 1 from the player's current energy
- **THEN** the system grants experience when the D20 roll is between 10 and 20 inclusive
- **THEN** the system applies trap damage when the D20 roll is below 10
- **THEN** the quest location is marked visited

#### Scenario: Rest action uses recovery rule
- **WHEN** the player selects Rest during dungeon exploration
- **AND** the player has at least 5 current mana
- **AND** current life or current energy is below its maximum
- **THEN** the system restores 20 percent of maximum energy, rounded, up to maximum energy
- **THEN** the system restores 30 percent of maximum life, rounded, up to maximum life
- **THEN** the system does not restore mana
- **THEN** the system subtracts 5 current mana
- **THEN** the exploration feedback shows the real result, for example "+3 life, +5 energy, −5 mana" ("+3 de vida, +5 de energía, −5 de maná" in Spanish)

#### Scenario: Rest remains available between dungeon runs
- **WHEN** a previous dungeon disabled actions while exiting
- **AND** the player begins or continues a new active dungeon on an empty location
- **AND** current life or current energy is below its maximum
- **THEN** Rest is enabled
- **AND** full current mana does not prevent using Rest

#### Scenario: Rest action requires mana
- **WHEN** the player selects Rest during dungeon exploration
- **AND** the player has less than 5 current mana
- **THEN** life, energy, and mana remain unchanged

#### Scenario: Location effect depletes player
- **WHEN** a dungeon location effect reduces player current life or current energy to zero or less
- **THEN** the app exits the dungeon run
- **THEN** the player loses current experience gained during the dungeon run

## ADDED Requirements

### Requirement: Sanctuaries stay usable for the whole run
The dungeon exploration view SHALL show a sanctuary as usable for the whole run and the how-to-play guide SHALL describe the unlimited full restore.

#### Scenario: Sanctuary keeps its colour
- **WHEN** the player has already used a sanctuary in this run
- **THEN** its map cell still uses the sanctuary colour, not the visited-room colour

#### Scenario: Older saves with a used sanctuary
- **WHEN** a run saved before this change is resumed and its sanctuary is marked visited
- **THEN** entering that sanctuary still fully restores life, energy and mana
- **THEN** its map cell uses the sanctuary colour

#### Scenario: How-to-play sanctuary text
- **WHEN** the player reads the sanctuary and treasure page of the how-to-play guide
- **THEN** it states that a sanctuary restores 100 percent of life, energy and mana every time the player enters it, as many times as wanted, with the percent read from the rule constant
- **THEN** the treasure part still states the energy cost, success roll, run XP, energy refill and trap damage from the rule constants
