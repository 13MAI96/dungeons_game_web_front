## Why

DNG-22: the game reserves a bottom banner slot (`AdSlotConfig`) but shows no ads. The owner wants
AdMob banner ads on the non-gameplay screens, with Google's consent flow (GDPR/UMP), no real ad
IDs in the repository and a privacy policy.

## What Changes

- **Plugin.** Poing Studios godot-admob-plugin **v5.1.0** (<https://github.com/poingstudios/godot-admob-plugin/releases/tag/v5.1.0>,
  `poing-godot-admob-v5.1.0.zip` + `android-template-v4.7.2.zip`; Android plugin v2, Google Mobile
  Ads next-gen SDK 1.4.0, tested by Poing up to Godot 4.7.2) in `addons/admob/`. Only the `ads`
  Android library is used (no mediation).
- **Gradle build.** The Android preset uses `gradle_build/use_gradle_build=true` (the plugin does not
  support prebuilt-template exports); INTERNET and ACCESS_NETWORK_STATE permissions on (the plugin's
  library adds AD_ID too). The Gradle template (`android/`) is installed by Godot and git-ignored.
- **IDs.** Debug builds always use Google's test IDs (app `ca-app-pub-3940256099942544~3347511713`,
  anchored adaptive banner `ca-app-pub-3940256099942544/9214589741`). Release builds read the real
  IDs at export time from the untracked `config/admob.cfg` (template `config/admob.example.cfg`) or
  the `DUNGEONS_ADMOB_ANDROID_APP_ID` / `DUNGEONS_ADMOB_ANDROID_BANNER_ID` environment variables,
  through the new editor export plugin `addons/dungeons_admob_ids`. A release build without valid
  real IDs exports fine and shows **no ads** (safe fallback). IDs are never logged.
- **Consent.** At start-up the UMP consent information is updated and the consent form is shown
  when required; ads are requested only when UMP allows it (`canRequestAds`: consent obtained or
  not required). Settings gains a **Privacy options** button, shown only when UMP requires it.
- **Banner.** Anchored adaptive banner at the bottom of the safe area, shown only on the screens
  `AdSlotConfig` allows (menu, hub, settings, level up), hidden in exploration and combat.
  `AdSlotConfig.height` comes from the loaded banner's real height. The slot is collapsed until a
  banner loads and whenever there is none (desktop/editor/tests, missing plugin, no release IDs,
  consent not given, failed load, offline); failed loads are retried after 30 s, 60 s, 120 s, then
  every 5 minutes.
- **Privacy policy** draft in EN/ES (`docs/privacy-policy.md`).

## Capabilities

### Modified Capabilities
- `app-shell`: the ad slot shows a real AdMob banner after consent and collapses when there is none.
- `game-settings`: Privacy options entry.

## Impact

New: `scripts/ad_banner.gd`, `scripts/admob_backend.gd`, `scripts/admob_ids.gd`,
`addons/admob/` (third party), `addons/dungeons_admob_ids/`, `config/admob.example.cfg`,
`docs/privacy-policy.md`, `tests/verify_admob_banner.gd`. Changed: `scripts/main.gd`,
`scripts/ad_slot_config.gd`, `project.godot` (editor plugins), `export_presets.cfg` (Gradle build,
permissions, export exclusions), `localization/menu.*.po`, `tools/run_android.sh`,
`tools/build_release.sh`, `tests/verify_ui_shell.gd`. No save format change.
