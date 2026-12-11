## ADDED Requirements

### Requirement: No orphan words in the fight log
A fight log sentence that wraps SHALL never leave a single word alone on its last line: the last two words of every displayed sentence are joined by a non-breaking space. The entry texts used by the game logic stay unchanged.

#### Scenario: Dodged attack in English
- **WHEN** "Your Strike: Rat dodged it" does not fit on one line
- **THEN** the second line reads "dodged it", not "it"

#### Scenario: Blocked attack in English
- **WHEN** "Your Aimed Strike: bounced off Rat's armor" does not fit on one line of the S23 fight log
- **THEN** it breaks before "Rat's armor", never leaving "armor" alone, also on a build without ICU line-breaking data
