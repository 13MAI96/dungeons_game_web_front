## 1. Implementation
- [x] 1.1 `passive_amount` on the three passives in `data/player_abilities.json` (and the fallback copy)
- [x] 1.2 `CombatRules`: active passives by level and class, Mana Shell per round, Quick Hands per won fight (capped), Shield Wall in the armor counted by fight rolls
- [x] 1.3 Victory result line for Quick Hands; no fight-log line for Mana Shell (would flood the four-entry log)
- [x] 1.4 Class cards: passive line and "next at level N" on the free bonus line (EN/ES)
- [x] 1.5 Playtest bot `class=<id>` option

## 2. Verification
- [x] 2.1 `tests/verify_class_passives.gd`, `tests/verify_class_choice_ui.gd`; full suite passing
- [x] 2.2 Playtest before/after per class (`tools/playtest.gd -- runs=50 games=3 class=<id>`, see CHANGELOG 2026-12-11)
- [ ] 2.3 `openspec validate class-passives` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.4 Manual check on a phone: class cards with the passive line fit (English and Spanish)
