## MODIFIED Requirements

### Requirement: Monster stats scale by random level points
The mobile game SHALL scale generated monster stats by assigning random stat points for each monster level above 1, with more points per level for monster levels 5 to 9.

#### Scenario: Level one monster uses base template stats
- **WHEN** a generated monster level is 1
- **THEN** the monster uses the base stats from its JSON template
- **THEN** no level scaling points are assigned

#### Scenario: Higher level monster receives scaling points
- **WHEN** a generated monster level is greater than 1
- **THEN** a monster of level 2 to 4 or level 10 and above receives 2 random stat points for every level above 1
- **THEN** a monster of level 5 to 9 receives 3.5 random stat points for every level above 1, rounded down over all its levels
- **THEN** a level-4 monster receives 6 points, a level-5 monster 14, a level-7 monster 21, a level-9 monster 28 and a level-10 monster 18
- **THEN** each random point targets life, mana, armor, speed, or strength
- **THEN** the selected stat increases by 5 life, 4 mana, or 1 armor, speed or strength
