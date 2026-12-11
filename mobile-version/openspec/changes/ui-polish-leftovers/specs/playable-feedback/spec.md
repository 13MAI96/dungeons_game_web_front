## ADDED Requirements

### Requirement: Consistent punctuation of messages and labels
Message lines SHALL end with a full stop (or "!" / "?") in every language: each line of a dialog body (run results, run-safety warnings, confirmations, the fight victory and dungeon-complete results, including short amount lines such as "+4 run XP.") and each sentence message under the map (treasure, trap, sanctuary, wall, unreachable room, fled). Labels SHALL NOT end with a full stop: titles, buttons, captions and hints, stat values, outcome tags, fight-log entries and a bare list of amounts such as the Rest result.

#### Scenario: Treasure results
- **WHEN** a treasure succeeds or is a trap
- **THEN** the map message reads "Treasure! +12 run XP, +3 energy." or "It was a trap: −2 life." ("¡Tesoro! +12 de XP de expedición, +3 de energía." / "Era una trampa: −2 de vida.")

#### Scenario: Dungeon complete
- **WHEN** the last monster is defeated
- **THEN** every line of the result ends with a full stop: "Enemy defeated: Rat.", "+4 run XP.", "Dungeon complete: +41 level XP, +5 reputation.", "Level XP: 36 run XP + 5 completion bonus (1 per monster)."

#### Scenario: Rest result stays a label
- **WHEN** the player rests
- **THEN** the map message is the amount list "+3 life, +2 energy, −5 mana" without a full stop

### Requirement: Run-safety warnings dim the map
The turn-back, low-life and low-energy warnings SHALL use the same backdrop as the confirmation dialogs, so the dungeon map stays visible behind them, dimmed. Run results (dungeon completed, expedition ended, defeat) SHALL keep their almost opaque backdrop.

#### Scenario: Low life after loading a run
- **WHEN** the player loads a saved run with 1 life and takes one step
- **THEN** the "Low life" warning opens over the visible, dimmed map

### Requirement: No orphan word in the map message
A map message that would wrap only its last word SHALL break before its last two words instead.

#### Scenario: Spanish sanctuary message
- **WHEN** "Santuario: vida, energía y maná restaurados al máximo." does not fit on one line
- **THEN** "máximo." is not alone on the second line
