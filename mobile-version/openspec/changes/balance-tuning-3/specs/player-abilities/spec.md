## ADDED Requirements

### Requirement: Heavy Attack and Arcane Spark break armour
The player ability data SHALL support the optional attack fields `armor_piercing` (armor points of the defender the attack ignores) and `strength_bonus_multiplier` (times the Strength damage bonus is added, 1 when absent). Heavy Attack and Arcane Spark SHALL use them so each is the attack that needs the least energy against some monsters.

#### Scenario: Heavy Attack values
- **WHEN** the player abilities are loaded
- **THEN** Heavy Attack (level 5) deals 4 damage, costs 2 energy and no mana, has Strength bonus multiplier 2 and armour piercing 10

#### Scenario: Arcane Spark values
- **WHEN** the player abilities are loaded
- **THEN** Arcane Spark (level-10 Mage) deals 2 damage, costs 1 energy and 2 mana, and has armour piercing 10

#### Scenario: Matchup niches
- **WHEN** `tools/attack_matchups.gd` compares the attacks of the playtest bot's default build at levels 7 and 10
- **THEN** Heavy Attack needs the least energy against Giant Scorpions (levels 7 and 10) and Golems (level 10)
- **THEN** Aimed Strike needs the least energy against Bats and Wasps
- **THEN** Strike still needs the least energy against Snakes
- **WHEN** the player is a level-10 Mage built the same way
- **THEN** Arcane Spark needs the least energy against Golems and Giant Scorpions
