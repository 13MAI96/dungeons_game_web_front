# Dungeons — Mobile Version

A portrait, touch-first dungeon crawler built with **Godot 4.7** (GDScript, Compatibility/OpenGL renderer
for the widest Android support).
Behaviour is specified with **OpenSpec** before it is implemented.

## Features

- Localized main menu (English / Spanish) with a language setting that overrides device locale.
- Local save game: new game, load, autosave of stable progress, invalidation on death.
- Level-scaled dungeon generation (sparse maps, monsters, quest, sanctuary) with movement, rest and retreat.
- D20 combat: bounded accuracy and dodge, data-driven critical thresholds, resource costs, flee, and a choice of
  unlocked attacks every round (e.g. Strike or the harder-to-dodge Aimed Strike).
- Banner ads (Google AdMob) on menu screens only, after Google's consent form (UMP) where the law
  requires it; Settings → Privacy options to change the consent.
- Player classes, abilities and level-up point allocation; experience is provisional during a run and
  committed only when the player completes the dungeon or retreats. From level 10 each class has a passive
  (Mage Mana Shell, Knight Shield Wall, Thief Quick Hands) whose amount is `passive_amount` in
  `data/player_abilities.json`.

## Project layout

| Path | Contents |
|---|---|
| `scenes/` | Godot scenes (`main.tscn` is the entry point). |
| `scripts/` | GDScript: `main.gd` (UI/flow), `combat_rules.gd`, `dungeon_generator.gd`, `save_game.gd`, `settings_store.gd`, `localized_names.gd` (display names for data), `tutorial.gd` (how-to-play overlay), `stat_help.gd` (stat tap help), `stat_order.gd` (canonical stat order shared by every screen), `dungeon_paths.gd` (shortest known paths: back to the entrance and walks to a tapped map cell), `combat_feedback.gd` / `fight_log.gd` / `damage_numbers.gd` (fight log and floating damage numbers), `attack_buttons.gd` (one button per unlocked attack in a fight), `text_wrap.gd` (line breaks that never leave one word alone on a line: `TextWrap.set_label_text()` for any wrapping label), `ad_banner.gd` / `admob_backend.gd` / `admob_ids.gd` (AdMob banner, consent and IDs, see "Ads"). |
| `addons/` | `admob/`: Poing Studios AdMob plugin (third party, unmodified). `dungeons_admob_ids/`: export plugin that injects the AdMob IDs. |
| `config/` | `admob.example.cfg` (template); `admob.cfg` holds the real AdMob IDs and is git-ignored. |
| `data/` | JSON game data: monsters, effects, player abilities and classes. |
| `assets/` | SVG art: `characters/`, `monsters/`, `icons/`, `feedback/`, `ui/` (main menu logo). |
| `localization/` | Gettext `.po` translations. |
| `tests/` | Headless verification scripts (`verify_*.gd`). |
| `tools/` | `run_tests.sh`, `run_android.sh`, `build_release.sh`, `playtest.gd` (balance bot), `analyze_balance.gd` (balance report) and `attack_matchups.gd` (energy each attack needs per monster). |
| `openspec/` | Specs (`specs/`), active changes (`changes/`) and archived changes. |
| `export_presets.cfg` | Android, iOS and Web export presets. |
| `docs/privacy-policy.md` | Privacy policy draft (EN/ES) to publish before release. |

## Requirements

| Tool | Version | Notes |
|---|---|---|
| Godot | 4.7.x (standard, not .NET) | Plus matching export templates. |
| OpenSpec CLI | 2.x | `npm install -g @fission-ai/openspec` |
| JDK | 17 | Required by Godot's Android export. Set in *Editor Settings → Export → Android → Java SDK Path*. |
| Android SDK | platform 36, build-tools 36.1.0, platform-tools | Set *Android SDK Path* in Editor Settings. The Android export is a Gradle build (AdMob plugin); the first export downloads Gradle and Maven dependencies (network needed). |
| Xcode (macOS) | recent | Only for building/signing iOS. |

