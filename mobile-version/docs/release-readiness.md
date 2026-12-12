# Release readiness plan — Dungeons mobile 1.0

Status date: 2026-11-14. Source: code review, spec gap analysis, store-requirements research and a
150-run automated play-through of the real game scene (see "Evidence" at the end).

**Verdict:** technically stable (15/15 tests, 17/17 specs valid, no crashes in 150 bot runs), but not
releasable yet: progression is effectively blocked, several rules can be exploited, and the build is not
in a format Google Play accepts.

## Step 1 — Gameplay bug fixes ✅ done (2026-11-14)

OpenSpec change `release-gameplay-fixes` (archived). Verified by `tests/verify_release_fixes.gd`, a code review and an Android emulator check of the back key.

| # | Problem | Fix |
|---|---|---|
| 1.1 | Sanctuary heals without limit (step off and back on) | A sanctuary restores once per dungeon, then counts as visited. **Reversed 2026-12-07** by the owner: a sanctuary now fully restores on every visit (OpenSpec change `sanctuary-full-restore`) |
| 1.2 | A winning blow that spends the last energy forfeits the run | Resolve monster defeat / dungeon completion before the depletion check |
| 1.3 | Save can be lost if the app dies while saving | Atomic replace (write temp file, rename over), fall back to the temp file on load, check write errors |
| 1.4 | Android back gesture quits the app from any screen | Disable quit-on-back; back navigates (close modal → previous screen → confirm leave/quit) |
| 1.5 | Killing the app mid-run avoids the death penalty and loses the run | Persist the active run (map, position, monster) at every action and on pause; Load Game resumes it |
| 1.6 | Earned level-ups are invisible until Progression is opened | Pending-progression dot also shows for convertible level-ups |
| 1.7 | Fight does nothing when the attack cannot be paid | Fight is disabled with an explanation; Flee stays available |
| 1.8 | Mage armor growth `0.5` truncates to 0 | Integer growth in data + test that every class growth is a positive integer |
| 1.9 | Start Game overwrites an unreadable save without asking | Confirm whenever a save file exists, readable or not |

## Step 2 — Balance ✅ done (2026-11-14)

OpenSpec change `progression-balance`. Measured with `tools/playtest.gd` (6 games × 80 runs, cautious bot):

| Metric | Before | After |
|---|---|---|
| Dungeons completed | 0% | 56% |
| Ran out of energy | 66% | 6% |
| Died | 5% | 4.8% |
| Runs to level 2 / 10 / 20 | ~140 / never / never | 5 / 25 / 54 |
| Level 10+ dungeons completed | 0% | 51% |

Main changes: basic attack 3 damage / 1 energy; Strength adds damage; easier level-1 monsters; monster XP × 4;
bounded monster count at every level; post-10 thresholds grow ~11% per level instead of 120%; narrower monster
level ranges. Guarded by `tests/verify_balance.gd`. Known: levels 5–9 are easy (~87% completed).

Update 2026-12-01 (`balance-tuning-2`, DNG-26/27/28/32): level 1 ends at 70 XP (level 2 after ~3.2 runs),
Armor +2 per point, monster levels 5–9 get 2.75 points per level (levels 5–9 now ~72–77% completed),
treasures give 12 XP and 10% energy. Details: `docs/balance-tuning-2026-12-01.md`.

Update 2026-12-07 (`difficulty-retune`): after sanctuaries became an unlimited full restore (DNG-43) levels 5–9 were
~99% completed. From player level 5 only half the dungeons have a sanctuary, and monster levels 5–9 get 3.5 points
per level (was 2.75): levels 5–9 back to ~61–72% completed, level 10 after ~20 runs, levels 1–4 unchanged.
Details: `docs/balance-tuning-2026-12-07.md`.

## Step 3 — Scope decisions (owner)

| Item | Options | Effort |
|---|---|---|
| Attack selection + abilities (Heavy Attack, class attacks, passives) | Build (spec already requires one action per available attack) | M |
| Status effects (poison, fatigue, dizziness) | Build or delete unused data | M |
| Challenge Dungeon, Shop ("Coming soon") | Build (L each) or remove buttons (S, needs spec change) | S–L |
| Equipment | Post-1.0 (no design anywhere) | L |
| Contradictory specs (D20 face vs no raw rolls, "2 to 5 attacks", "Manage Equipment" label) | Resolve | S |

