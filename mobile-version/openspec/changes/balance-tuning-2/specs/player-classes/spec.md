## ADDED Requirements

### Requirement: Class armor growth scales with the base armor growth
The mobile game SHALL keep each class's armor growth in the same proportion to the base armor growth (2 per point): the Mage gets half of it, the Thief the same and the Knight double.

#### Scenario: Class armor growth per point
- **WHEN** the player has selected a class and assigns a point to armor
- **THEN** a Mage gains 1 armor
- **THEN** a Thief gains 2 armor
- **THEN** a Knight gains 4 armor

#### Scenario: Automatic armor increments use the base growth
- **WHEN** a Knight gains a level that matches the class automatic increment cadence
- **THEN** the automatic armor increment adds the base armor growth of 2
