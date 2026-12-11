## ADDED Requirements

### Requirement: Mage card states when Mana Shell works
The Mage class card SHALL say that Mana Shell restores mana after each round the player attacks, matching the rule (a flee attempt is not an attack round).

#### Scenario: Mage card wording
- **WHEN** a level-10 player without a class opens the allocation view
- **THEN** the Mage card reads "Passive from level 10: Mana Shell, +1 mana after each round you attack (up to your maximum)."
- **THEN** in Spanish it reads "Pasiva desde el nivel 10: Escudo de maná, +1 de maná después de cada ronda en la que atacás (hasta tu máximo)."

#### Scenario: Failed flee gives no mana
- **WHEN** a level-10 Mage fails to flee
- **THEN** Mana Shell restores no mana
