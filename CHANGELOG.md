# Changelog

All notable changes to this project, **newest first**. Each entry lists what changed and known issues.

<!--
## YYYY-MM-DD — Short title
### Changes
- What changed (files or commit sha)
### Issues
- Known problems, or "None known."
-->

## 2026-12-11 — Mobile: AdMob banner ads with consent (`3323c35`, DNG-22)
### Changes
- Plugin: Poing Studios godot-admob-plugin **v5.1.0** (<https://github.com/poingstudios/godot-admob-plugin/releases/tag/v5.1.0>: `poing-godot-admob-v5.1.0.zip` in `addons/admob/`, unmodified; Android binaries from `android-template-v4.7.2.zip`, only the `ads` library committed in `addons/admob/android/bin/`, no mediation). Android plugin v2, Google Mobile Ads next-gen SDK 1.4.0.
- Android export switched to a Gradle build (`gradle_build/use_gradle_build=true`, required by the plugin); INTERNET and ACCESS_NETWORK_STATE permissions on (the plugin's library also adds AD_ID). The Gradle template `android/` is git-ignored and installed by `tools/run_android.sh` / `tools/build_release.sh` when missing (`--install-android-build-template`); the plugin patches its `build.gradle` at every export. Plugin sample, C#, docs and editor assets excluded from the export.
- IDs: debug builds always use Google's test IDs (app `ca-app-pub-3940256099942544~3347511713`, adaptive banner `ca-app-pub-3940256099942544/9214589741`). Release builds take the real IDs at export time from the git-ignored `config/admob.cfg` (template `config/admob.example.cfg`) or the `DUNGEONS_ADMOB_ANDROID_APP_ID` / `DUNGEONS_ADMOB_ANDROID_BANNER_ID` environment variables, via the new export plugin `addons/dungeons_admob_ids` (app ID into the manifest for that export only, restored afterwards so `project.godot` never holds it; banner unit packed into the build as `res://config/admob_runtime.cfg`). Without valid real IDs a release build exports fine and shows no ads. IDs are never logged (`AdMobIds.describe()`).
- Consent: at start-up the UMP consent information is updated and Google's consent form shown when required; the SDK is initialised and a banner requested only when UMP allows ads (consent obtained or not required; the plugin lacks `canRequestAds()`, implemented in `scripts/admob_backend.gd`). Settings → "Privacy options" / "Opciones de privacidad" appears only when UMP requires it and opens Google's privacy options form; withdrawing consent removes the banner.
- Banner (`scripts/ad_banner.gd`): anchored adaptive banner at the bottom of the safe area, shown only on menu, hub, settings and level up (`AdSlotConfig`), hidden in exploration and combat. `AdSlotConfig.height` = the loaded banner's real height in logical pixels. The slot stays collapsed until a banner loads and whenever there is none (desktop, editor, tests, no plugin, no release IDs, no consent, failed load, offline); failed loads retry after 30 s, 60 s, 120 s, then every 5 min.
- Privacy policy draft EN/ES `mobile-version/docs/privacy-policy.md` (AdMob data, UMP consent, Privacy options; developer name and contact email left as TODO). `docs/release-readiness.md` lists the owner's Play Console / AdMob console steps; README "Ads" section.
- New test `verify_admob_banner` (config loader with the example and a real-format file, environment override, test IDs in debug, real unit in release, no ads without IDs, no ID in log lines or the wrong runtime file, slot collapsed headless, allowed/denied screens, load → slot height, consent refused, failed load + retry, Privacy options EN/ES). `verify_ui_shell` opens the slot as a loaded banner would. OpenSpec change `admob-banner-ads`.
### Issues
- Checked on the Android emulator (S23 AVD, debug build): Google test banner on the menu and settings, hidden in the dungeon, UMP consent form shown first with the EEA debug geography, "Do not consent" still loads limited ads (Google's canRequestAds semantics), Settings → Opciones de privacidad opens the privacy form. A release export with made-up IDs in the environment put them in the manifest and runtime file and left `project.godot` unchanged. Not yet checked on a real phone, nor with real IDs (none exist yet).
- The owner must still create the AdMob app and banner unit, publish the GDPR message in AdMob, fill the privacy policy TODOs and publish it, and update Play Console (Contains ads, Advertising ID, Data safety): see `docs/release-readiness.md` Step 5.
- iOS: the plugin is installed but iOS ads are not set up (the iOS app ID is Google's test ID; the plugin downloads its iOS binaries on demand, git-ignored).
- Gradle APKs are bigger than the old prebuilt ones (debug ~255 MB, release ~234 MB vs the 105 MB prebuilt release template): the Godot Gradle template keeps the native debug symbols (`keepDebugSymbols`) for three ABIs. Play will deliver per-ABI splits from an AAB (Step 5); trimming the APK is a follow-up.
- After a release export the git-ignored `android/` build folder contains the real IDs (generated manifest/assets).
- OpenSpec CLI not installed: `admob-banner-ads` is not validated or archived.

## 2026-12-11 — Mobile: class passive and armor refund polish (`e360a37`, DNG-58)
### Changes
- Fight panel armor (a): the player's armor bar in a fight shows the armor the fight rolls use, Shield Wall included, as the usual "current/max" value (a level-10+ Knight with 16 armor reads "18/18"); the hub, HUD and Level Up keep the base stat and `player_state` is unchanged (`main.gd` `get_fight_player_stat_source()`). Tapping that bar adds "Shield Wall adds +2 armor in fights; this bar already counts it." (EN/ES) to the Armor help, so the higher number is explained. Chosen over a separate "+2" label because it keeps the bar layout and value column of every other bar and shows the number that really counts in the fight.
- Mage card (b): "+1 mana after each round you attack (up to your maximum)." / "+1 de maná después de cada ronda en la que atacás (hasta tu máximo).", matching the rule (a flee attempt gives no mana).
- Armor help (c): split into `STAT_ARMOR_HELP` (base) and `STAT_ARMOR_REFUND_HELP`; a monster's armor bar shows only the base sentence. `StatHelp.attach()` / `show_stat()` / `get_stat_description()` take a help context per bar (`HELP_CONTEXT_MONSTER`, `HELP_CONTEXT_FIGHT_ARMOR_BONUS`).
- Fight log (d): the armor block refund is folded into the blocked monster attack's line, "Rat's Bite: bounced off your armor, +1 energy" / "Mordida de Rata: rebotó en tu armadura, +1 de energía" (`COMBAT_LOG_MONSTER_BLOCKED_REFUND`), so a round with a refund takes two lines instead of three. The separate "Energy" entry (`OUTCOME_ENERGY_REFUND`, `COMBAT_LOG_ARMOR_ENERGY_REFUND`, `COMBAT_OUTCOME_ENERGY_REFUND`) is removed; the blocked entry carries `energy_refund` (`CombatFeedback.energy_refund()`) and keeps the fight log's `TextWrap.avoid_orphan_word()` layout. No final full stop, like every other attack line. The playtest bot counts `armor_refunds` from that entry.
- New test `verify_passive_refund_polish` (a–d in EN and ES); `verify_armor_energy_refund`, `verify_combat_feedback`, `verify_monster_encounter_transition` and `verify_class_passives` updated. OpenSpec change `passive-refund-polish`.
### Issues
- Not yet checked on a phone (Knight fight armor and the longer blocked line in Spanish). Headless, on the narrowest target phone (1080×2220) every monster's own refund line fits two log lines; the longest Spanish one ("Mordida de telaraña de Araña gigante: rebotó en tu armadura, +1 de energía") is close to the limit, so a longer future monster or attack name could need a third line.
- OpenSpec CLI not installed: `passive-refund-polish` is not validated or archived (archive after `armor-block-energy-refund` and `class-passives`).

## 2026-12-11 — Mobile: no orphan words in dialogs and tutorial (`e360a37`, DNG-57)
### Changes
- Dialog bodies, tutorial pages and other multi-line wrapping texts no longer leave a single word alone on the last line of a paragraph (EN/ES). Before, only the fight log and the map message had the DNG-55 fix.
- `scripts/text_wrap.gd`: new `avoid_orphan_words()` (per paragraph, any number of lines) that asks the text server for the Label's own line breaks (`wrapped_lines()`), so it matches the phone build without ICU data; it inserts a line break before the last word of the line above only when the line count stays the same, and never touches a paragraph that fits on one line. `set_label_text(label, text)` keeps the original text as the label's source and lays it out again on every resize; language changes already set the texts again.
- Uses it: confirmation dialog body (new game, back to menu, abandon, choose class, unspent points…), result modal body (Low life / Low energy / Turn back warnings and run results), fight victory, tutorial page body (also in the tallest-page height), stat help description, class cards and class choice hint, Level Up stat guide and hints, hub hints, monster attack list.
- New test `verify_orphan_word_dialogs` (S23 width, EN/ES: confirmations, warnings, results, victory, every tutorial page, every stat help, class cards; checks the label's real layout with `get_character_bounds()`, no added line, fitting paragraphs unchanged, re-layout after a resize and a language change; 5 EN and 9 ES texts would have had an orphan word). OpenSpec change `orphan-word-dialogs`.
### Issues
- Titles (dialog and tutorial page titles), buttons and the damage overlay text are not covered; the fight log and map message keep the DNG-55 `avoid_orphan_word()`.
- A label whose text is set directly (not through `TextWrap.set_label_text()`) is only fixed on its next resize.
- Not yet checked on a phone.

## 2026-12-11 — Mobile: armor blocks refund energy (`61788e9`, DNG-37)
### Changes
- Owner decision (b): when the player's armour fully blocks a monster's attack, the player recovers 1 energy (`CombatRules.ARMOR_BLOCK_ENERGY_REFUND`), never above maximum energy, at most 3 times per fight (`ARMOR_BLOCK_REFUNDS_PER_FIGHT`). Armour builds survived but ran out of energy because every fight round costs 1 energy whether anything lands or not.
- "Fully blocks" = a non-critical monster attack whose d20 roll did not beat the armour check (`get_required_attack_roll()`, the rules' "miss", logged "bounced off your armor"); `CombatRules.is_armor_block()`. A dodge is not a block (that attack beat the armour), and armour has no damage reduction, so an attack that gets past it deals full damage and refunds nothing. Applies to the monster's reply in a round and to its attack after a failed flee.
- The per-fight count lives on the monster (`armor_block_refunds`); `CombatRules.start_fight()` clears it when the player steps on a monster or fights a fled monster again (`main.gd`). Resuming a saved fight keeps it. A refund of 0 (energy already full) does not use the cap.
- Fight log line after the blocked attack: "Armor blocked the hit: +1 energy." / "La armadura bloqueó el golpe: +1 de energía." (tag "Energy" / "Energía", no floating number, same orphan-word wrapping as every log line). No line once the cap is reached.
- Armor stat help and the tutorial energy page explain the refund with the real numbers (EN/ES).
- Playtest bot reads the round past the refund line and reports `armor_refunds`. Playtest (`runs=80 games=6`, 480 runs) before → after: default completed 76.7 → 74.8 %, died 2.9 → 2.7 %, out of energy 1.3 → 1.0 % (unchanged within noise); armored completed 27.9 → 30.4 %, out of energy 29.6 → 14.2 %, avg level 17.3 → 20.0; tank out of energy 68.5 → 62.3 %, avg level 6.8 → 8.2. Cap kept at 3 (see the change's design.md).
- New test `verify_armor_energy_refund` (refund on full block and after a failed flee, none on a hit, critical or dodge, cap per fight resets next fight, max-energy cap, EN/ES log line, help and tutorial). `verify_combat_feedback`, `verify_monster_encounter_transition` (expect the refund line after a blocked bite), `verify_attack_selection`, `verify_dungeon_failure_exit` (the monster's reply is now dodged so the energy figures stay the attack's own cost) and `verify_first_run_tutorial` updated; `verify_balance` unchanged. OpenSpec change `armor-block-energy-refund`.
### Issues
- The Life + Armor only build (`tank`) still runs out of energy in most runs from level 5: it lacks damage (about 14 rounds per kill), which a larger cap would not fix.
- The Armor help is also shown for monster armour, where the refund sentence does not apply.
- Not yet checked on a phone (the refund line makes a round three log entries).

## 2026-12-11 — Mobile: class passive abilities (`61788e9`, DNG-56)
### Changes
- The three level-10 class passives in `data/player_abilities.json` now work (owner decision); the amount is a new `passive_amount` field of each ability (also in the `CombatRules` fallback copy). Active from the ability's `unlock_level` (10) for its class only; derived from level and class, so old saves get them with no save change:
  - Mage **Mana Shell** (`mana_recovery`): +1 mana after every fight round the player attacks in, capped at maximum mana.
  - Knight **Shield Wall** (`armor_boost`): +2 armor counted in the fight rolls against the Knight (`CombatRules._get_armor()`); the armor stat and the stat bars are unchanged.
  - Thief **Quick Hands** (`energy_recovery`): +1 energy after every won fight, capped at maximum energy. It comes before the depletion check, so a kill with the last energy point no longer ends the Thief's run.
- New `CombatRules.get_active_passives()`, `get_passive_amount()`, `get_passive_name()`; `attack_monster()` results carry `passive_mana_restored` and `passive_energy_restored`.
- Feedback: the victory result adds "Quick Hands: +1 energy." / "Manos rápidas: +1 de energía." (the fight screen closes on a win, so the fight log could not show it). Mana Shell has no fight-log line: one per round would fill half of the four-entry log; the mana bar shows it.
- Class cards (Level Up, also the chosen class card) describe the passive: "Passive from level 10: Shield Wall, +2 armor in fights." / "Pasiva desde el nivel 10: Muro de escudos, +2 de armadura en los combates." (`CLASS_PASSIVE_<EFFECT>`).
- Class card free bonus checked against the rule: `convert_available_level_ups()` gives `automatic_increments[stat]` x the base `STAT_GROWTH[stat]` (not the class growth) on reaching a multiple of 2 with a class chosen, so Mage `"mana": 1` is +4 mana, Knight +5 life +2 armor, Thief +5 energy +1 speed: the numbers were right. The class is chosen after level 10 is converted, so the first bonus is at level 12; the line now says it: "Every 2 levels, free (next at level 12): Mana +4" / "Cada 2 niveles, gratis (el próximo en el nivel 12): Maná +4".
- Playtest bot: `class=<id>` option in `tools/playtest.gd` to measure one class.
- New test `verify_class_passives` (class and level gating, amounts, caps, Shield Wall rolls, victory line EN/ES, card texts, card free bonus measured against a real level up); `verify_class_choice_ui` and `verify_attack_selection` (Mana Shell refilled the Arcane Spark mana) updated. OpenSpec change `class-passives`.
- Playtest per class (`tools/playtest.gd -- runs=50 games=3 class=<id>`; Mage seed 1, Knight and Thief seeds 1-3), level-10+ runs, before -> after: Mage completed 86.2 % -> 95.8 %, died 2.1 % -> 1.1 %, out of energy 1.1 % -> 0 %; Knight completed 81.4 % -> 77.8 %, died 0 % -> 0.8 %, out of energy 3.7 % -> 5.4 %; Thief completed 84.5 % -> 84.5 %, died 2.7 % -> 3.0 %, out of energy 0 % -> 0 %. No game over in any run. The bot runs are not reproducible run for run (the unchanged level 1-9 bands also differ between the two runs by a few runs), so the Knight dip is within that noise; amounts kept as proposed. `tools/analyze_balance.gd` is class-agnostic and printed the same report before and after.
### Issues
- Not yet checked on a phone: the class cards are one line longer (two in Spanish).
- The fight panel shows the Knight's armor without the Shield Wall +2; only the class card explains it.
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-09 — Mobile: UI polish leftovers (`44be765`, DNG-55)
### Changes
- Punctuation rule (EN/ES): message lines end with a full stop (every line of a dialog body, even "+4 run XP.", and the sentence messages under the map); labels do not (titles, buttons, hints, stat values, outcome tags, fight-log entries, the Rest amount list). Full stops added to "Treasure! +12 run XP, +3 energy." / "¡Tesoro! … +3 de energía.", "It was a trap: −2 life." / "Era una trampa: −2 de vida.", the sanctuary message, "That's a wall." / "Eso es una pared.", "Can't reach that room." / "No podés llegar a esa sala.", "Enemy defeated: Rat." / "Enemigo vencido: Rata.", "+4 run XP." / "+4 de XP de expedición." and "Dungeon complete: …" / "Mazmorra completa: …".
- Low life / low energy / turn back warnings now dim the map like the confirmation dialogs: they reused the run-result backdrop (background colour at 96 %), so the "Vida baja" warning after loading a run at 1 life looked like a dark screen. Run results keep their opaque backdrop (`RESULT_SCRIM_COLOR` / `RUN_WARNING_SCRIM_COLOR`).
- Level Up: 10 px gap between the list and its scrollbar (`ALLOCATION_SCROLLBAR_GAP`); the "(máx. −N hasta subir de nivel)" hint and the + buttons end at the same edge.
- Map size: the cell size already fits the width and height (a 5x7 window is height-limited, 41–44 px on the S23, a 5x5 map 59–63 px; the 64 px cap is only reached with 4 rows or fewer). The map now also refits at the end of every frame it is drawn and when the action area or map area resize, not only when the HUD resizes (DNG-47), so a stale measurement can no longer leave it small.
- Abandon dialog with a penalty already active states the total: "… and 4 more maximum life (−8 in total) until you level up." / "… y 4 de vida máxima más (en total −8) hasta subir de nivel." (`CONFIRM_ABANDON_MESSAGE_WITH_TOTAL`).
- No orphan words: a fight-log line or map message that would wrap only its last word breaks before its last two words ("Your Aimed Strike: bounced off / Rat's armor", "…restaurados / al máximo."), new `scripts/text_wrap.gd` (`TextWrap.avoid_orphan_word()`). A first try with a non-breaking space worked headless but not on the S23: the export has no ICU line-breaking data (`include_text_server_data` off), so the phone breaks at U+00A0 too; the helper only measures single lines.
- S23 retest fix (HIGH, already present at `718b0d8`): with a death penalty, Load game at 1 life + one step put the HUD above the window and the arrows, Rest and Retreat below it, also after the "Vida baja" Continue. Cause: the life penalty hint is rebuilt on every stat refresh and a new wrapping label measures its height at width 0 (one word per line), so for a frame the HUD wanted 693 px instead of 193 and the exploration screen grew past the window; the warning called `_apply_layout_insets()` in that frame and the screen kept the grown rect after the HUD shrank. Fixes: the hint starts with its column width (`_create_life_penalty_hint(source, width)`), and a screen that no longer matches the safe area once its content fits again is put back (`_restore_screen_rects()`, on screen and exploration-layout resizes). Each fix alone repairs the repro.
- Low-life warning with a penalty already active also states the total, like the abandon dialog: "… and 2 more maximum life (−6 in total) until you level up." / "… y 2 de vida máxima más (en total −6) hasta que subas de nivel." (`LOW_LIFE_MESSAGE_WITH_TOTAL`, `LOW_LIFE_MESSAGE_NO_EXPERIENCE_WITH_TOTAL`).
- New test `verify_ui_polish_leftovers` (now at S23 size: punctuation, warning backdrop, Level Up gap, the retest HUD repro with Continue and a further step, the four retest log lines at the real log width, the Spanish sanctuary message); `verify_map_entry_size` and `verify_abandon_as_death` extended; `verify_game_over_and_log_wording` (low-life total, log line breaks) and strings in `verify_balance_tuning`, `verify_wording_polish`, `verify_map_tap_to_walk` updated. OpenSpec change `ui-polish-leftovers`.
### Issues
- Not yet retested on the S23 after the retest fixes (HUD after the warning with a penalty, log and sanctuary line breaks).
- Other labels that wrap (dialog bodies, tutorial) may still leave an orphan word; only the fight log and the map message use `TextWrap`.
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-09 — Mobile: QA fixes, abandon counts as a death, class choice UI (`0a52989`, DNG-47 to DNG-54)
### Changes
- Abandoning an expedition (Back on the map) now counts as a death (DNG-54, owner decision): lose the run XP, lose 10 % max life until level up, save deleted on the last life. One death path (`main._begin_death_exit`). The abandon dialog states the cost (or that the hero would be lost); the tutorial retreat page mentions it. Closing the app mid-dungeon still saves and resumes.
- With a death penalty active, the dungeon map shows at full size as soon as you enter or load a dungeon (DNG-47; the map refits after the HUD layout settles).
- The fight screen fits the phone with the penalty hint, four attacks and a long monster name: the name shrinks to one line and "Nv. 25" never splits; fight stat rows a little closer; attack cost lines tighten or shrink instead of being cut (DNG-48).
- Fight log: lines wrap to two lines instead of "…", and say who attacked ("Your Strike: 3 damage to Rat" / "Rat's Bite: 2 damage to you"; "Tu Golpe…" / "Mordida de Rata: te hizo…") with a colour per side; Spanish hit tag "Impacto" ends "Golpe Golpe" (DNG-49). The log reserves one spare line for a wrapped entry (oldest entries hide when more wrap) so the fight screen still fits.
- Level Up (Progresión): dragging anywhere on the list scrolls it; the class choice is at the top with a highlighted title; life reads like the hub ("18/18" + penalty hint) (DNG-50).
- Class choice: each class shows what it does (attack it unlocks, growth per point, free bonus every 2 levels, from the data files), asks "¿Elegir Mago?" before choosing (permanent), confirms "¡Clase elegida!", and the hub shows "Nivel 10 · Mago" (DNG-51).
- Wording (DNG-52): "Te queda 1 de vida/energía."; missing full stops; "Can't reach that room" / "No podés llegar a esa sala"; hub back dialog "Back to the main menu?"; language buttons always "English" / "Español"; Rest result omits zero parts; Collect Treasure shows "· 1 energy"; dungeon-complete result explains run XP + completion bonus (1 per monster, `CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER`), also in the tutorial and help.
- UX gaps (DNG-53): tap-to-walk passes over the entrance unless it is the target; Explore asks to spend unspent points first; after fleeing a hint says "Tap your room to fight again" / "Tocá tu sala…" (and that works); tutorial has a Previous button and a fixed card height (Skip only on page 1); the hub warns on the last life; wide stat numbers shrink instead of squeezing the hub; a level up that clears the penalty also refills the regained life.
- `_show_confirmation()` takes an `options` dictionary (text_args, message_args, cancel_key, cancel_action).
- New tests: verify_map_entry_size, verify_fight_layout_fits, verify_wording_polish, verify_level_up_scroll, verify_class_choice_ui, verify_abandon_as_death, verify_ux_gaps; several existing tests updated. OpenSpec changes: penalty-layout-fixes, wording-polish, class-choice-ui, abandon-as-death, ux-gaps-dng-53.
### Issues
- Class passives (Mana Shell, Shield Wall, Quick Hands) exist in the data but have no effect in code, so Knight and Thief differ only in stat growth; not described in the class cards.
- The worst-case fight screen fits with a small margin; very long future monster names or texts may need another look.
- S23 retest passed all 8 tickets; minor leftovers: treasure and dungeon-complete lines without full stops, a dark background behind the "Vida baja" dialog after resuming at 1 life, the Level Up penalty hint touching the scrollbar, the level-25 map not using the full height, the abandon dialog naming the added penalty rather than the new total.
- OpenSpec changes not validated/archived (CLI missing, DNG-24).

## 2026-12-08 — Mobile: life display uses the reduced maximum after a death (`addc28a`, DNG-46)
### Changes
- After a death the maximum life is `life − life_sequel_penalty` until the next level up (DNG-35), but the life bars showed current / raw `life`: a fully healed hero read "6/10" and a sanctuary that "fully restored" left the bar at 60 %. The hub, exploration and fight-panel life bars now use `CombatRules.get_effective_max_life()` (made public, was `_get_effective_max_life`): the same hero reads "6/6" with a full track. Monster bars unchanged.
- While a penalty is active, a small line under the life bar says what is missing: "(max −4 until level up)" / "(máx. −4 hasta subir de nivel)" (`LIFE_PENALTY_HINT`, new `CombatRules.get_life_penalty()`). It wraps on the narrow hub and fight columns and disappears after the next level up.
- The low-life warning measures 30 % of the reduced maximum (with maximum 6 it fires at 2 life, not already at 3).
- Unchanged on purpose: the Level Up preview rows keep the trained `life` stat as their maximum; the save keeps the raw `life` plus the penalty.
- New test `verify_life_penalty_display` (bars after a death on three screens, sanctuary fills the bar, low-life threshold, hint EN/ES only with a penalty and gone after a level up). OpenSpec change `life-penalty-display`.
### Issues
- Not yet checked on a phone: the hint adds one short line under the life bar (more on the narrow fight panel in Spanish, where it may wrap).
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-08 — Mobile: playtest bot measures life after the death sequel (`93899b5`, DNG-45)
### Changes
- Root cause of the Strength-only playtest hitting `MAX_ACTIONS_PER_RUN`: a playtest-bot loop, not a game soft-lock. The bot measured "hurt" against the raw `life` stat, but after a death the maximum life is `life − life_sequel_penalty` until the next level up. The Strength build never raises Life (10), so after a few deaths a fully healed player read as hurt (6/10 = 60 %): it walked sanctuary ↔ next cell forever (the sanctuary cannot heal past 6), or pressed a Rest the game refused (life and energy full) on every action.
- `tools/playtest_bot.gd`: new `effective_life_ratio()` (current life over the maximum after the sequel) used for fleeing, resting, heading home and wanting a sanctuary; Rest is only chosen when `CombatRules.get_rest_block_reason()` allows it. No game rule changed.
- New test `verify_playtest_life_sequel` (both traced states on a small fixed map, plus a whole run that must end; all three checks fail on the old bot).
- 400 runs per seed (40 × 10 games), stuck before → after: strength seed 2 153 → 0, seed 3 117 → 0, seed 4 141 → 0; default seed 2 0 → 0 (completed 84.3% → 83.8%, level 10 after 20.2 → 20.1 runs).
### Issues
- The stuck runs were hiding deaths: a stuck run is abandoned without a death penalty. With the fix the Strength-only build completes about 40% of its runs (was 31–32%) but dies in about 44% (was 21–25%) and loses the save in all 10 games of every seed (was 0), after reaching level 8–9. A variant that kept the raw life for flee/head-home decisions did no better (seed 3: 9 of 10 games lost, 1 run still stuck). Balance finding for the owner (a Life-less build against the DNG-44 level 5–9 monsters), not changed here.
- UI: the life bar shows `current / life` without the sequel, so after a death a healed player sees e.g. 6/10 and a sanctuary "restores to max" without filling the bar; the low-life warning also compares to the raw `life`. Not changed (owner call).

## 2026-12-07 — Mobile: difficulty retune after unlimited sanctuaries (`bf14f9d`, DNG-44)
### Changes
- From player level 5, only half of the dungeons have a sanctuary (`DungeonGenerator.sanctuary_chance_percent` = 50, `SANCTUARY_CHANCE_FROM_LEVEL` = 5). Levels 1–4 always have one and their dungeons are generated exactly as before. A sanctuary that is there still fully restores on every visit (DNG-43 rule unchanged).
- Monsters of levels 5–9 get 3.5 random stat points per level (was 2.75): level 5 gets 14 points (11), level 9 gets 28 (22). Other levels unchanged.
- How-to-play sanctuary page (EN/ES) adds "From level 5, only about 50% of dungeons have one." / "Desde el nivel 5, solo alrededor del 50% de las mazmorras tiene uno.", numbers read from the generator.
- `tools/playtest.gd` accepts `sanctuary_chance=<percent>`.
- 400 runs per build, completed before → after: default 96.3% → 84.3% (levels 5–9: 99% → 72%), balanced 96.3% → 80.5% (99% → 61%), armored 50.7% → 31.5%, tank 26.8% → 24.8% (pre-DNG-43: 11.7% / 5.3%). Levels 1–4 unchanged; level 10 after 19.7 runs (18.9). 17 candidates measured: `mobile-version/docs/balance-tuning-2026-12-07.md`; OpenSpec change `difficulty-retune`.
- Tests: `verify_balance_tuning` (new monster points, sanctuary chance per level, generated sanctuary share, tutorial sentence EN/ES). `INDEX.md` and `docs/release-readiness.md` updated.
### Issues
- Monster strength alone does not work while every dungeon has a sanctuary: up to 4.0 points per level, levels 5–9 stayed at 91–99% completed (the bot just walks back to heal); stronger monsters only add deaths. Fewer sanctuaries alone was not enough either (86% with none from level 5).
- Deaths rise a little: default 0.8% → 2.3%, balanced 0.8% → 4.3%. Balanced is below the target at levels 5–9 (61%); the level-5–9 band is noisy (±8–10 points, ~100 runs).
- A level-9 monster (28 points) is now much stronger than a level-10 one (18); players of levels 10–12 meet both. No wall seen in the L10+ band (84%), worth watching in play.
- Armored loses most of its DNG-43 gain at levels 5–9 (49% → 13%) and reaches level 10 after 36 runs (26); still far above its pre-DNG-43 numbers. Armor builds still run out of energy often (armored 34%, tank 57%); DNG-37 stays open.
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-07 — Mobile: sanctuary fully restores on every visit (`3130134`, DNG-43)
### Changes
- Owner rule: a sanctuary now restores life, energy and mana to 100% of their maximum every time you enter it, any number of times per run (was a random 50–100%, once per run). `CombatRules.apply_sanctuary(player)` with `SANCTUARY_RESTORE_PERCENT` replaces `SANCTUARY_PERCENT_MIN/MAX` and the single-use check. This reverses release fix 1.1 of 2026-11-14 on purpose.
- Sanctuaries are never marked visited, so the effect applies on every entry and the cell stays blue on the map. Runs saved before this change with a used sanctuary still heal there. Its message shows on every entry ("Santuario: vida, energía y maná restaurados al máximo"), so tap-to-walk still stops on it. `COMBAT_SANCTUARY_USED` removed.
- How-to-play sanctuary page (EN/ES) describes the unlimited full restore; treasure numbers unchanged.
- Playtest bot goes back to a known sanctuary when hurt or tired and prefers a reachable one to retreating; `tools/analyze_balance.gd` reports dungeons with a sanctuary.
- 400 runs per build, completed before → after: default 82.5% → 96.3%, balanced 83.5% → 96.3%, armored 11.7% → 50.7%, tank 5.3% → 26.8%. Level 10 after 18.9 runs (20.7). Table in OpenSpec change `sanctuary-full-restore` (proposal.md).
- Tests: `verify_release_fixes` (enter the same sanctuary twice, both full heals; old-save visited sanctuary), `verify_location_effects`, `verify_combat_rules` updated. `INDEX.md` and `docs/release-readiness.md` updated.
### Issues
- Big difficulty drop: mixed builds finish about 96% of dungeons and levels 5–9 reach 99% completed, far above the DNG-28 target of about 70%. If that is too easy, the knobs are monster strength (`mid_monster_points_per_level`) or fewer sanctuaries; not measured.
- Armor builds still run out of energy often (armored 25.5%, tank 57.5%, up from 43% because it goes deeper); DNG-37 stays open.
- The playtest "after" numbers include the bot change (it now uses sanctuaries smartly), not only the rule.
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-03 — Mobile: monster fight-log wording, playtest bot path fix (DNG-41, DNG-42) — `675f395`
### Changes
- DNG-41: every fight-log line starts with the attack. Monster hits put the damage next and the monster last ("Picadura: 2 de daño de Escorpión gigante", critical "Picadura: 4 de daño crítico de Escorpión gigante"), so only a long monster name gets cut on narrow phones. Dodged and blocked lines (yours and the monster's) also lead with the attack.
- DNG-42: the `no_path` stop in the 2026-12-02 playtest was the bot, not the map. After fleeing it stood in a dead end and its way home crossed the monster it fled from, which its path search never crossed. The bot now walks through and fights when no monster-free way home exists (`tools/playtest_bot.gd`). The generator was already correct: 0 of 4,500 generated dungeons had an unreachable objective.
- New tests: `verify_dungeon_reachability` (levels 1–15 × 300 seeds reachability, deterministic generation, replay of the DNG-42 state) and monster-line checks in `verify_game_over_and_log_wording`. OpenSpec changes `monster-log-wording`, `dungeon-reachability`.
- Playtests unchanged for the default build (82.5% completed, level 10 after 20.7 runs).
### Issues
- OpenSpec changes not validated/archived (CLI missing, DNG-24).

## 2026-12-02 — Mobile: attack tuning, game-over and fight-log wording (`7244357`, DNG-38 to 40)
### Changes
- DNG-39: new data-driven attack fields `armor_piercing` and `strength_bonus_multiplier`; buttons show "−10 armadura". Heavy Attack: 4 damage + double Strength bonus, 2 energy, no mana, ignores 10 armor (the pick against Golems and Giant Scorpions). Arcane Spark: 2 damage, 2 mana, ignores 10 armor (the Mage's armor breaker, takes much less mana from Rest).
- DNG-38: game over explains the cause ("Tu vida máxima llegó a 0: este héroe se perdió y la partida se borró."). The low-life warning says plainly when the next death would delete the save.
- DNG-40: fight-log hit and critical lines name the attack, attack and damage first ("Golpe certero: 2 de daño a Escorpión gigante"), so only a long monster name gets cut.
- DNG-37 (not shipped): two Armor-energy options were measured (energy refund on block; armor lowering fight energy cost) and the owner rejected both, since fight energy tied to armor doesn't make sense. Measurements kept in the tuning doc.
- 400 runs: default build level 2 after 3.0 runs (2.6), level 10 after 20.7 (20.6), completed 82.5% (80.0%); balanced 71.5% → 83.5%. See `mobile-version/docs/balance-tuning-2026-12-02.md`. `tools/attack_matchups.gd` compares all attacks.
- New tests `verify_armor_and_attacks`, `verify_game_over_and_log_wording`. OpenSpec changes `balance-tuning-3`, `game-over-and-log-wording`.
### Issues
- Mixed builds complete more dungeons at levels 5–9 (default 85%, balanced 82%), above the DNG-28 target of about 70%, because Heavy Attack is now useful. Owner may pull it back later (`mid_monster_points_per_level`).
- Armor builds still run out of energy (armored 11.7% completed, 27.5% out of energy); DNG-37 stays open.
- Monster hit lines in the fight log still start with the monster name, so long names can cut the damage.
- One playtest run in 400 hit a level-1 map with no path (`no_path@L1`): a map-generation issue.
- OpenSpec changes not validated/archived (CLI missing, DNG-24).

## 2026-12-02 — Mobile: attack selection (`43428db`, DNG-25)
### Changes
- Fights: choose your attack each round. One button per unlocked attack shows its damage and energy/mana cost as icons. Attacks you can't pay are disabled with the reason ("Necesitás 3 de maná"). Fixed button height, so the fight layout never shifts (`scripts/attack_buttons.gd`).
- New level-1 attack Aimed Strike / Golpe certero: 2 damage, 1 energy, −25% dodge chance (data-driven `accuracy_bonus` in `data/player_abilities.json`, applied in `combat_rules.gd`). It is best against fast monsters (Wasp, Bat); Strike stays better against Snake, Golem and Giant Scorpion.
- Heavy Attack (level 5) and Arcane Spark (level-10 Mage) can now actually be used. Unlocked attacks come from level and class (`CombatRules.get_unlocked_attacks`); old saves load cleanly.
- Playtest bot picks the attack with the lowest expected energy to kill and keeps mana for two Rests; new `tools/attack_matchups.gd` report. 400 runs, default build: level 2 after 2.6 runs (was 3.2), level 10 after 20.6 (20.8), completed 80.0% (74.8%), died 1.3% (2.5%). See `mobile-version/docs/attack-selection-2026-12-02.md`.
- New test `verify_attack_selection`; OpenSpec change `attack-selection`.
### Issues
- Heavy Attack and Arcane Spark values were never tuned; the bot never picks Heavy Attack (always worse per energy than Strike).
- The fight log's hit line doesn't name the attack used.
- OpenSpec change not validated/archived (CLI missing, DNG-24).

## 2026-12-01 — Mobile: tap-to-walk map, wall look, reputation and death-penalty wording (`0b5ae5e`, DNG-33, DNG-35)
### Changes
- DNG-33: tap any reachable square to walk there step by step. Each step is a normal move (same energy, effects, warnings, saves). The walk stops on a fight, a warning or dialog, a sanctuary, a treasure, the entrance or out of energy. Any other move or action cancels it. An unexplored square next to the known area can still be tapped.
- DNG-33: tapping a wall shows "That's a wall" / "Eso es una pared". A square with no known path shows "Can't reach that square" / "No podés llegar a ese casillero". Seen walls are drawn as slate stone with a brick pattern (in code, no new images), so they no longer look like unexplored squares. The how-to-play grid text mentions tapping.
- `scripts/dungeon_paths.gd` gains `find_walk_path()` and `is_walk_destination()`.
- DNG-35: the reputation help says how it is earned and that its use is coming in a future update. For now it has no other effect.
- DNG-35: the death penalty is described plainly with its real value: dying costs 10% of maximum life (rounded up) until the next level up. This replaces "permanent life sequel" / "secuela permanente de vida" in the life help, the low-life warnings and the death message. The value comes from the new `CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT` / `get_death_life_penalty()`.
- Fix: the float rounding in the death penalty took 4 instead of 3 maximum life at 30 max life. It now uses integer maths.
- New tests `verify_map_tap_to_walk` and `verify_help_wording`. OpenSpec changes `map-tap-to-walk` and `clarify-reputation-and-penalty`.
### Issues
- A walk stops whenever it crosses the entrance (by design). It may feel slow on long walks; watch in the next user test.
- The game-over text "The save was deleted" still doesn't say why.
- OpenSpec changes not validated/archived (CLI missing, DNG-24).

## 2026-12-01 — Mobile: balance tuning, run-safety warnings, UI polish (`9b203f5`, DNG-26 to 28, 29 to 32, 34, 36)
### Changes
- Balance (owner decisions, measured with `tools/playtest.gd`, 400 runs per row; see `mobile-version/docs/balance-tuning-2026-12-01.md`):
  - DNG-26: level 1 → 2 needs 70 XP (was 100); later thresholds unchanged; old saves pick it up on load. Level 2 after 3.2 runs (was 4.3).
  - DNG-27: each Armor point gives +2 (was +1); class armor growth keeps its ratio (Mage 1, Thief 2, Knight 4). Monster armor unchanged, so player attacks are not blocked more often.
  - DNG-28: monster levels 5–9 get 2.75 points per level (proposal was 2.5, which left levels 5–9 at 79–87% completed). Completion at levels 5–9: 91.8% → 76.6%; deaths there 1.1%.
  - DNG-32: a successful treasure gives 12 run XP (was 5) and 10% of max energy; trap chance unchanged; result lines state the real amounts ("Treasure! +12 run XP, +3 energy" / "It was a trap: −2 life").
  - Combined: level 10 after 20.8 runs (was 23.3). `verify_balance` thresholds unchanged.
- Warnings: DNG-30 the low-energy warning says all run XP is lost (with the current amount); DNG-31 one-time low-life warning at 30% life; DNG-29 the line under Retreat shows the way back ("Retreat at the green entrance: 6 steps · 7 energy", red when barely enough) plus a one-time "Turn back now" warning (`scripts/dungeon_paths.gd`, BFS over known walkable cells). One warning per action, in priority order.
- UI: DNG-34 "Monsters left: N" chip on the exploration HUD (tap for help); DNG-36 one-line fight log entries so the fight layout never moves, "Coming soon" hub buttons hidden (`SHOW_COMING_SOON_ACTIONS`), the Rest reason shown inside the disabled Rest button.
- New tests `verify_balance_tuning`, `verify_run_safety`, `verify_ui_polish`; full suite 35/35. Checked on the S23 emulator (HUD counter, way-back line, fight log, new level-2 threshold on an old save). OpenSpec changes `balance-tuning-2`, `run-safety-warnings`, `ui-polish-user-test-2`.
### Issues
- DNG-27 target not met: the pure Armor build is still far behind balanced (5–7% completed vs ~70%); it runs out of energy because fights last as long. Alternatives listed in the tuning doc; owner decision pending.
- With the "levels 5–9 only" rule, a level-9 monster (22 points) is stronger than a level-10 one (18). Watch in play.
- OpenSpec changes not validated/archived (CLI missing, DNG-24); archive `energy-loss-feedback` and `retreat-feedback` before `run-safety-warnings`.

## 2026-12-01 — Mobile: map polish, stat labels and XP wording (`54c71b2`, DNG-20, DNG-23)
### Changes
- DNG-20: tap the square up/down/left/right of the player to move there (same path as the D-pad, 48 px tap target, input cooldown respected). Collect Treasure is drawn on top of the exploration feedback line, which always keeps one button height, so the D-pad, Rest and Retreat no longer move when a treasure appears. Rest/Sanctuary/treasure messages clear on the next move (already true since DNG-16; now tested).
- DNG-20 follow-up from user test 2: the first version reserved a separate row for Collect Treasure, which shrank the map to about half the screen width on the S23 size; replaced by the overlay above (costs 8 px).
- DNG-23: the reputation bar is labelled; "Total XP"/"Dungeon XP" renamed to "Level XP"/"Run XP" (ES "XP nivel"/"XP expedición") in the bars, stat help, results, warnings and tutorial; the stat help explains what reputation is for and when run XP is kept or lost.
- New tests `verify_map_interaction`, `verify_stat_labels`; full suite 31/31. OpenSpec changes `map-interaction-polish`, `stat-labels-and-xp-wording`.
- User test 2 (simulated player "Sofía", S23 size, Spanish): findings filed as DNG-29 to DNG-36; comments added to DNG-25, DNG-26, DNG-27.
### Issues
- OpenSpec changes not validated/archived (CLI missing, DNG-24).
- The Collect Treasure overlay was not checked on a device: the S23 emulator would not start (stuck, never connected to adb). Covered by `verify_map_interaction` and `verify_ui_shell`.
- While Collect Treasure is visible it covers the feedback line (e.g. a Rest result on a treasure cell).

## 2026-11-26 — Mobile: retreat feedback, readable stat bars, one stat order (`591359e`, DNG-17 to DNG-19)
### Changes
- DNG-17: a line under Retreat says "Return to the green entrance to retreat" when away from it; the entrance cell has a light-green ring, and an arrow on the map edge points to it when it is out of view; the retreat result shows the XP kept and the total XP toward the next level.
- DNG-18: stat numbers sit in their own column beside a slimmer bar, on the plain background, readable at any fill level (contrast checked by the test).
- DNG-19: one canonical stat order (`scripts/stat_order.gd`: life, energy, mana, armor, strength, speed, reputation, experience, dungeon XP) used by the hub, exploration HUD, Level Up, its guide and the fight panel.
- New tests `verify_retreat_feedback`, `verify_stat_bars`, `verify_stat_order`; full suite 30/30. Checked on the Pixel 3a emulator (hub, map, retreat result, Level Up). OpenSpec changes `retreat-feedback`, `readable-stat-bars`, `consistent-stat-order`.
### Issues
- OpenSpec changes not validated/archived (CLI missing, DNG-24).
- The Retreat reason line reserves about 28 px all the time, making map cells slightly smaller on short screens.
- Not checked on the large-phone emulator or in Spanish on a device (covered by tests).

## 2026-11-26 — Mobile: progression hints and Rest rework (`867cf10`, DNG-14 to DNG-16)
### Changes
- DNG-14 (decision): 1.0 gets attack selection only; follow-up DNG-25. No code change.
- DNG-15: hints for the 5 starting points and the level-10 class unlock on the hub and Level Up (`CLASS_CHOICE_LEVEL` constant). Playtest bot gains `allocation=` strategies. Analysis report `mobile-version/docs/progression-check-2026-11-26.md`: pacing on target (level 2 in 4.7 runs); level 1 is the slowest level; Strength is necessary but does not dominate. Tuning recommendations are listed there, not applied.
- DNG-16: Rest restores a fixed 30% life / 20% energy for 5 mana (was random 10–40% / 5–25%); the button shows the cost; a result line shows the real gains; disabled with a reason (not enough mana, or life and energy full); exploration messages clear on the next move. Playtest comparison of 3 candidates in `openspec/changes/rest-rework/design.md`.
- New tests `verify_progression_hints`, `verify_rest`; full suite 27/27. OpenSpec changes `progression-hints`, `rest-rework`.
### Issues
- OpenSpec changes not validated/archived (CLI missing, DNG-24).
- Progression tuning recommendations (level-1 threshold, Armor value, harder levels 5–9) need a decision.

## 2026-11-26 — Mobile: dialog fixes and combat feedback (`047a9e5`, DNG-11 to DNG-13)
### Changes
- DNG-11: Back on Level Up (on-screen and Android back) asks "Discard changes?" when points are staged; leaves at once otherwise.
- DNG-12: hub Exit asks "Exit game?" (progress is saved). Root cause: `CONFIRM_EXIT_*` had carried the Level Up discard warning since the first version. Every confirmation now sets its own title, message and button labels, and closing clears the pending action.
- DNG-13: floating damage numbers and "Blocked"/"Dodged"/"Critical!" labels over both fighters; fight log of the last 4 attacks with numbers; plain-language combat text replaces the "was protected" jargon (`scripts/combat_feedback.gd`, `fight_log.gd`, `damage_numbers.gd`). Combat rules unchanged; results now also report the damage dealt.
- New tests `verify_dialog_fixes`, `verify_combat_feedback`; full suite 25/25. OpenSpec changes `confirmation-dialog-fixes`, `combat-feedback`.
### Issues
- OpenSpec changes not validated/archived (CLI missing, DNG-24).
- On the emulator, a full 4-line fight log moves the encounter layout up a few pixels.
- Dialog changes checked by tests only, not on a device.

## 2026-11-26 — Mobile: P1 user-test fixes (`2f6b0fb`, DNG-5 to DNG-10)
### Changes
- DNG-5: main menu shows a logo (`assets/ui/logo.svg`) and the translated title.
- DNG-6: 6-page "How to play" tutorial on the first dungeon entry (`scripts/tutorial.gd`); Skip/Next/Done, reopenable from Settings; "seen" flag stored in the settings file. Rest/Sanctuary/treasure numbers are now named constants in `combat_rules.gd` (values unchanged).
- DNG-7: tapping any stat bar (hub, exploration, Level Up, fight panel) shows its name and description (`scripts/stat_help.gd`); Level Up shows a "What each stat does" guide.
- DNG-8: complete Spanish UI: data names (monsters, abilities, classes, effects) translated at display time (`scripts/localized_names.gd`); static texts refreshed on language change; new `tests/verify_localization.gd` sweeps every screen.
- DNG-9: 300 ms input cooldown after any screen/modal change swallows carried-over taps.
- DNG-10: "Victory!" screen after a won fight (monster, XP gained, run XP) with Continue; the last monster folds into the single dungeon-completed result.
- Fix: a delayed `_finish_depleted_dungeon_exit()` could run twice and wipe the next run (made automated balance runs timing-dependent).
- New tests: `verify_first_run_tutorial`, `verify_stat_help`, `verify_localization`, `verify_input_cooldown`, `verify_fight_victory`. Full suite 23/23.
- OpenSpec changes: `main-menu-branding`, `first-run-tutorial`, `stat-help`, `complete-spanish-localization`, `input-cooldown-after-screen-change`, `fight-victory-result`.
### Issues
- OpenSpec CLI not installed: the six changes are not validated or archived yet (see DNG-24).
- Checked on the Android emulators: menu, stat help, and tutorial. The victory screen and the Spanish UI were checked by tests only.
- Spanish name choices to review: Goblin → "Trasgo", Kobold → "Kóbold".

## 2026-11-26 — Mobile: low-energy warning and experience-lost message (`b5bd00b`, DNG-4)
### Changes
- One-time "Low energy" warning per run when energy drops to 25% of maximum or below. It shows the energy left and the dungeon XP at risk, and advises retreating at the entrance (`mobile-version/scripts/main.gd`, `_warn_if_energy_low`).
- Energy and life depletion results now state the dungeon experience lost.
- EN/ES strings `LOW_ENERGY_TITLE`, `LOW_ENERGY_MESSAGE`, `DUNGEON_EXPERIENCE_LOST`.
- OpenSpec change `openspec/changes/energy-loss-feedback` (not archived yet) and new `tests/verify_energy_warning.gd`.
- Origin: user test with two simulated players on Android emulators; 20 follow-up tickets DNG-4 to DNG-23.
### Issues
- OpenSpec CLI is not installed here, so the change has not been validated or archived yet.

## 2026-11-26 — Project documentation
### Changes
- Added `INDEX.md` (project, architecture, definitions, rules, testing, deployment, CI/CD) and this `CHANGELOG.md`.
### Issues
- None known.

## 2026-11-14 — Mobile: progression balance (`566dc9e`, DNG-3)
### Changes
- OpenSpec change `progression-balance` (archived).
- Basic attack 3 damage / 1 energy; Strength adds damage; easier level-1 monsters; monster XP × 4.
- One monster-count formula at every level; map grows with level from 10 (max 25×25); narrower monster level ranges.
- Post-level-10 experience/reputation thresholds grow ~11% per level instead of ~120%.
- Saved attacks refresh from ability data on load.
- New `tools/playtest.gd`, `tools/playtest_bot.gd` and `tests/verify_balance.gd`.
- Measured: dungeons completed 0% → 56%, out-of-energy runs 66% → 6%, level 10 reached in ~25 runs.
### Issues
- Levels 5–9 are easy (~87% of dungeons completed).

## 2026-11-14 — Mobile: release-blocking gameplay fixes (`dbd160a`)
### Changes
- Sanctuaries heal once per dungeon run.
- Victory and dungeon completion resolve before the energy-depletion check.
- Atomic saves with temp/backup recovery; save format v2 (v1 still loads).
- Active runs persist on every action and on app pause; Load Game resumes them.
- Android back navigates in-game with quit/leave/abandon confirmations; new "abandon expedition".
- Fight disabled with an explanation when the attack cannot be paid.
- Progression indicator shows convertible level-ups.
- Mage armor growth 0.5 → 1; class growth must be whole numbers.
- Start Game confirms before replacing any save file, even unreadable ones.
- Added `mobile-version/docs/release-readiness.md` and `tests/verify_release_fixes.gd`.
### Issues
- Not releasable yet: scope decisions, polish and Google Play setup (AAB build, store listing, closed testing) pending.

## 2026-11-12 — Mobile: fixes and restyling (`b59b5a1`)
### Changes
- New SVG art for player, monsters and D-pad/status icons; removed old monster art.
- Centralized theme (`scripts/ui_theme.gd`), touch sizes, safe-area insets, ad banner slot (`ad_slot_config.gd`).
- OpenSpec changes: combat and dungeon balance, experience accumulation, mobile UI refresh, playable feedback,
  save-game persistence, settings and "coming soon" screens.
- Expanded `mobile-version/README.md` (testing, emulator, exporting, OpenSpec workflow).
### Issues
- Progression effectively blocked (0% dungeons completed in automated runs), fixed on 2026-11-14.

## 2026-11-12 — Mobile: first Godot version (`476a6c0`)
### Changes
- Added `mobile-version/`: Godot 4 portrait dungeon crawler written with Codex.
- Localized main menu (EN/ES), new game, dungeon exploration, monster encounters, D20 combat,
  leveling and player classes, data-driven JSON content, headless `verify_*.gd` tests.
- OpenSpec specs and archived changes dated 2026-07-27/28.
### Issues
- Several gameplay bugs and balance problems (see the following entries).

## 2024-08-03 — Web: dungeon data service URL (`43ac7b9`)
### Changes
- `DungeonsDataService` gains an alternative LAN backend URL (commented out).
### Issues
- Backend URL is hardcoded; there are no environment files.

## 2024-08-03 — Web: first playable version (`0a554a8`)
### Changes
- Login, new-player, game, dungeon and player components; quest dialog and snackbar.
- `Player`, `Dungeon`, `Location` models; stats formulas; combat, rest, quest and flee mechanics.
- Dungeon fetched from `dungeons_backend` (`127.0.0.1:4600`); Angular Material UI with SVG Repo icons.
### Issues
- Login is mocked in `PlayerService` (one hardcoded username, no backend call).
- Energy cost of movement and flee damage are commented out in `DungeonComponent`.
- New-player screen has no logic; `actions` component is empty.
- No unit tests (default spec removed).

## 2024-05-14 — Initial commit (`a8587b8`)
### Changes
- Angular CLI 17.3.7 scaffold.
### Issues
- None known.