## Step 4 — Polish

- App identity: real launcher icon (adaptive 432×432 layers + monochrome), name (project is "Mobile Version"), version 1.0.0, logo on the menu, splash.
- Audio (music, SFX, volume/mute setting), basic motion (hit flash, bar tween, overlay fade).
- First-run "how to play" (energy loss forfeits run XP, rest costs mana, retreat only at entrance, death sequels can delete the save).
- Localize monster / attack / class names; fix Spanish typos ("Dano" → "Daño").
- Credits and asset licences (icons from SVG Repo — verify licence).
- Ad slot: ✅ AdMob integrated (2026-12-11, DNG-22, OpenSpec change `admob-banner-ads`): Poing Studios plugin v5.1.0,
  anchored adaptive banner on menu/hub/settings/level up only, Google UMP consent before any ad request, Settings →
  Privacy options, INTERNET/ACCESS_NETWORK_STATE/AD_ID permissions, privacy policy draft (`docs/privacy-policy.md`).
  Debug builds use Google's test IDs; release builds need the real IDs in `config/admob.cfg` (git-ignored) or the
  `DUNGEONS_ADMOB_ANDROID_*` environment variables, otherwise they show no ads. See the README "Ads" section.

## Step 5 — Google Play

| Item | Level |
|---|---|
| Play Console personal account (US$25), identity + phone + device verification | Blocker (owner) |
| AAB build: Gradle build template and `use_gradle_build=true` ✅ done (DNG-22, AdMob needs it); still to do: export format AAB, JDK 17, NDK 29.0.14206865 | Blocker |
| Verify `PAGE_ALIGNMENT_16K` with bundletool | Required |
| Privacy policy page: the app now shows AdMob ads, so it is no longer "no data collected". Fill the TODOs (developer name, contact email, date) in `docs/privacy-policy.md`, publish it at a public URL, link it in the listing (and optionally in-game) | Required (owner) |
| Listing EN/ES: name (30), short (80), full (4000), 512×512 icon, 1024×500 feature graphic, ≥ 2 phone screenshots (1080×1920) | Required |
| App content: **Ads = Yes ("Contains ads")**; **Advertising ID = Yes** (purpose: advertising, declared in App content → Advertising ID); **Data safety**: declare what the Google Mobile Ads SDK collects — device or other IDs (advertising ID), approximate location (from IP), app interactions / diagnostics; collected and shared with Google for advertising/analytics/fraud prevention; encrypted in transit; not required to use the app only where consent applies (see Google's guide "Data disclosure for Google Mobile Ads SDK"); IARC rating (answer the ads questions), audience 13+ (not designed for children: keep ads non-child-directed) | Required (owner) |
| AdMob console (owner): create the app (link it to the Play listing once published) and an **anchored adaptive banner** ad unit; put both IDs in `config/admob.cfg` (or CI secrets) — never in the repo; publish the GDPR (European regulations) message in *Privacy & messaging*; add `app-ads.txt` on the developer website listed in Play; set the payments profile | Required (owner) |
| Verify a release build with real IDs on a phone (banner shows, consent form in the EEA via a test device, Privacy options) before uploading; never click your own live ads (use test devices) | Required (owner) |
| Internal test → closed test with ≥ 12 testers for 14 consecutive days → production access review (~7 days) | Blocker, ~3–4 weeks |
| Back up the upload keystore (`~/.android/keystores/`) | Blocker |
| Already compliant: target API 36, 64-bit, 16 KB alignment, edge-to-edge | Done |

iOS (optional): needs a Mac with Xcode 26 and the Apple Developer Program (US$99/yr).

## Evidence

- Automated play-through: headless bot driving `scenes/main.tscn` through its public methods (two policies × 150 runs).
- Static code review (code-reviewer agent), spec-by-spec gap analysis and store research (general-purpose agents), 2026-11-14.
