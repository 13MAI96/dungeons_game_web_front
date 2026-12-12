## 1. Plugin and build
- [x] 1.1 Poing Studios godot-admob-plugin v5.1.0 in `addons/admob/`, Android binaries for Godot 4.7.2 (`ads` only)
- [x] 1.2 Gradle build on, INTERNET/ACCESS_NETWORK_STATE permissions, Gradle template git-ignored and installed by the tools scripts
- [x] 1.3 `addons/dungeons_admob_ids` export plugin: test IDs in debug, real IDs from `config/admob.cfg` / environment in release, no ads without them

## 2. Game
- [x] 2.1 `scripts/admob_ids.gd` (ID selection, config loader, log-safe description)
- [x] 2.2 `scripts/ad_banner.gd` + `scripts/admob_backend.gd`: UMP consent, SDK init, anchored adaptive banner, screens, slot height, collapse, retries
- [x] 2.3 Settings → Privacy options (EN/ES)

## 3. Docs
- [x] 3.1 `docs/privacy-policy.md` (EN/ES, contact TODO)
- [x] 3.2 README, release-readiness (owner's Play Console steps), CHANGELOG

## 4. Verification
- [x] 4.1 `tests/verify_admob_banner.gd`; `verify_ui_shell` simulates a loaded banner; full suite passing
- [x] 4.2 Debug APK builds with the Gradle template
- [ ] 4.3 `openspec validate admob-banner-ads` and archive (OpenSpec CLI not installed, DNG-24)
- [ ] 4.4 Check on a real phone (banner, consent form in the EEA, Privacy options)
