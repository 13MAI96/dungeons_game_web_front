## Context

`_create_stat_bar()` in `main.gd` builds every stat row: icon, an optional text label, the bar and the value column (DNG-18). A stat gets the label when it is in `STAT_BAR_LABEL_KEYS`. Until now only the two XP counters were in it, because they share an icon style. The label column is 82 px on compact rows (every current screen) and 96 px otherwise; `verify_stat_bars.gd` rejects a trimmed label and any horizontal overflow at 1080x2220, 1080x2400 and 1440x3088 in English and Spanish.

## Goals / Non-Goals

**Goals:** a player can tell what the trophy bar is and which XP is at risk without opening the help; the help, the results and the tutorial use the same two names; the labels fit the existing column.

**Non-Goals:** changing what reputation does, how XP is earned or kept, the stat order (DNG-19) or the row layout (DNG-18). Exploration messages, map taps and the action buttons belong to DNG-20 and are not touched.

## Decisions

1. **Names.** Options considered for the two XP counters:
   - *"Total XP" / "Run XP".* "Total" still suggests it already includes the run XP, which was the confusion.
   - *"Saved XP" / "Run XP".* Clear about risk, but does not say what the XP is for.
   - *"Level XP" / "Run XP" (chosen).* Each name says what the bar does: one fills your level, the other belongs to the current run. In Spanish "XP nivel" / "XP expedición", because the Spanish texts already call a run an "expedición" ("Expedición finalizada", "¿Abandonar la expedición?"). "Mazmorra" is kept for the place itself.
   Labels are the short form; running text uses "level XP" / "run XP" and "XP de nivel" / "XP de expedición", which read naturally in a sentence and still contain the label words.

2. **Reputation label.** "Reputation" / "Reputación", the existing stat name, instead of a shorter "Fame" / "Fama": the dungeon completion reward already says "+N reputation", so one name is kept everywhere.

3. **One source for the label and the help title.** The labels stay the `STAT_*` name keys of `stat_help.gd`, so renaming is a text change only: no new msgid, no stale one.

4. **Fit.** Measured at `UiTheme.FONT_STAT` (12 px, fallback font): "XP expedición" 81 px, "Reputación" 66, "Reputation" 65, "Run XP" 41, "Level XP" 49, "XP nivel" 46. The longest fits the 82 px compact column, so the column keeps its width. The widths become named constants (`STAT_LABEL_WIDTH_COMPACT`, `STAT_LABEL_WIDTH`) so the new test can measure every label against the column.

5. **Reputation help.** It says only what the rules do: it grows only when a dungeon is completed (+1 per defeated monster; a Retreat gives none), it is never spent, and filling the bar reaches the next reputation level (`CombatRules.apply_reputation_progression`). It does not promise rewards the game does not give.

## Risks / Trade-offs

- "XP expedición" leaves 1 px in the compact column. A longer future label would be trimmed; `verify_stat_labels.gd` and `verify_stat_bars.gd` fail if that happens.
- The reputation row on the hub now starts its bar after the label column, like the XP row below it, so its track is shorter. Both rows now line up.
