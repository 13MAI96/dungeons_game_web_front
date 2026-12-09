## MODIFIED Requirements

### Requirement: Polished exploration wording
Exploration texts SHALL use correct singular forms, full sentences, consistent terms and explain the numbers they show.

#### Scenario: One life left
- **WHEN** the low-life warning shows with 1 life left in Spanish
- **THEN** it starts with "Te queda 1 de vida."

#### Scenario: Resting with full life
- **WHEN** Rest restores 0 life, 2 energy and spends 5 mana
- **THEN** the result reads "+2 energy, −5 mana" ("+2 de energía, −5 de maná")

#### Scenario: Treasure cost
- **WHEN** the player stands on an unopened treasure
- **THEN** the button reads "Collect Treasure · 1 energy" ("Recolectar Tesoro · 1 energía")

#### Scenario: Dungeon complete
- **WHEN** a dungeon with 5 monsters is completed with 36 run XP
- **THEN** the result says "+41 level XP" and "Level XP: 36 run XP + 5 completion bonus (1 per monster)."
