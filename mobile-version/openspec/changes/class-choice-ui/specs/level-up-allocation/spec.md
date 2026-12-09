## ADDED Requirements

### Requirement: Level Up list scrolls by dragging
The level-up allocation view SHALL scroll its list when a touch drag starts anywhere on it, including on buttons and cards, and a tap SHALL still press the control under it.

#### Scenario: Drag on a button scrolls
- **WHEN** the player drags the list starting on a − or + button
- **THEN** the list scrolls
- **THEN** no point is staged

#### Scenario: Tap still stages a point
- **WHEN** the player taps + without moving
- **THEN** one point is staged

### Requirement: Class choice is first and explained
From level 10 without a class, the level-up allocation view SHALL show the class choice as the first item of the list, each class with a description of its real effect (attacks it unlocks, growth per point, free bonus every 2 levels).

#### Scenario: Class section on top
- **WHEN** the player is level 10 without a class and opens the allocation view
- **THEN** the list starts with "Choose Class" and one card per class

#### Scenario: Mage describes Arcane Spark
- **WHEN** the class cards are shown
- **THEN** the Mage card names the Arcane Spark attack with its damage, armor ignored and mana cost

### Requirement: Class choice is confirmed
Choosing a class SHALL ask for confirmation, stating that the class cannot be changed, and SHALL give feedback after choosing.

#### Scenario: Confirm the class
- **WHEN** the player taps "Choose Mage" and accepts "Choose Mage?"
- **THEN** the player is a Mage and the list shows "Your class: Mage" with "Class chosen!"

#### Scenario: Cancel keeps the choice open
- **WHEN** the player taps "Choose Mage" and cancels
- **THEN** the player has no class and the class cards are still shown

### Requirement: Level Up life matches the hub
The level-up allocation view SHALL show life with the maximum after the death penalty and the same penalty hint as the hub.

#### Scenario: Life after a death
- **WHEN** the player has 18 life, trained life 20 and a death penalty of 2, and opens the allocation view
- **THEN** the life row reads "18/18" followed by "(max −2 until level up)"
