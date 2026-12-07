## Why

DNG-42 "Map generation: level-1 map with no path". In the 2026-12-02 balance playtest (`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=tank`, `docs/balance-tuning-2026-12-02.md`) one run in 400 stopped as `no_path@L1(5x5,6 monsters)`: the playtest bot found no step to take in a level-1 dungeon. The ticket suspected the map generator (an objective walled off from the entrance).

Investigation (reproduced at seed 1, map dumped when the bot stopped): **the map was fine; the bot was wrong.** Every cell of the dungeon was reachable from the entrance. The bot had fled from the monster next to the entrance, which leaves it standing on that monster's cell, then stepped past it into a dead end (a wall on one side, another living monster on the other). With little energy left it headed home, but its path search never crosses a living monster, so the only way back (through the monster it had fled from) did not count and it reported `no_path`. A player in the same spot simply walks onto the monster and fights or flees again.

The generator already guarantees reachability by construction (`DungeonGenerator._ensure_objectives_reachable()` clears every wall on an L-shaped route from the entrance to each monster, treasure and sanctuary), but nothing tested it.

## What Changes

- **Playtest bot (`tools/playtest_bot.gd`):** when no monster-free path leads home, the bot looks for a path home that may cross living monsters and steps onto the first one (starting a fight), instead of giving up with `no_path`. `_step_toward()` gets an optional `through_monsters` flag; the normal search is unchanged.
- **Generator:** no change. Its reachability guarantee is now covered by a test.
- **New `tests/verify_dungeon_reachability.gd`:** generates 4 500 dungeons (player levels 1–15 × 300 seeds) and checks that every monster, treasure and sanctuary is reachable from the entrance through non-wall cells; checks that generation stays deterministic per seed; and replays the exact failing state of the 2026-12-02 run (map, position, energy) to check that the bot steps onto the monster instead of reporting `no_path`.

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: the reachability rule of generated maps is stated precisely (non-wall cells, every monster / treasure / sanctuary, deterministic per seed).

## Impact

`tools/playtest_bot.gd`, new `tests/verify_dungeon_reachability.gd`. Game code, saves and generated maps are unchanged, so playtest numbers only move for runs that used to stop as `no_path` (one tank run in 400 at seed 1).
