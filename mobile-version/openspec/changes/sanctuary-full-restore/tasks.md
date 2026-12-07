## 1. Rule
- [x] 1.1 `CombatRules.apply_sanctuary(player)`: restore life, energy and mana to `SANCTUARY_RESTORE_PERCENT` (100) of their maximum on every call; remove `SANCTUARY_PERCENT_MIN/MAX`, the optional percent arguments, the location argument and the single-use check
- [x] 1.2 `main.gd`: never mark a sanctuary visited; apply it on every entry, also when an older save already marked it visited; keep the sanctuary colour on the map
- [x] 1.3 Tap-to-walk still stops on a sanctuary because its message is shown on every entry (no code change)

## 2. Texts
- [x] 2.1 `COMBAT_SANCTUARY` (EN/ES) says life, energy and mana were fully restored; `COMBAT_SANCTUARY_USED` removed
- [x] 2.2 Tutorial sanctuary page: `TUTORIAL_SANCTUARY_BODY` (EN/ES, voseo) and `tutorial.gd` arguments (restore percent + the five treasure numbers)
- [x] 2.3 Run-safety warnings ("find a sanctuary (blue room)") checked: still correct, unchanged
- [x] 2.4 `INDEX.md` glossary and `docs/release-readiness.md` row 1.1 note the reversal

## 3. Tools
- [x] 3.1 `tools/playtest_bot.gd`: a sanctuary is a target whenever the bot is hurt or tired, and a reachable one beats heading home to retreat
- [x] 3.2 `tools/analyze_balance.gd`: reports the share of dungeons with a sanctuary and the restore percent
- [x] 3.3 Playtest before/after, 400 runs per allocation (`tools/playtest.gd -- runs=40 games=10 seed=1 allocation=<a>`), numbers in proposal.md

## 4. Verification
- [x] 4.1 `verify_combat_rules.gd`, `verify_location_effects.gd` and `verify_release_fixes.gd` (`_check_sanctuary_reuse_heals_fully`: two entries into the same sanctuary heal fully, show the message and leave it unvisited; an older-save visited sanctuary still heals and stays blue; resumed run keeps the sanctuary usable)
- [x] 4.2 Full suite (`tools/run_tests.sh`) passing
- [ ] 4.3 `openspec validate sanctuary-full-restore` and archive (OpenSpec CLI not installed on this machine, DNG-24)
- [ ] 4.4 Manual check on a phone (EN/ES message, tutorial page, sanctuary stays blue)
