extends SceneTree
## Verifies the AdMob banner integration (DNG-22) headless, without the AdMob plugin:
## - the ad slot collapses when ads are unavailable (no plugin, no release IDs, consent not
##   given, failed load) and opens with the banner's real height once one loads;
## - the banner shows only on the allowed screens (menu, hub, settings, level up);
## - debug builds always use Google's test IDs, release builds the configured real IDs;
## - the config loader reads the example/real file format and logs never expose real IDs;
## - Settings shows "Privacy options" only when UMP requires it (EN/ES).
## The plugin is replaced by FakeBackend, which implements the admob_backend.gd interface.

const AdSlotConfig := preload("res://scripts/ad_slot_config.gd")
const AdMobIds := preload("res://scripts/admob_ids.gd")
const AdBanner := preload("res://scripts/ad_banner.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const TEST_SAVE_PATH := "user://verify_admob_banner.json"
const TEST_SETTINGS_PATH := "user://verify_admob_banner.cfg"
const TEST_REAL_CONFIG_PATH := "user://verify_admob_banner_ids.cfg"
## Made-up IDs shaped like real ones (not Google's test publisher).
const FAKE_REAL_APP_ID := "ca-app-pub-1234567890123456~1234567890"
const FAKE_REAL_BANNER_ID := "ca-app-pub-1234567890123456/9876543210"
const FAKE_PUBLISHER := "1234567890123456"

## Stand-in for scripts/admob_backend.gd: records every call; the test decides the outcomes.
class FakeBackend:
	extends RefCounted
	var consent_allows := true
	var privacy_required := false
	var height_px := 150
	var consent_requests: Array = []
	var loaded_units: Array[String] = []
	var shown := 0
	var hidden := 0
	var destroyed := 0
	var privacy_forms := 0
	var on_loaded: Callable
	var on_failed: Callable

	## Consent flow: answers at once (form shown or not, the result is consent_allows).
	func request_consent(geography: String, hashes: PackedStringArray, on_done: Callable) -> void:
		consent_requests.append({"geography": geography, "hashes": hashes})
		on_done.call("")

	func can_request_ads() -> bool:
		return consent_allows

	func is_privacy_options_required() -> bool:
		return privacy_required

	func show_privacy_options(on_done: Callable) -> void:
		privacy_forms += 1
		on_done.call("")

	func initialize(on_done: Callable) -> void:
		on_done.call()

	## Keeps the callbacks so the test can make the load succeed or fail.
	func load_banner(unit_id: String, loaded: Callable, failed: Callable) -> void:
		loaded_units.append(unit_id)
		on_loaded = loaded
		on_failed = failed

	func banner_height_px() -> int:
		return height_px

	func show_banner() -> void:
		shown += 1

	func hide_banner() -> void:
		hidden += 1

	func destroy_banner() -> void:
		destroyed += 1

var main: Control

func _init() -> void:
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	SettingsStore.save_locale("en", TEST_SETTINGS_PATH)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	get_root().add_child(main)
	await process_frame

	for check: Callable in [_check_config_loader, _check_id_selection, _check_logs_hide_ids,
			_check_no_plugin_collapses_slot, _check_allowed_screens, _check_banner_flow_in_main,
			_check_consent_not_given, _check_failed_load, _check_release_without_ids,
			_check_privacy_options]:
		if not check.call():
			return
	AdSlotConfig.enabled = true
	AdSlotConfig.height = AdSlotConfig.DEFAULT_HEIGHT
	SaveGame.delete_save(TEST_SAVE_PATH)
	SettingsStore.delete_settings(TEST_SETTINGS_PATH)
	DirAccess.remove_absolute(TEST_REAL_CONFIG_PATH)
	quit(0)

## The committed example parses, holds no usable IDs, and a real file in the same format is read.
func _check_config_loader() -> bool:
	var example := AdMobIds.load_config(AdMobIds.EXAMPLE_CONFIG_PATH)
	if String(example[AdMobIds.KEY_APP_ID]).is_empty() or String(example[AdMobIds.KEY_BANNER_ID]).is_empty():
		return _fail("The example config should parse and contain placeholder IDs.")
	if AdMobIds.has_release_ids(example) or AdMobIds.has_release_banner_id(example):
		return _fail("The example placeholders must never count as real IDs.")
	if example[AdMobIds.KEY_CONSENT_GEOGRAPHY] != "disabled":
		return _fail("The example should keep the consent debug geography disabled.")
	var missing := AdMobIds.load_config("user://does_not_exist_admob.cfg")
	if not String(missing[AdMobIds.KEY_BANNER_ID]).is_empty():
		return _fail("A missing config file should give empty IDs, not an error.")
	_write_real_config("eea")
	var real := AdMobIds.load_config(TEST_REAL_CONFIG_PATH)
	if real[AdMobIds.KEY_APP_ID] != FAKE_REAL_APP_ID or real[AdMobIds.KEY_BANNER_ID] != FAKE_REAL_BANNER_ID:
		return _fail("The loader should read the app and banner IDs of a real config file.")
	if real[AdMobIds.KEY_CONSENT_GEOGRAPHY] != "eea" or real[AdMobIds.KEY_TEST_DEVICE_HASHES] != PackedStringArray(["HASH1"]):
		return _fail("The loader should read the debug consent settings.")
	if not AdMobIds.has_release_ids(real):
		return _fail("Well-formed non-test IDs should count as release IDs.")
	var test_ids := {AdMobIds.KEY_APP_ID: AdMobIds.TEST_APP_ID, AdMobIds.KEY_BANNER_ID: AdMobIds.TEST_BANNER_UNIT_ID}
	if AdMobIds.has_release_ids(test_ids):
		return _fail("Google's test IDs must not count as release IDs.")
	var from_env := AdMobIds.apply_environment(AdMobIds.empty_config(), {
		AdMobIds.ENV_APP_ID: FAKE_REAL_APP_ID, AdMobIds.ENV_BANNER_ID: FAKE_REAL_BANNER_ID})
	if not AdMobIds.has_release_ids(from_env):
		return _fail("The DUNGEONS_ADMOB_ANDROID_* environment variables should provide the IDs.")
	var untouched := AdMobIds.apply_environment(real, {})
	if untouched[AdMobIds.KEY_BANNER_ID] != FAKE_REAL_BANNER_ID:
		return _fail("Unset environment variables should keep the file's IDs.")
	return true

## Debug builds always get the test IDs; release builds the real ones, or none.
func _check_id_selection() -> bool:
	var real := AdMobIds.load_config(TEST_REAL_CONFIG_PATH)
	var debug_ids := AdMobIds.resolve(true, real)
	if debug_ids[AdMobIds.KEY_APP_ID] != AdMobIds.TEST_APP_ID or debug_ids[AdMobIds.KEY_BANNER_ID] != AdMobIds.TEST_BANNER_UNIT_ID:
		return _fail("Debug builds must use Google's test IDs even with real IDs configured.")
	var release_ids := AdMobIds.resolve(false, real)
	if release_ids[AdMobIds.KEY_BANNER_ID] != FAKE_REAL_BANNER_ID or release_ids["source"] != AdMobIds.SOURCE_RELEASE:
		return _fail("Release builds should use the configured banner unit.")
	var none := AdMobIds.resolve(false, AdMobIds.empty_config())
	if not String(none[AdMobIds.KEY_BANNER_ID]).is_empty() or none["source"] != AdMobIds.SOURCE_NONE:
		return _fail("A release build without real IDs should have no banner unit (ads off).")
	# Fake backend in a debug build with real IDs configured: the request uses the test unit.
	var banner := _new_banner()
	var backend := FakeBackend.new()
	banner.start(backend, true, real)
	var used_test_unit: bool = backend.loaded_units == [AdMobIds.TEST_BANNER_UNIT_ID]
	var geography_used: bool = backend.consent_requests.size() == 1 and backend.consent_requests[0]["geography"] == "eea"
	banner.free()
	if not used_test_unit:
		return _fail("A debug build should request the banner with the test ad unit, got %s." % [backend.loaded_units])
	if not geography_used:
		return _fail("Debug builds should pass the configured consent debug geography to UMP.")
	var release_banner := _new_banner()
	var release_backend := FakeBackend.new()
	release_banner.start(release_backend, false, real)
	var release_ok: bool = release_backend.loaded_units == [FAKE_REAL_BANNER_ID] and release_backend.consent_requests[0]["geography"] == "disabled"
	release_banner.free()
	if not release_ok:
		return _fail("A release build should use the real unit and never the consent debug geography.")
	return true

## Log texts and the runtime file never carry IDs they must not carry.
func _check_logs_hide_ids() -> bool:
	var real := AdMobIds.load_config(TEST_REAL_CONFIG_PATH)
	for ids: Dictionary in [AdMobIds.resolve(false, real), AdMobIds.resolve(true, real), AdMobIds.resolve(false, AdMobIds.empty_config())]:
		var text := AdMobIds.describe(ids)
		if text.is_empty() or FAKE_PUBLISHER in text or "ca-app-pub" in text:
			return _fail("The AdMob log line must not contain an ID: '%s'." % text)
	var release_text := AdMobIds.build_runtime_config_text(real, false)
	if FAKE_REAL_APP_ID in release_text or not FAKE_REAL_BANNER_ID in release_text or "HASH1" in release_text:
		return _fail("The release runtime file should hold only the banner unit ID.")
	var debug_text := AdMobIds.build_runtime_config_text(real, true)
	if FAKE_PUBLISHER in debug_text or not "eea" in debug_text:
		return _fail("The debug runtime file should hold only the debug consent settings, no ID.")
	return true

## Headless there is no plugin: the slot is collapsed on every screen, also where ads are allowed.
func _check_no_plugin_collapses_slot() -> bool:
	if AdBanner.is_platform_supported():
		return _fail("Headless tests should not detect the AdMob plugin.")
	if main.ad_banner == null or main.ad_banner.state != AdBanner.State.OFF:
		return _fail("Without the plugin the banner controller should be OFF.")
	if AdSlotConfig.enabled:
		return _fail("Without the plugin the ad slot should be collapsed.")
	for screen: String in ["_show_main_menu_view", "_show_new_game_view", "_show_settings_view"]:
		main.call(screen)
		if main.is_ad_slot_visible() or main.get_ad_reserved_height() != 0.0:
			return _fail("%s should not reserve ad space without a banner." % screen)
		if main.main_menu_view.offset_bottom != -float(main.safe_insets["bottom"]):
			return _fail("The menu should use the full safe area without a banner.")
	return true

## Only menu, hub, settings and level up allow the banner; exploration and combat never.
func _check_allowed_screens() -> bool:
	AdSlotConfig.enabled = true
	var expected := {
		AdSlotConfig.SCREEN_MENU: true, AdSlotConfig.SCREEN_HUB: true, AdSlotConfig.SCREEN_SETTINGS: true,
		AdSlotConfig.SCREEN_LEVEL_UP: true, AdSlotConfig.SCREEN_EXPLORE: false, AdSlotConfig.SCREEN_ENCOUNTER: false,
	}
	for screen: String in expected:
		if AdSlotConfig.allows(screen) != expected[screen]:
			AdSlotConfig.enabled = false
			return _fail("AdSlotConfig.allows(%s) should be %s." % [screen, expected[screen]])
	AdSlotConfig.enabled = false
	if AdSlotConfig.allows(AdSlotConfig.SCREEN_MENU):
		return _fail("A collapsed slot should not allow any screen.")
	return true

## Full flow on the real main scene: consent OK → load → slot opens with the banner's height,
## banner shown on the menu and hub, hidden in the dungeon, shown again back on the hub.
func _check_banner_flow_in_main() -> bool:
	var backend := FakeBackend.new()
	main._show_main_menu_view()
	main.ad_banner.start(backend, true, AdMobIds.empty_config())
	if AdSlotConfig.enabled or main.is_ad_slot_visible():
		return _fail("The slot should stay collapsed while the banner is loading.")
	if backend.loaded_units.size() != 1:
		return _fail("Consent allowing ads should initialise the SDK and request one banner.")
	backend.on_loaded.call()
	var expected_height := AdBanner.pixels_to_logical(backend.height_px, main.ad_banner._viewport_height(), main.ad_banner._window_height())
	if not AdSlotConfig.enabled or AdSlotConfig.height != expected_height or expected_height <= 0:
		return _fail("A loaded banner should open the slot with its real height (%d), got %d." % [expected_height, AdSlotConfig.height])
	if not main.is_ad_slot_visible() or -main.main_menu_view.offset_bottom < float(AdSlotConfig.reserved_height()):
		return _fail("With a banner the menu content should stop above the slot.")
	if backend.shown == 0 or not main.ad_banner.is_banner_showing():
		return _fail("The banner should be shown on the menu.")
	main._show_new_game_view()
	if not main.is_ad_slot_visible() or not main.ad_banner.is_banner_showing():
		return _fail("The banner should be shown on the hub.")
	var hidden_before: int = backend.hidden
	main.start_dungeon_exploration()
	if main.is_ad_slot_visible() or main.ad_banner.is_banner_showing() or backend.hidden <= hidden_before:
		return _fail("The banner should be hidden during exploration.")
	main._show_new_game_view()
	if not main.ad_banner.is_banner_showing():
		return _fail("The banner should come back on the hub after the dungeon.")
	if AdBanner.pixels_to_logical(0, 844.0, 2340.0) != 0 or AdBanner.pixels_to_logical(150, 844.0, 2340.0) != 55:
		return _fail("pixels_to_logical should scale physical to logical pixels, rounding up.")
	return true

## Consent required but not given: no SDK, no banner request, slot collapsed.
func _check_consent_not_given() -> bool:
	var backend := FakeBackend.new()
	backend.consent_allows = false
	main.ad_banner.start(backend, true, AdMobIds.empty_config())
	main._show_main_menu_view()
	if main.ad_banner.state != AdBanner.State.BLOCKED or not backend.loaded_units.is_empty():
		return _fail("Without consent no banner should be requested.")
	if AdSlotConfig.enabled or main.is_ad_slot_visible():
		return _fail("Without consent the slot should be collapsed.")
	return true

## A failed load (no fill, offline) collapses the slot and schedules a retry; the retry loads.
func _check_failed_load() -> bool:
	var backend := FakeBackend.new()
	main.ad_banner.start(backend, true, AdMobIds.empty_config())
	main._show_main_menu_view()
	backend.on_failed.call("Network error")
	if main.ad_banner.state != AdBanner.State.FAILED or AdSlotConfig.enabled or main.is_ad_slot_visible():
		return _fail("A failed load should keep the slot collapsed.")
	var timer: Timer = main.ad_banner.get_node("RetryTimer")
	if timer.is_stopped():
		return _fail("A failed load should schedule a retry.")
	timer.stop()
	main.ad_banner._on_retry_timeout()
	if backend.loaded_units.size() != 2:
		return _fail("The retry should request a new banner.")
	backend.on_loaded.call()
	if not main.is_ad_slot_visible() or main.ad_banner.failed_loads != 0:
		return _fail("A successful retry should open the slot and reset the failure count.")
	return true

## A release build without real IDs runs no consent flow and requests no ad.
func _check_release_without_ids() -> bool:
	var backend := FakeBackend.new()
	main.ad_banner.start(backend, false, AdMobIds.empty_config())
	if main.ad_banner.state != AdBanner.State.OFF or not backend.consent_requests.is_empty() or AdSlotConfig.enabled:
		return _fail("A release build without real IDs should keep ads off.")
	return true

## Settings shows "Privacy options" only when UMP requires it, translated, and opens the form.
func _check_privacy_options() -> bool:
	var backend := FakeBackend.new()
	main.ad_banner.start(backend, true, AdMobIds.empty_config())
	main._show_settings_view()
	if main.settings_privacy_button.visible:
		return _fail("Privacy options should be hidden when UMP does not require it.")
	backend.privacy_required = true
	main.ad_banner.start(backend, true, AdMobIds.empty_config())
	if not main.settings_privacy_button.visible:
		return _fail("Privacy options should show in Settings when UMP requires it.")
	if main.settings_privacy_button.text != "Privacy options":
		return _fail("Privacy options label (EN) is '%s'." % main.settings_privacy_button.text)
	main._select_locale("es")
	if main.settings_privacy_button.text != "Opciones de privacidad":
		return _fail("Privacy options label (ES) is '%s'." % main.settings_privacy_button.text)
	main._select_locale("en")
	main.settings_privacy_button.pressed.emit()
	if backend.privacy_forms != 1:
		return _fail("The Privacy options button should open UMP's privacy options form.")
	backend.consent_allows = false
	main.ad_banner.open_privacy_options()
	if main.ad_banner.state != AdBanner.State.BLOCKED or AdSlotConfig.enabled:
		return _fail("Withdrawing consent in the privacy options should remove the banner.")
	return true

## Writes a config file shaped like a real config/admob.cfg with made-up IDs.
func _write_real_config(geography: String) -> void:
	var config := ConfigFile.new()
	config.set_value(AdMobIds.SECTION_ANDROID, AdMobIds.KEY_APP_ID, FAKE_REAL_APP_ID)
	config.set_value(AdMobIds.SECTION_ANDROID, AdMobIds.KEY_BANNER_ID, FAKE_REAL_BANNER_ID)
	config.set_value(AdMobIds.SECTION_DEBUG, AdMobIds.KEY_CONSENT_GEOGRAPHY, geography)
	config.set_value(AdMobIds.SECTION_DEBUG, AdMobIds.KEY_TEST_DEVICE_HASHES, PackedStringArray(["HASH1"]))
	config.save(TEST_REAL_CONFIG_PATH)

## A standalone banner controller in the tree (has its retry timer).
func _new_banner() -> Node:
	var banner: Node = AdBanner.new()
	get_root().add_child(banner)
	return banner

func _fail(message: String) -> bool:
	push_error(message)
	quit(1)
	return false
