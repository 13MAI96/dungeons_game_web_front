## ADDED Requirements

### Requirement: Progression stat bars are labelled with clear XP names
The mobile game SHALL label the reputation bar and both experience bars with a short text next to their icon, on every screen that shows them. The two experience counters SHALL be named after what they do: level experience ("Level XP" / "XP nivel") fills the level bar, and run experience ("Run XP" / "XP expedición") is the provisional experience of the current expedition. The reputation bar SHALL be labelled "Reputation" / "Reputación". Each label SHALL be the same name the stat help shows for that stat.

#### Scenario: Labelled progression bars
- **WHEN** the hub, the exploration view or the monster encounter view shows the reputation, level experience or run experience bar
- **THEN** the bar shows its label next to the icon, in the active language
- **THEN** the label matches the title of that stat's help popup
- **THEN** the other stat bars stay icon-only

#### Scenario: Labels fit small phones
- **WHEN** a labelled bar is shown on a 1080x2220, 1080x2400 or 1440x3088 screen in English or Spanish
- **THEN** the label is not trimmed and the row stays within the screen width

#### Scenario: Tapping a label opens the help
- **WHEN** the player taps the label of the reputation bar
- **THEN** the reputation help opens, as for a tap on its icon or bar

### Requirement: Stat help explains reputation and both kinds of experience
The stat help SHALL explain, in English and Spanish, what reputation is for, how run experience is kept or lost, and what level experience does, without changing any game rule.

#### Scenario: Reputation help
- **WHEN** the player opens the reputation help
- **THEN** it says reputation grows only by completing a dungeon, by one for each monster defeated in it, and that filling the bar reaches the next reputation level

#### Scenario: Run experience help
- **WHEN** the player opens the run experience help
- **THEN** it says run experience is added to level experience on Retreat at the entrance or when the dungeon is completed
- **THEN** it says run experience is lost if energy or life runs out

#### Scenario: Level experience help
- **WHEN** the player opens the level experience help
- **THEN** it says level experience fills the level bar and gives points to spend in Progression on a level up
- **THEN** it says run experience is added to it on Retreat or completion

### Requirement: Experience wording is consistent across screens
Every text that mentions experience earned during a run or saved experience SHALL use the same two terms as the bars: "run XP" / "XP de expedición" and "level XP" / "XP de nivel". This covers the retreat summary, the abandon and depletion results, the low-energy warning, the victory screen, the dungeon completion reward and the tutorial. The former names "Dungeon XP" / "XP mazmorra" and "Total XP" / "XP total" SHALL no longer appear.

#### Scenario: Retreat summary uses both terms
- **WHEN** the player retreats with run experience
- **THEN** the summary says the run XP was added to the level XP and shows the level XP progress toward the next level

#### Scenario: Warnings and victory use run XP
- **WHEN** the low-energy warning, a depletion result or a fight victory mentions experience earned in the expedition
- **THEN** it calls it run XP ("XP de expedición" in Spanish)

#### Scenario: Tutorial uses the bar names
- **WHEN** the player reads the experience and Retreat tutorial pages
- **THEN** they name the Run XP bar and say run XP is added to level XP on Retreat or completion
