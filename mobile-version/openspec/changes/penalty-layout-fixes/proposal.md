## Why

Two layout bugs show up once a death penalty is active and the "(max −N until level up)" hint (DNG-46) sits under the life bar:

- **DNG-47:** on Explore or when a saved run is loaded, the dungeon map was drawn at about half size with lots of empty space until the first step. The map cell size is computed from the HUD height (`explore_hud.get_combined_minimum_size()`). The hint label is rebuilt with every stat refresh and autowraps; until the container gives it its width it wraps word by word, so the HUD reported a minimum height of ~690 px instead of ~190 px and the map came out at the 24 px minimum cell. Nothing redrew the map once the layout settled.
- **DNG-48:** in the fight with the hint, all four attacks and a long monster name ("Murciélago Nv. 25", wrapped onto two lines) the encounter needed 887 px of the 844 px logical screen: the monster name was cut at the top, Flee at the bottom, and Chispa arcana's cost line ("2 1 2 −10 armadura", 185 px) was cut inside its 157 px button.

## What Changes

- **Map refit after layout (DNG-47):** `main.gd` remembers the drawn cell size (`map_rendered_cell_size`) and listens to the exploration HUD's `resized` signal; once the HUD settles it redraws the map (deferred, outside the container sort) if the size it allows changed. The first rendered frame already shows the full-size map.
- **Monster name (DNG-48):** the space before the level becomes a non-breaking space ("Nv. 25" never splits) and the name font shrinks from the header size (20) down to 14 until the name fits on one line of its column; longer names still wrap at 14.
- **Fight panels (DNG-48):** stat rows of the monster and player fight panels are 3 px apart instead of 5 (`ENCOUNTER_STAT_SEPARATION`).
- **Attack buttons (DNG-48):** a cost line wider than its button first tightens its spacing (8 → 4 px), then shrinks its font one step at a time (13 → at least 10). The width is measured from the texts because a label's minimum size follows a font change only later.

The worst case now needs 829 of 844 px. No texts, saves or translations change.

## Capabilities

### Modified Capabilities
- `dungeon-exploration`: the map is sized correctly on the first frame, also with the penalty hint.
- `monster-encounter`: the encounter fits a phone screen with the penalty hint, four attacks and a long monster name.

## Impact

`scripts/main.gd`, `scripts/attack_buttons.gd`. New tests: `tests/verify_map_entry_size.gd`, `tests/verify_fight_layout_fits.gd`.
