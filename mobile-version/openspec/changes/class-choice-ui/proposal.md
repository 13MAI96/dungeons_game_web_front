## Why

- On the Level Up (Progresión) screen a touch drag on the list did not scroll it: only the thin scrollbar worked (Vikunja DNG-50). The − / + buttons, the stat guide card and the class buttons stopped the drag.
- The class choice ("Elegir Clase", level 10) sat at the bottom, under every stat description, so players did not find it (DNG-50).
- After a death Level Up showed life as the trained value ("18/20") with no hint, while the hub showed "18/18 (máx. −2 hasta subir de nivel)" (DNG-50, follow-up of DNG-46).
- Choosing a class was a single tap with no description, no confirmation and no feedback, and the hub never showed the class (DNG-51).

## What Changes

- **Drag scrolling (DNG-50):** every control inside the Level Up list that stopped mouse input (Buttons, PanelContainers) now passes it to the ScrollContainer (`MOUSE_FILTER_PASS`), so a drag that starts anywhere on the list scrolls it. Taps still press the buttons; a drag past the deadzone cancels the press.
- **Class section on top (DNG-50):** the class section is the first item of the list, under a highlighted "Choose Class" title and a hint (unlocks at level 10, sets what each point gives, can't be changed). The screen opens scrolled to the top.
- **Life like the hub (DNG-50):** the Level Up life row uses the maximum after the death penalty ("18/18") plus the same "(max −2 until level up)" hint, so the number seen on Level Up is the one the hub shows after confirming. This replaces the "Level Up keeps the trained `life`" exception of `life-penalty-display`: the level up does not clear the penalty when the screen is opened only to spend reserved points.
- **Class cards (DNG-51):** each class shows its role, the attack it unlocks (Mage: Arcane Spark, with damage, armor ignored and mana cost), its growth per point and its free bonus every 2 levels, built from `data/player_classes.json` and `data/player_abilities.json`. Passive class abilities are not described: their effects are not implemented in the combat rules yet.
- **Confirmation (DNG-51):** "Choose Mage" opens "Choose Mage?" / "This hero will be a Mage for the rest of the game: the class can't be changed later." (`CombatRules.select_player_class()` refuses a second choice).
- **Feedback and hub (DNG-51):** after choosing, the class section becomes "Your class: Mage" with "Class chosen! …" and the class description; the hub header reads "Level 10 · Mage".

## Capabilities

### Modified Capabilities
- `level-up-allocation`: drag scrolling, class section on top with descriptions and confirmation, life row like the hub.
- `new-game-view`: the hub shows the chosen class next to the level.

## Impact

`scripts/main.gd` (class section: `_rebuild_class_choices()`, `_create_class_option()`, `_create_chosen_class_card()`, `_get_class_description_lines()`, `_request_player_class()`, `_select_player_class()`, `_let_drags_scroll()`; `_show_confirmation()` takes `text_args`; `_update_hub_header()`; Level Up life row; `show_trained_life` removed), `localization/menu.en.po`, `localization/menu.es.po`. Tests: new `tests/verify_class_choice_ui.gd` and `tests/verify_level_up_scroll.gd`; `tests/verify_localization.gd` walks the class confirmation, chosen class and hub. No rule or save-format change.
