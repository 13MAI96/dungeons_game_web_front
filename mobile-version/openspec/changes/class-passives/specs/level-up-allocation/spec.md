## ADDED Requirements

### Requirement: Class cards describe the passive
Each class card SHALL describe the class passive with its amount and its unlock level, and the free bonus line SHALL state the stat gains the rule gives and the next level that gives them.

#### Scenario: Knight card
- **WHEN** a level-10 player without a class opens the allocation view
- **THEN** the Knight card reads "Passive from level 10: Shield Wall, +2 armor in fights."
- **THEN** it reads "Every 2 levels, free (next at level 12): Life +5 · Armor +2"

#### Scenario: Spanish Thief card
- **WHEN** the language is Spanish
- **THEN** the Thief card reads "Pasiva desde el nivel 10: Manos rápidas, +1 de energía después de cada combate que ganás (hasta tu máximo)."
