## 1. Map size on entry (DNG-47)
- [x] 1.1 `main.gd`: `map_rendered_cell_size`, `_on_explore_hud_resized()` and `_refit_map_to_layout()` redraw the map when the settled HUD allows another cell size
- [x] 1.2 `tests/verify_map_entry_size.gd`: Explore and loading a run with the penalty (EN/ES, 1440x3088) draw the same cell size on the first frame as after a step

## 2. Fight screen fits (DNG-48)
- [x] 2.1 `main.gd`: `_get_monster_name_with_level()` (non-breaking space before the level) and `_fit_monster_name_font()` (one line, 20 → 14 px, also on resize)
- [x] 2.2 `main.gd`: `ENCOUNTER_STAT_SEPARATION` (3 px) for both fight stat panels
- [x] 2.3 `attack_buttons.gd`: `_fit_details()` / `_measure_details_width()` fit the cost line inside its button
- [x] 2.4 `tests/verify_fight_layout_fits.gd`: worst case (penalty hint, four attacks, "Murciélago Nv. 25") at 1440x3088, 1080x2220 and 1080x1920: name, buttons and Flee on screen and not overlapping, name on one line, no button text cut

## 3. Verification
- [x] 3.1 Full suite (`tools/run_tests.sh`) passing
- [ ] 3.2 Manual check on the S23 (owner, after merge)
