## ADDED Requirements

### Requirement: Every objective of a generated dungeon is reachable
The dungeon generator SHALL place walls (BLOCK) so that every monster, treasure (QUEST) and sanctuary can be reached from the entrance by orthogonal moves through non-wall cells. Monster, treasure and sanctuary cells count as passable for this rule (a player can fight or flee through a monster). The same seed and player level SHALL always build the same dungeon.

#### Scenario: Objectives reachable at every level
- **WHEN** dungeons are generated for player levels 1 through 15 with many seeds
- **THEN** in every dungeon a breadth-first search from the entrance over non-wall cells reaches every monster, treasure and sanctuary

#### Scenario: Generation is deterministic
- **WHEN** a dungeon is generated twice with the same seed and player level
- **THEN** both dungeons have the same size and the same location types at the same coordinates

#### Scenario: The way home may cross a monster
- **WHEN** the player has fled from a monster and moved past it, so that every way back to the entrance crosses a living monster
- **THEN** the player can still step onto that monster's cell (starting the encounter) and continue toward the entrance
