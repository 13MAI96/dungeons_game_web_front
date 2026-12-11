## ADDED Requirements

### Requirement: No orphan word in dialogs and multi-line texts
Dialog bodies (confirmations, run-safety warnings, run results, the fight victory), tutorial page bodies, the stat help description and the other multi-line wrapping texts (class cards, Level Up and hub hints, the monster attack list) SHALL NOT leave a single word alone on the last line of a paragraph, in every language, when moving one more word down fits. A paragraph that fits on one line SHALL be shown unchanged, the fix SHALL NOT add a line, and the text SHALL be laid out again when the label's width changes or the language changes.

#### Scenario: Low life warning in Spanish
- **WHEN** the "Vida baja" warning body would wrap its last word alone
- **THEN** the last line of that paragraph holds at least its last two words

#### Scenario: Tutorial pages
- **WHEN** a tutorial page is shown at the phone width in English or Spanish
- **THEN** no paragraph of its body ends with a single word on its own line

#### Scenario: Screen resize
- **WHEN** a dialog is open and the window gets narrower
- **THEN** its body is laid out again for the new width without an orphan word
