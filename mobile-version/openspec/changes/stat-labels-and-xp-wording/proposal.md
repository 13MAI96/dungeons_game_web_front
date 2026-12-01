## Why

In a user test, players did not know what the green trophy bar ("0/10") on the hub was: it is the reputation bar, but it has no label. They were also confused by the two XP bars, "Total XP" / "XP total" and "Dungeon XP" / "XP mazmorra": nothing said which one is at risk and which one levels you up. Vikunja task DNG-23.

## What Changes

- **The reputation bar gets a label.** "Reputation" / "Reputación" sits next to the trophy icon, in the same label column as the XP bars, on the hub and on the fight panel.
- **Clearer XP names.** "Total XP" becomes **"Level XP"** / **"XP nivel"**: it is the XP that fills the level bar. "Dungeon XP" becomes **"Run XP"** / **"XP expedición"**: the XP of the current expedition, which the Spanish texts already call "expedición". The labels reuse the stat help names (`STAT_EXPERIENCE`, `STAT_DUNGEON_EXPERIENCE`, `STAT_REPUTATION`), so the bar and its help popup always say the same thing. The translation keys stay the same; only their texts change.
- **Stat help explains the progression stats** (DNG-7 popup):
  - Reputation: your fame, which only completing a dungeon raises (+1 per monster defeated), is never spent, and fills toward the next reputation level.
  - Run XP: not saved yet; added to level XP on Retreat or when the dungeon is completed; lost if energy or life runs out.
  - Level XP: your saved XP; it fills the level bar and receives your run XP on Retreat or completion.
- **One wording everywhere.** In running text the two kinds are "run XP" / "XP de expedición" and "level XP" / "XP de nivel". This covers the retreat summary (`RESULT_RETREATED_*`), the abandon and depletion results, the low-energy warning, the victory screen, the dungeon completion reward, the tutorial pages and the life and energy help. The hub hints do not mention XP and are unchanged.
- No rule, value or save change. The combat and treasure overlays ("You gained %s experience") and the exploration messages are left as they are.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `app-shell`: progression stat bars are labelled, and the help and every result use the same two XP terms.
- `new-game-view`: the hub labels its reputation and level XP bars.

## Impact

`scripts/main.gd` (`STAT_BAR_LABEL_KEYS` gains reputation; new `STAT_LABEL_WIDTH_COMPACT` / `STAT_LABEL_WIDTH` replace the inline 82 / 96 px), `localization/menu.en.po`, `localization/menu.es.po` (texts only, no new or removed msgid). New `tests/verify_stat_labels.gd`; `tests/verify_retreat_feedback.gd` expects the new summary texts.
