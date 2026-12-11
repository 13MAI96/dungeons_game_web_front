## ADDED Requirements

### Requirement: Gap before the Level Up scrollbar
The Level Up list SHALL keep `ALLOCATION_SCROLLBAR_GAP` (10 px) between its content and the vertical scrollbar; the life penalty hint SHALL end at the same right edge as the stat rows.

#### Scenario: Penalty hint
- **WHEN** the Level Up screen shows "(máx. −4 hasta subir de nivel)" under the life row
- **THEN** the hint ends where the rows end and does not touch the scrollbar
