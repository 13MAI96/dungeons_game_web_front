## ADDED Requirements

### Requirement: Attacks may define an accuracy bonus
The player ability data SHALL accept an optional integer `accuracy_bonus` on attacks. Each point makes the attack one d20 step harder to dodge (5 percentage points of dodge chance). A missing field means 0.

#### Scenario: Attack without accuracy bonus
- **WHEN** an attack does not define `accuracy_bonus`
- **THEN** it resolves exactly as before

#### Scenario: Attack with accuracy bonus
- **WHEN** an attack defines `accuracy_bonus`
- **THEN** the defender's required dodge roll is raised by that value (see attack-resolution-rules)

### Requirement: Level 1 offers a choice of attacks
The player ability data SHALL include Aimed Strike (`aimed_strike`), a level-1 attack for every class with less damage than Strike, the same energy cost, no mana cost and an accuracy bonus, so a level-1 player can choose between a stronger and a surer blow.

#### Scenario: New player's attacks
- **WHEN** a level-1 player opens an encounter
- **THEN** Strike (3 damage, 1 energy) and Aimed Strike (2 damage, 1 energy, accuracy bonus 5) are both available

#### Scenario: Aimed Strike pays off against high-dodge monsters
- **WHEN** the attack matchup report (`tools/attack_matchups.gd`) compares the energy the playtest bot's default build needs to kill each monster with one attack only
- **THEN** at levels 1 to 3 Aimed Strike needs less energy than Strike against the two fastest monsters, Wasp and Bat, and at levels 7 and 10 against all four high-dodge monsters (Wasp, Bat, Wolf, Kobold)
- **THEN** at every measured level up to 10 Strike needs less energy against the slow monsters (Snake, Golem, Giant Scorpion)

### Requirement: Unlocked attacks follow level and class
The mobile game SHALL offer in fights every active ability of type `attack` whose unlock level, class requirement and simple-skill choice the player meets, derived from the player's level and class rather than stored in the save.

#### Scenario: Attacks unlock with level
- **WHEN** a player without class reaches level 5
- **THEN** Strike, Aimed Strike and Heavy Attack are offered

#### Scenario: Class attacks
- **WHEN** a level-10 player has chosen the Mage class
- **THEN** Arcane Spark is also offered
- **WHEN** the player has chosen another class
- **THEN** Arcane Spark is not offered

#### Scenario: Save from before attack selection
- **WHEN** a save that only lists Strike in `attacks` is loaded
- **THEN** every attack the saved level and class unlock is offered
- **THEN** no new field is added to the saved player
