## Context

The low-energy warning (DNG-4, `energy-loss-feedback`) is a one-time result modal with a flag in the saved dungeon. It waits for a visible feedback overlay and for the fight victory result. This change adds two more warnings of the same kind and a permanent display of the way back, without resizing the map.

## Decisions

1. **Path computation in its own script.** `scripts/dungeon_paths.gd` has static, scene-free functions: `steps_to_entrance(dungeon, from)` (BFS over the four move directions) and `return_energy_cost(steps)`. They are tested on hand-built grids.
2. **Which cells count.** Only cells the player could walk now: `visible` (seen on the map), not `BLOCK`, and without a living monster (stepping there starts a fight, not a step). A defeated monster's cell counts. The player's own cell always counts, even during an encounter. The player always came from the entrance through such cells, so a path normally exists. Without one, the caption falls back to the DNG-17 text "Return to the green entrance to retreat".
3. **Energy needed = steps × `ENERGY_MOVE_COST` + `ENERGY_RETREAT_COST`.** Arriving on the entrance with 0 energy already ends the run, and Retreat spends 1 more (spending the last point on Retreat is a success). So "6 steps · 7 energy" is the real minimum to get out. A plain steps × move cost would be one short.
4. **Where the return cost is shown.** The map cells are height-limited: 44 px on both target phones (1080x2220 → 410x844 logical, 1440x3088 → 393x844). A new 18 px row plus the stack separation would cost about 4 px per cell. Instead the return cost reuses the Retreat caption line (DNG-17), which already reserves its height and is only filled away from the entrance, the only place the way back matters. The caption becomes "Retreat at the green entrance: 6 steps · 7 energy" ("Retirate en la entrada verde: 6 pasos · 7 energía"). It still says why Retreat is disabled, and it adds the cost. With a two-digit cost it measures 341 px (EN) and 338 px (ES), against a 361 px (393 wide) and 378 px (410 wide) line. Map cell size before and after: 44 px → 44 px on both phones in both languages (`tests/verify_run_safety.gd` prints and checks it). The singular key is used for one step.
5. **Warning colour.** The caption uses `RETURN_COST_WARNING_COLOR` (a lighter `UiTheme.DANGER`, readable as a 14 px caption on the dark background) while `current_energy <= cost + RETURN_COST_MARGIN_STEPS × ENERGY_MOVE_COST` (margin 2 steps). It goes back to normal after a Rest or a sanctuary.
6. **"Turn back now" vs low energy.** They are separate warnings with a shared outcome: "turn back now" uses the same tight condition as the colour, and when shown it also sets `low_energy_warned`. Its message states the energy needed, the energy left and the run XP at risk, which is everything the low-energy warning would say. If low energy was shown first (25% threshold), "turn back now" can still appear later. That is the case from the user test: low energy early, then too far from the exit.
7. **Low life.** Threshold `max(1, ceil(max_life × 30%))`: 6/20 in the user test, 3/10 at level 1. Rest is suggested only when `CombatRules.get_rest_block_reason()` is empty (enough mana; life is not full by definition). The message has two lines: the risk (life left, run XP lost, permanent life penalty) and the advice.
8. **Priority and stacking.** `_warn_about_run_safety()` replaces `_warn_if_energy_low()` at the same call sites (move, fight, flee, collect treasure). It shows at most one warning per action, in this order:
   1. turn back (most urgent and actionable);
   2. low life (one hit can end the run);
   3. low energy (earliest, broadest hint).

   The losing warning is not flagged, so it appears after the next action that still meets its condition. Run results always win: completion and depletion return before the check, and `_show_run_warning` ignores a delayed warning once the run is ending. The fight victory result is shown first, and the warning waits for its Continue (`run_warning_after_victory`). A visible damage or XP overlay delays the warning by `LOW_ENERGY_WARNING_DELAY_SECONDS`.
9. **Saved flags.** `turn_back_warned` and `low_life_warned` live in `dungeon` next to `low_energy_warned`. They are read with `dungeon.get(flag, false)`, so a run saved before this change resumes normally and can still warn.
10. **DNG-30 wording.** "you lose all your run XP (now N)" / "perdés toda tu XP de expedición (ahora N)". Every warning uses it. The variants without run XP say "you lose all the run XP you earn" / "perdés toda la XP de expedición que ganes".
11. **Playtest bot.** `main.is_run_warning_visible()` tells the bot which result-modal titles are in-run warnings, so it dismisses them and keeps classifying only real run results.

## Relation to unarchived changes

`energy-loss-feedback` adds "Low energy is warned before it ends the run". `retreat-feedback` adds "Disabled Retreat explains how to retreat", whose scenario quotes the old caption text. Both are still unarchived, so this change adds new requirements instead of modifying them. When archiving, archive those two first. The caption text in `retreat-feedback`'s scenario is then refined by "Way back to the entrance is shown" below: the fallback text remains for the no-path case.

## Risks

- A longer caption could be trimmed on a phone narrower than 360 logical px. It is trimmed with an ellipsis, not wrapped, so the layout still never moves.
