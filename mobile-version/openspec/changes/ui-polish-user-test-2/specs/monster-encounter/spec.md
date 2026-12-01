## ADDED Requirements

### Requirement: Fight log keeps a fixed height
The monster encounter view SHALL reserve a fixed height for the fight log and SHALL show each entry on one line, so the encounter layout does not move as the log fills.

#### Scenario: Long entries stay on one line
- **WHEN** a fight log entry is longer than the log width, for example with a long monster name such as "Escorpión gigante"
- **THEN** the entry is shown on one line and ends with an ellipsis
- **THEN** it does not wrap to a second line

#### Scenario: Encounter layout does not move while the log fills
- **WHEN** the log goes from 0 to 4 entries on a 1080x2220 or 1440x3088 portrait phone, in Spanish, with the longest monster name and log lines
- **THEN** the monster name, the portraits, the stat bars and the Fight and Flee buttons keep the same position and size
- **THEN** the monster name stays fully on screen
