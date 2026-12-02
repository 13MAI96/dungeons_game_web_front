## ADDED Requirements

### Requirement: Encounter shows armour piercing
The monster encounter SHALL show an attack's armour piercing on its button.

#### Scenario: Piercing note
- **WHEN** an attack button belongs to an attack with armour piercing
- **THEN** its cost line shows "−N armor" / "−N armadura" after the costs
- **THEN** the whole cost line fits inside a half-width button on a 390 px wide screen, in English and Spanish
