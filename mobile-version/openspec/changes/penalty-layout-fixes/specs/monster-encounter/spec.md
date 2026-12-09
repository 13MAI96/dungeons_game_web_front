## ADDED Requirements

### Requirement: Encounter fits a phone screen in its worst case
The monster encounter SHALL keep the monster name, every attack button and Flee fully on a portrait phone screen (logical height 844) without overlap, also with the death penalty hint, four attacks and a long monster name.

#### Scenario: Long monster name
- **WHEN** the monster name with its level is wider than its column at the header font size
- **THEN** the font shrinks, down to 14 px, until the name fits on one line
- **THEN** the level prefix and number ("Nv. 25") are joined by a non-breaking space and never split

#### Scenario: Long attack cost line
- **WHEN** an attack's cost line (damage, energy, mana and notes such as "−10 armadura") is wider than its button
- **THEN** its parts move closer together and then its font shrinks, down to 10 px, until it fits

#### Scenario: Worst case on the Galaxy S23
- **WHEN** a level-10 Mage with a death penalty fights a level-25 Bat in Spanish on a 1440x3088 screen
- **THEN** the monster name, the four attack buttons and Flee are fully inside the screen and do not overlap
- **THEN** no attack button text is cut
