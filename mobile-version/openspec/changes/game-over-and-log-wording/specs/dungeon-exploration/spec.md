## ADDED Requirements

### Requirement: Low-life warning says when the next death deletes the save
When the low-life warning is shown and dying now would take maximum life to 0 (the death penalty from `CombatRules.get_death_life_penalty()` is at least the current maximum life), the warning SHALL say plainly that the hero would be lost and the save deleted, instead of the run XP and maximum life it would otherwise cost. The decision SHALL come from the death rule itself, not from a separate threshold.

#### Scenario: Next death deletes the save
- **WHEN** the low-life warning is shown
- **AND** the next death would take maximum life to 0 (with the 10 % rule: maximum life is 1)
- **THEN** the warning says "You have N life left. If you die now, this hero is lost and the save is deleted: your maximum life would reach 0." ("Te quedan N de vida. Si morís ahora, este héroe se pierde y la partida se borra: tu vida máxima llegaría a 0.")
- **THEN** it still suggests Rest when Rest can be used, a sanctuary, or going back to the entrance to Retreat

#### Scenario: Next death does not delete the save
- **WHEN** the low-life warning is shown
- **AND** maximum life would stay above 0 after the death penalty
- **THEN** the warning keeps the usual text with the run XP and "N maximum life until you level up", and does not say the hero would be lost
