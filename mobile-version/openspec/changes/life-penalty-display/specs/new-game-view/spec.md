## ADDED Requirements

### Requirement: Hub life bar shows the maximum after the death penalty
The hub life bar SHALL use the maximum life after any death penalty (`life` minus `life_sequel_penalty`) as its maximum, and SHALL show how much maximum life is missing while a penalty is active.

#### Scenario: Healed hero after a death
- **WHEN** the player has 10 trained life, a death penalty of 4 and 6 current life
- **THEN** the hub life bar reads "6/6" and its track is full
- **THEN** a hint under the life bar reads "(max −4 until level up)" ("(máx. −4 hasta subir de nivel)" in Spanish)

#### Scenario: No penalty
- **WHEN** the player has no death penalty
- **THEN** the hub life bar uses the trained life as its maximum
- **THEN** no penalty hint is shown

#### Scenario: Level up clears the hint
- **WHEN** the player levels up while a death penalty is active
- **THEN** the penalty hint disappears
- **THEN** the life bar uses the trained life as its maximum again

#### Scenario: Level Up rows keep the trained value
- **WHEN** the player opens the Level Up screen
- **THEN** each life preview row uses the trained life stat as its maximum
