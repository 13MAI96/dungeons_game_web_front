## ADDED Requirements

### Requirement: Reputation help states its current purpose
The reputation stat help SHALL say how reputation is earned (+1 per monster defeated in a completed dungeon, none on Retreat), that it is never spent, that for now it gives nothing else, and that its use is coming in a future update.

#### Scenario: Player opens the reputation help
- **WHEN** the player taps the reputation bar
- **THEN** the help ends with "Coming soon: a use for your reputation level, in a future update." ("Próximamente: un uso para tu nivel de reputación, en una futura actualización.")

### Requirement: Life help states the death penalty value
The life stat help SHALL say that at 0 life the expedition ends, the run XP is lost and the player loses `DEATH_MAX_LIFE_PENALTY_PERCENT` percent of maximum life until the next level up, with the percentage filled in from the rule.

#### Scenario: Player opens the life help
- **WHEN** the player taps the life bar or reads the Level Up stat guide
- **THEN** the help says "10% of your maximum life until you level up" ("el 10% de tu vida máxima hasta que subas de nivel")
