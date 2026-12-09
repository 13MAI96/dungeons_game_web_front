## ADDED Requirements

### Requirement: Tutorial paging keeps its buttons in place
The "how to play" tutorial SHALL offer Previous on every page after the first (in Skip's place; back still closes the tutorial), and SHALL keep one card height (its tallest page for the current width and language) and the same Next / Done position on every page.

#### Scenario: Paging forward and back
- **WHEN** the player moves through the tutorial pages
- **THEN** the card height and the Next / Done button rect do not change
- **WHEN** the player presses Previous
- **THEN** the previous page is shown
