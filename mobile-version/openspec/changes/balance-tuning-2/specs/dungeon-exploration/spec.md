## ADDED Requirements

### Requirement: Treasure result states its numbers
The mobile app SHALL tell the player exactly what a treasure gave or took, in the selected language.

#### Scenario: Treasure success message
- **WHEN** the player collects a treasure and the roll succeeds
- **THEN** the exploration feedback line shows the run XP and energy gained, for example "Treasure! +12 run XP, +3 energy"
- **THEN** in Spanish it shows "¡Tesoro! +12 de XP de expedición, +3 de energía"

#### Scenario: Treasure trap message
- **WHEN** the player collects a treasure and the roll fails
- **THEN** the exploration feedback line and the damage overlay show "It was a trap: −2 life"
- **THEN** in Spanish they show "Era una trampa: −2 de vida"

#### Scenario: How-to-play treasure text
- **WHEN** the player reads the sanctuary and treasure page of the how-to-play guide
- **THEN** it states the success roll, the run XP (12), the energy refill (10 percent) and the trap damage (2 life) from the rule constants
