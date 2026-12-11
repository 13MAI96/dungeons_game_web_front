## 1. Implementation
- [x] 1.1 Level Up list passes drags to its ScrollContainer (`_let_drags_scroll()`)
- [x] 1.2 Class section first in the list, opened at the top
- [x] 1.3 Level Up life row with the reduced maximum and the penalty hint
- [x] 1.4 Class cards with descriptions from the data, confirmation, chosen class card with feedback
- [x] 1.5 Hub header "Level N · Class"
- [x] 1.6 EN/ES strings (`LEVEL_CLASS_CHOICE_HINT`, `CLASS_*`, `HUB_LEVEL_WITH_CLASS`)

## 2. Verification
- [x] 2.1 `tests/verify_class_choice_ui.gd`, `tests/verify_level_up_scroll.gd`, `tests/verify_localization.gd`; full suite passing
- [ ] 2.2 `openspec validate class-choice-ui` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.3 Manual check on a phone: drag scrolling on Level Up, class cards fit at 1440x3088 (English and Spanish)

## 3. Follow-up (not in this change)
- [x] 3.1 Implement or remove the passive class abilities (Mana Shell, Shield Wall, Quick Hands): implemented in change `class-passives` (DNG-56)
