## ADDED Requirements

### Requirement: Fight panel shows the fight armor
The player's armor bar on the fight panel SHALL show the armor counted in the fight rolls, including the armor a class passive adds in fights (Shield Wall). Screens outside fights SHALL keep showing the base armor stat, and the armor stat itself SHALL NOT change.

#### Scenario: Knight with Shield Wall in a fight
- **WHEN** a level-10 Knight with 16 armor is in a fight
- **THEN** the fight panel armor bar reads "18/18"
- **THEN** tapping it shows the Armor help ending with "Shield Wall adds +2 armor in fights; this bar already counts it." ("Muro de escudos suma +2 de armadura en los combates; esta barra ya lo cuenta." in Spanish)
- **THEN** the hub armor bar reads "16/16" and the Knight's armor stat is still 16

#### Scenario: Knight below level 10
- **WHEN** a level-9 Knight with 16 armor is in a fight
- **THEN** the fight panel armor bar reads "16/16" and its help does not mention Shield Wall

### Requirement: Armor help depends on whose armor it is
The Armor help SHALL include the energy refund sentence only for the player's armor. A monster's armor bar SHALL show the Armor help without it.

#### Scenario: Monster armor help
- **WHEN** the player taps the monster's armor bar in a fight
- **THEN** the help reads "Protection. The higher it is, the higher the d20 roll an attacker needs to hit." with no refund sentence

#### Scenario: Player armor help
- **WHEN** the player taps their own armor bar (hub, exploration, Level Up or fight panel)
- **THEN** the help also says "When it blocks a monster's attack, you recover 1 energy, up to 3 times per fight."

## MODIFIED Requirements

### Requirement: Fight log reports armor block refunds
When the player's armour blocks a monster's attack and that block restores energy, the fight log SHALL report the refund on the blocked attack's own line, in the player's language, wrapped without an orphan word like every fight log line, so the round takes no extra line.

#### Scenario: Refund line in English
- **WHEN** the player's armour blocks a Rat's Bite and restores 1 energy
- **AND** the language is English
- **THEN** the blocked attack's line reads "Rat's Bite: bounced off your armor, +1 energy"
- **THEN** the round takes two fight log lines

#### Scenario: Refund line in Spanish
- **WHEN** the player's armour blocks a Rat's Bite and restores 1 energy
- **AND** the language is Spanish
- **THEN** the blocked attack's line reads "Mordida de Rata: rebotó en tu armadura, +1 de energía"

#### Scenario: No line past the cap
- **WHEN** the player's armour blocks a monster's attack after the fight's refunds are used up
- **THEN** the blocked attack's line reads "Rat's Bite: bounced off your armor" with no refund

#### Scenario: Armor help explains the refund
- **WHEN** the player opens the Armor help of their own armor or the tutorial energy page
- **THEN** the text says that an armour block gives back 1 energy, up to 3 times per fight
