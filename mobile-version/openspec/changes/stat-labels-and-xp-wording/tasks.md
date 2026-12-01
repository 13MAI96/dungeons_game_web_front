## 1. Implementation
- [x] 1.1 `main.gd`: add reputation to `STAT_BAR_LABEL_KEYS`; name the label column widths (`STAT_LABEL_WIDTH_COMPACT`, `STAT_LABEL_WIDTH`)
- [x] 1.2 EN/ES labels: "Level XP" / "XP nivel", "Run XP" / "XP expedición", "Reputation" / "Reputación"
- [x] 1.3 Stat help: reputation (what it is for), run XP (lost on energy or life loss, added on Retreat or completion), level XP (fills the level bar); life and energy help use "run XP"
- [x] 1.4 Same wording in the retreat summary, abandon and depletion results, low-energy warning, victory screen, completion reward and tutorial

## 2. Verification
- [x] 2.1 New `tests/verify_stat_labels.gd`: labels on hub, exploration and fight panel in EN/ES, equal to the help names; labels fit the compact column; help mentions the rules; no retired wording or duplicate msgid in the .po files; result and tutorial texts use the two terms; a real tap on the reputation label opens its help
- [x] 2.2 `tests/verify_retreat_feedback.gd` expects the new summary texts; `verify_stat_bars.gd`, `verify_stat_help.gd`, `verify_localization.gd` pass unchanged; full suite passing
- [ ] 2.3 `openspec validate stat-labels-and-xp-wording` and archive (OpenSpec CLI not installed on this machine)
- [ ] 2.4 Manual check on a phone (English and Spanish)
