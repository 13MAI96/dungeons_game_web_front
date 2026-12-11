## ADDED Requirements

### Requirement: Class passives apply from level ten
Each class SHALL have one passive ability, active from its unlock level (10) for that class only, whose amount is defined in the ability data (`passive_amount`). Mana Shell (Mage) SHALL restore that much mana after every fight round the player attacks in; Shield Wall (Knight) SHALL add that much armor to the fight rolls against the player; Quick Hands (Thief) SHALL restore that much energy after every won fight. Restored mana and energy SHALL never exceed their maximum.

#### Scenario: Mana Shell after a round
- **WHEN** a level-10 Mage with 2 of 10 mana attacks with Strike and the monster survives
- **THEN** the Mage has 3 mana

#### Scenario: Mana Shell at full mana
- **WHEN** a level-10 Mage with full mana fights a round
- **THEN** mana stays at its maximum

#### Scenario: Shield Wall in fights
- **WHEN** a monster attacks a level-10 Knight with 6 armor
- **THEN** the roll it needs is the one against 8 armor
- **THEN** the Knight's armor stat is still 6

#### Scenario: Quick Hands after a win
- **WHEN** a level-10 Thief with 5 energy wins a fight with a 1-energy Strike
- **THEN** the Thief has 5 energy

#### Scenario: Other classes and lower levels
- **WHEN** the player is level 9, has no class, or has another class
- **THEN** the passive does not apply

### Requirement: Free class bonus matches the rule
The free bonus every 2 levels SHALL give, for each automatic increment, the increment times the base stat growth of that stat, on reaching a level that is a multiple of the cadence with a class chosen.

#### Scenario: Mage reaches level 12
- **WHEN** a Mage levels up from 11 to 12
- **THEN** maximum mana rises by 4 without spending points
