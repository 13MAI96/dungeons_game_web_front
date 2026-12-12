## Context

`AdSlotConfig` already reserves a 60 px bottom slot on menu, hub, settings and level up. Godot 4.7
Android plugins are v2 AAR libraries added by an `EditorExportPlugin`; they need a Gradle build.

## Decisions

### Plugin and version
Poing Studios godot-admob-plugin v5.1.0 is the newest stable release and ships an Android template
for exactly Godot 4.7.2 (`android-template-v4.7.2.zip`). The Android binaries the export needs
(`addons/admob/android/bin/package.gd` and `bin/ads/`) are committed (~270 KB) so exports work
offline with a pinned version; mediation adapters are not installed. In headless editor runs the
plugin downloads missing iOS binaries on its own; they are git-ignored (`addons/admob/ios/bin`,
`addons/admob/downloads`).

### Gradle template not committed
`android/` is created by `--install-android-build-template` from the installed export templates and
is not customised: the AdMob plugin re-patches `android/build/app/build.gradle` at every export. It
is git-ignored; `tools/run_android.sh` and `tools/build_release.sh` install it when missing.

### IDs outside the repository
The AdMob app ID must be in the manifest at build time; the Poing plugin writes it from the
project setting `admob/general/android/app_id` (default: Google's test app ID, not stored in
`project.godot`). `addons/dungeons_admob_ids` sets that setting **in memory** in `_export_begin` and
restores it in `_export_end`, so the real ID is never saved in `project.godot`. The banner unit ID
is needed at run time: the export plugin packs it as `res://config/admob_runtime.cfg` with
`add_file()`, so it exists only inside the release build. Debug exports pack only the UMP debug
settings.

Release fallback when the real IDs are missing or malformed: **no ads** (empty banner unit; the
manifest keeps the test app ID so the SDK never crashes on a missing app ID). Test ads in a store
build would earn nothing and are against AdMob's guidance; an ad-free build is harmless.

### Consent
The plugin exposes UMP's ConsentInformation (`update`, `get_consent_status`,
`get_privacy_options_requirement_status`) and UserMessagingPlatform (`load_consent_form`,
`show_privacy_options_form`) but not `canRequestAds()` nor `loadAndShowConsentFormIfRequired()`.
`admob_backend.gd` implements them as Google defines them: `canRequestAds` = status OBTAINED or
NOT_REQUIRED; the form is loaded and shown only when the status is REQUIRED and a form is available.
A failed consent update falls back to the stored consent (Google's guidance). Declining personalised
ads in the form still yields OBTAINED (Google serves limited ads); consent left REQUIRED/UNKNOWN
means no ads.

### Testable controller
`ad_banner.gd` holds all decisions (state, slot, screens, retries) and calls a small backend
interface. On Android the backend is `admob_backend.gd` (loaded by path, so the headless tests and
desktop never compile against the plugin); tests use a fake.

### Slot height
`AdView.get_height_in_pixels()` × (logical canvas height / window height), rounded up. The native
banner is positioned by the plugin at the bottom of the safe area, where the slot is.

## Risks
- The plugin's next-gen GMA SDK and UMP form were only checked on the emulator, not on a phone.
- Google Play "Contains ads" and Data safety must be updated by the owner before a release.