## Testing the app

| Level | How | What it checks |
|---|---|---|
| Automated tests | `tools/run_tests.sh` | Rules, generation, save/load, navigation, assets (headless, ~1 min). |
| Desktop | `godot --path .` and press **F5**, or `godot --path . --resolution 410x844` | Fastest manual play-through. Mouse clicks act as taps. |
| Android emulator | start the emulator, then `tools/run_android.sh` | Real Android build, touch, save files on device. |
| Android phone | enable *Developer options → USB debugging*, plug in, `tools/run_android.sh` | Real performance, screen sizes and touch. |
| iOS | export the Xcode project, build on a Mac | Requires macOS + Xcode (see Exporting). |

```bash
tools/run_tests.sh                                                # all tests
godot --headless --path . -s res://tests/verify_combat_rules.gd   # single test
godot --headless --path . -s res://tools/analyze_balance.gd       # balance report
godot --headless --path . -s res://tools/playtest.gd -- runs=80 games=6   # automated play-through metrics
godot --headless --path . -s res://tools/playtest.gd -- runs=150 games=4 class=knight dir=user://pt_knight   # one class only
tools/run_android.sh --logs                                       # build, install, launch, stream logs
```

Each test exits with code `0` on success and `1` on the first failed check.

### Android emulator

```bash
~/Android/Sdk/emulator/emulator -list-avds
~/Android/Sdk/emulator/emulator -avd Pixel_3a_API_34_extension_level_7_x86_64 -gpu host
```

- Use `-gpu host`. The software GPU (`swiftshader`) is too limited for Godot's shaders and shows a gray screen.
- If the screen stays gray after switching GPU modes, clear the app's shader cache:
  `adb shell run-as com.dungeons.mobile rm -rf files/shader_cache` (or uninstall/reinstall).
- Save data lives on the device: `adb shell run-as com.dungeons.mobile cat files/player_save.json`.

## UI conventions

- **Theme**: all styling lives in [`scripts/ui_theme.gd`](scripts/ui_theme.gd) (palette, font sizes, touch sizes) and is
  applied once to the root `Main` node. Style nodes with `theme_type_variation` (`PrimaryButton`, `DangerButton`,
  `ComingSoonButton`, `DPadButton`, `IconButton`, `CompactButton`, `TitleLabel`, `HeaderLabel`, `CaptionLabel`,
  `CardPanel`, `DialogPanel`), not per-node overrides.
- **Sizes**: buttons ≥ 48 px tall, primary actions 56 px, D-pad 64 px+, body text ≥ 14 px, stat text ≥ 12 px.
- **Screens**: switch screens with `_activate_screen()` so only one is visible and insets are re-applied.
- **Safe area**: views are inset by the device safe area (notch, gesture bar) on mobile.
- **Localization**: every visible text goes through `localization/menu.en.po` and `menu.es.po` (Spanish uses
  Rioplatense voseo). Names from `data/*.json` are translated at display time by `scripts/localized_names.gd`
  with derived keys: `MONSTER_NAME_<NAME>`, `ABILITY_NAME_<NAME>` (monster attacks and player abilities),
  `CLASS_NAME_<ID>`, `EFFECT_NAME_<ID>`. A new monster, attack, class or effect needs both keys, or
  `tests/verify_localization.gd` fails. Texts set once at start-up must also be refreshed in `_apply_menu_text()`.
- **Ad banner slot**: [`scripts/ad_slot_config.gd`](scripts/ad_slot_config.gd) reserves a bottom slot (+12 px gap)
  on menu, hub, settings and level-up screens; it is hidden during exploration and combat (AdMob placement policy).
  `scripts/ad_banner.gd` opens it only while an AdMob banner is loaded, with the banner's real height, and keeps
  it collapsed otherwise (desktop, editor, tests, no consent, failed load, offline). See "Ads".

## Exporting

Exports go to `export/` (git-ignored).

