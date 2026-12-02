## MODIFIED Requirements

### Requirement: Encounter actions include attacks and flee
The monster encounter view SHALL show one button per attack the player has unlocked and a flee action in the lower portion of the screen while the monster is alive. Each attack button SHALL show the attack's translated name, its damage (Strength bonus included) and its energy and mana costs, plus a note when the attack has an accuracy bonus. Pressing an attack button SHALL fight one round with that attack.

#### Scenario: Combat actions are visible
- **WHEN** the player is in an active monster encounter and the monster is alive
- **THEN** the lower action area shows one button for each currently unlocked attack, in data order (Strike first)
- **THEN** each attack button shows the attack name, its damage, its energy cost and, when it costs mana, its mana cost
- **THEN** an attack with an accuracy bonus also shows the dodge chance it removes, e.g. "−25% dodge" / "−25% esquiva"
- **THEN** the lower action area shows a flee action

#### Scenario: Player picks an attack
- **WHEN** the player presses the button of one of their attacks
- **THEN** the round is fought with that attack: its energy and mana cost are spent and its damage and accuracy are used
- **THEN** the fight log names that attack when it is dodged or blocked

#### Scenario: Only one attack is unlocked
- **WHEN** the player has a single unlocked attack
- **THEN** its button fills the whole row, like the single Fight button before attack selection

#### Scenario: Several attacks are unlocked
- **WHEN** the player has two or more unlocked attacks
- **THEN** the buttons are laid out two per row; a last button alone fills its row
- **THEN** every attack button is at least the standard touch height (`UiTheme.BUTTON_HEIGHT`)

#### Scenario: Layout does not move between rounds
- **WHEN** a round is fought, or an attack becomes unaffordable and shows its reason
- **THEN** the fighters, the fight log, the attack buttons and Flee keep their size and position
- **THEN** with four attacks (a level-10 Mage) the whole encounter fits 1440x3088 and 1080x2220 screens in English and Spanish

#### Scenario: Flee succeeds
- **WHEN** the player selects flee during a monster encounter
- **AND** the D20 roll plus player speed minus monster speed is greater than 0
- **THEN** the system subtracts 1 from the player's current energy
- **THEN** the app closes the encounter and returns to dungeon exploration
- **THEN** the monster location remains unvisited

#### Scenario: Flee fails
- **WHEN** the player selects flee during a monster encounter
- **AND** the D20 roll plus player speed minus monster speed is less than or equal to 0
- **THEN** the system subtracts 1 from the player's current energy
- **THEN** the monster performs a normal attack
- **THEN** the monster encounter remains visible if the player is not depleted
- **THEN** the player can attempt to flee again

### Requirement: Unaffordable attacks are disabled
The monster encounter view SHALL disable each attack the player cannot pay and explain why inside its button, keeping the other attacks and Flee available.

#### Scenario: Player lacks mana for one attack
- **WHEN** the encounter is shown and current mana is below an attack's mana cost
- **THEN** that attack's button is disabled
- **AND** instead of its costs the button shows "Needs <cost> mana" / "Necesitás <cost> de maná"
- **AND** the attacks the player can pay stay enabled and Flee remains available

#### Scenario: Player lacks energy for one attack
- **WHEN** current energy is below an attack's energy cost
- **THEN** that attack's button is disabled and shows "Needs <cost> energy" / "Necesitás <cost> de energía" (energy is reported first when both are missing)

#### Scenario: Player cannot pay any attack
- **WHEN** the encounter is shown and no unlocked attack can be paid
- **THEN** every attack button is disabled with its reason
- **AND** feedback explains that resources are insufficient
- **AND** Flee remains available
