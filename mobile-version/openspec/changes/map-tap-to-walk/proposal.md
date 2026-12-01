## Why

User test 2 (2026-11-26): after DNG-20 only the four cells next to the player react to a tap. Taps on cells further away, on diagonals and on walls do nothing and say nothing, so the player cannot tell whether the tap was missed or refused. Walls are also drawn almost as dark as unexplored cells, so it is hard to see where the dungeon is blocked. Vikunja task DNG-33.

## What Changes

- **Tap any reachable cell to walk there:** a tap on any map cell other than the player's own walks there along the shortest known path (`DungeonPaths.find_walk_path()`, the BFS of DNG-29). Every step is a normal `move_player()` call, so energy, location effects, encounters, run-safety warnings and saves are exactly those of the D-pad. Steps are shown one by one (0.15 s apart by default, `map_walk_step_seconds`; tests use 0).
- **The walk stops on any event:** a fight, a run result or energy running out, a warning or any dialog or overlay, a location message (a fresh sanctuary), an unresolved treasure, or the entrance. Any other move or action (D-pad, Rest, Retreat, Collect Treasure, another map tap) cancels it.
- **Feedback for taps that cannot walk:** a seen wall shows "That's a wall" ("Eso es una pared"); a cell with no known walkable path shows "Can't reach that square" ("No podés llegar a ese casillero"), on the exploration feedback line.
- **Distinct wall look:** seen walls are drawn in a lighter slate stone with a light edge and a dark brick pattern, drawn in code. Unexplored cells stay near-black and flat; an unseen wall looks like any other unexplored cell.
- The input cooldown (DNG-9) still swallows taps; the map keeps its size (no layout change).
- New EN/ES strings: `MAP_TAP_WALL`, `MAP_TAP_UNREACHABLE`.

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: map cells can be tapped to walk to any reachable cell; unreachable taps give feedback; walls are drawn distinctly.

## Impact

`scripts/main.gd` (tap handling, walk, wall drawing), `scripts/dungeon_paths.gd` (`find_walk_path()`, `is_walk_destination()`; `steps_to_entrance()` now built on it), `localization/menu.en.po`, `localization/menu.es.po`, new `tests/verify_map_tap_to_walk.gd`, and `tests/verify_map_interaction.gd` (taps on far and diagonal cells no longer do nothing). No rule, balance or save-format change.