```bash
# Android debug APK (signed with ~/.android/debug.keystore)
godot --headless --path . --export-debug "Android" export/android/dungeons.apk
adb install -r export/android/dungeons.apk

# Web (PWA)
godot --headless --path . --export-release "Web" export/web/index.html
```

- **Android release**: `tools/build_release.sh` builds `export/android/dungeons-release.apk` signed with the
  release key. The keystore and password live outside the repo in `~/.android/keystores/`
  (`dungeons-release.keystore` + `dungeons-release.properties`) and reach Godot through the
  `GODOT_ANDROID_KEYSTORE_RELEASE_*` environment variables, so `export_presets.cfg` stays secret-free.
  **Back up both files somewhere safe**: losing them means you can never publish an update to the same app.
  Bump `version/code` / `version/name` in the Android preset before each published build.
  Package name is `com.dungeons.mobile`.
- **iOS**: set `application/app_store_team_id` in the iOS preset. The preset exports an Xcode
  project (`export_project_only=true`), which can be generated on Linux; building, signing,
  the iOS Simulator and device installs require macOS with Xcode.

## Ads (AdMob)

- **Plugin**: [Poing Studios godot-admob-plugin](https://github.com/poingstudios/godot-admob-plugin) **v5.1.0**
  (release assets `poing-godot-admob-v5.1.0.zip` and `android-template-v4.7.2.zip`,
  <https://github.com/poingstudios/godot-admob-plugin/releases/tag/v5.1.0>), Android plugin v2 with the Google
  Mobile Ads next-gen SDK 1.4.0. Installed unmodified in `addons/admob/`; only its `ads` Android library
  (`addons/admob/android/bin/`) is committed, no mediation. To update: replace `addons/admob/` with the new zip and
  `addons/admob/android/bin/` with the matching `android-template-v<godot version>.zip`.
- **Gradle build**: required by the plugin (`gradle_build/use_gradle_build=true`). The template in `android/` is
  git-ignored; `tools/run_android.sh` and `tools/build_release.sh` install it when missing, or run
  `godot --headless --path . --install-android-build-template --export-debug "Android" export/android/dungeons.apk`.
- **IDs**: debug builds always use Google's test IDs. Release builds read the real IDs at export time from
  `config/admob.cfg` (copy `config/admob.example.cfg`; git-ignored) or the environment variables
  `DUNGEONS_ADMOB_ANDROID_APP_ID` / `DUNGEONS_ADMOB_ANDROID_BANNER_ID` (CI secrets, override the file). The
  `addons/dungeons_admob_ids` export plugin writes the app ID into the manifest for that export only (never into
  `project.godot`) and packs the banner unit ID into the build. **Without real IDs a release build shows no ads.**
  IDs are never logged. Never commit real IDs. After a release export the Gradle build folder `android/` holds the
  real IDs (generated manifest and assets): it is git-ignored, keep it that way.
- **Consent**: at start-up Google's UMP consent information is updated and the consent form shown when required
  (EEA/UK...). Ads are requested only when UMP allows it. Settings shows **Privacy options** when UMP requires it.
  To test the form outside Europe set `consent_debug_geography="eea"` in `config/admob.cfg` (debug builds only;
  on a real phone also add the hashed device ID UMP prints in logcat). Reset the consent by clearing the app data.
- **Privacy policy**: draft in [`docs/privacy-policy.md`](docs/privacy-policy.md) (EN/ES, contact still TODO).

## OpenSpec workflow

1. Propose a change under `openspec/changes/<name>/` (proposal, design, tasks, spec deltas).
2. Implement it in Godot/GDScript and add or extend a `tests/verify_*.gd` script.
3. `openspec validate <name>` — fix any delta errors.
4. `openspec archive <name> -y` — merges the deltas into `openspec/specs/` and archives the change.

Delta rules worth remembering: a `MODIFIED` requirement must already exist and must keep every
existing scenario name; when behaviour is replaced rather than extended, use `REMOVED` + `ADDED`.
