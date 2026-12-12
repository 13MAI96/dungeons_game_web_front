extends RefCounted
## AdMob IDs and their configuration (DNG-22).
##
## Which IDs a build uses:
## - Debug builds ALWAYS use Google's public AdMob test IDs, whatever the configuration says.
## - Release builds use the real IDs, which never live in the repository. They come from the
##   untracked `config/admob.cfg` (template: `config/admob.example.cfg`) or the
##   `DUNGEONS_ADMOB_ANDROID_APP_ID` / `DUNGEONS_ADMOB_ANDROID_BANNER_ID` environment variables at
##   export time. The export plugin `addons/dungeons_admob_ids` writes the app ID into the
##   Android manifest and packs the banner unit ID into the release PCK as
##   `res://config/admob_runtime.cfg` (generated, never on disk).
## - A release build without real IDs shows NO ads (empty banner unit ID): the slot collapses
##   and neither the consent form nor the SDK runs. Shipping Google's test IDs in a store build
##   earns nothing and must not reach players, so "no ads" is the safe fallback.
##
## Logging rule: real IDs are never printed. Use `describe()` for logs, which only names the
## source of the IDs.

## Google's official AdMob test IDs (public, safe to commit).
## https://developers.google.com/admob/android/test-ads
const TEST_APP_ID := "ca-app-pub-3940256099942544~3347511713"
## Anchored adaptive banner test unit.
const TEST_BANNER_UNIT_ID := "ca-app-pub-3940256099942544/9214589741"
## Publisher part shared by every Google test ID; used to tell test IDs from real ones.
const TEST_PUBLISHER := "ca-app-pub-3940256099942544"

## Local, untracked file with the real IDs (git-ignored) and its committed template.
const LOCAL_CONFIG_PATH := "res://config/admob.cfg"
const EXAMPLE_CONFIG_PATH := "res://config/admob.example.cfg"
## File the export plugin packs into exported builds (never written to the project folder).
const RUNTIME_CONFIG_PATH := "res://config/admob_runtime.cfg"

## Environment variables that override the local file at export time (CI secrets).
const ENV_APP_ID := "DUNGEONS_ADMOB_ANDROID_APP_ID"
const ENV_BANNER_ID := "DUNGEONS_ADMOB_ANDROID_BANNER_ID"

## Config file layout (ConfigFile / INI format).
const SECTION_ANDROID := "android"
const KEY_APP_ID := "app_id"
const KEY_BANNER_ID := "banner_unit_id"
const SECTION_DEBUG := "debug"
## UMP debug geography for debug builds only: "disabled", "eea" or "not_eea".
const KEY_CONSENT_GEOGRAPHY := "consent_debug_geography"
## Hashed device IDs UMP prints in logcat; needed for the debug geography on a real phone.
const KEY_TEST_DEVICE_HASHES := "test_device_hashed_ids"

## Values of `ids["source"]`, the only part of the IDs that may be logged.
const SOURCE_TEST := "google-test-ids"
const SOURCE_RELEASE := "release-config"
const SOURCE_NONE := "none"

## App IDs contain "~", ad unit IDs contain "/"; both start with the publisher ID.
const APP_ID_PATTERN := "^ca-app-pub-\\d{16}~\\d{10}$"
const AD_UNIT_ID_PATTERN := "^ca-app-pub-\\d{16}/\\d{10}$"

## Reads a config file in the `admob.example.cfg` format. Returns
## {"app_id", "banner_unit_id", "consent_debug_geography", "test_device_hashed_ids"};
## a missing or unreadable file gives empty values (never an error, never a crash).
static func load_config(path: String) -> Dictionary:
	var result := empty_config()
	var config := ConfigFile.new()
	if not FileAccess.file_exists(path) or config.load(path) != OK:
		return result
	result[KEY_APP_ID] = String(config.get_value(SECTION_ANDROID, KEY_APP_ID, "")).strip_edges()
	result[KEY_BANNER_ID] = String(config.get_value(SECTION_ANDROID, KEY_BANNER_ID, "")).strip_edges()
	result[KEY_CONSENT_GEOGRAPHY] = String(config.get_value(SECTION_DEBUG, KEY_CONSENT_GEOGRAPHY, "disabled")).strip_edges().to_lower()
	var hashes: Variant = config.get_value(SECTION_DEBUG, KEY_TEST_DEVICE_HASHES, PackedStringArray())
	result[KEY_TEST_DEVICE_HASHES] = PackedStringArray(hashes) if hashes is PackedStringArray or hashes is Array else PackedStringArray()
	return result

## Configuration with no IDs and no debug settings.
static func empty_config() -> Dictionary:
	return {
		KEY_APP_ID: "",
		KEY_BANNER_ID: "",
		KEY_CONSENT_GEOGRAPHY: "disabled",
		KEY_TEST_DEVICE_HASHES: PackedStringArray(),
	}

## Returns `config` with the app and banner IDs replaced by the environment variables that are
## set (CI secrets win over the local file). `environment` maps variable names to values so tests
## can pass a fake environment; when it is null the process environment is read.
static func apply_environment(config: Dictionary, environment: Variant = null) -> Dictionary:
	var result := config.duplicate()
	for pair: Array in [[ENV_APP_ID, KEY_APP_ID], [ENV_BANNER_ID, KEY_BANNER_ID]]:
		var value := OS.get_environment(pair[0]) if environment == null else String((environment as Dictionary).get(pair[0], ""))
		if not value.strip_edges().is_empty():
			result[pair[1]] = value.strip_edges()
	return result

## True when `config` holds a well-formed, non-test app ID AND banner unit ID: what a release
## export needs (the app ID goes to the manifest, the banner unit ID into the build).
static func has_release_ids(config: Dictionary) -> bool:
	var app_id := String(config.get(KEY_APP_ID, ""))
	return _matches(APP_ID_PATTERN, app_id) and not is_test_id(app_id) and has_release_banner_id(config)

## True when `config` holds a well-formed, non-test banner unit ID: what a running release
## build needs (its app ID is already in the manifest).
static func has_release_banner_id(config: Dictionary) -> bool:
	var banner_id := String(config.get(KEY_BANNER_ID, ""))
	return _matches(AD_UNIT_ID_PATTERN, banner_id) and not is_test_id(banner_id)

## True for any of Google's public test IDs.
static func is_test_id(id: String) -> bool:
	return id.begins_with(TEST_PUBLISHER)

## IDs this build must use. Debug: always the test IDs. Release: the real banner unit ID from
## `config` when it is valid, otherwise no IDs at all (ads off). Returns
## {"app_id", "banner_unit_id", "source"}; a release "app_id" may be empty because the running
## app reads its app ID from the manifest.
static func resolve(is_debug: bool, config: Dictionary) -> Dictionary:
	if is_debug:
		return {KEY_APP_ID: TEST_APP_ID, KEY_BANNER_ID: TEST_BANNER_UNIT_ID, "source": SOURCE_TEST}
	if has_release_banner_id(config):
		return {KEY_APP_ID: String(config.get(KEY_APP_ID, "")), KEY_BANNER_ID: config[KEY_BANNER_ID], "source": SOURCE_RELEASE}
	return {KEY_APP_ID: "", KEY_BANNER_ID: "", "source": SOURCE_NONE}

## Configuration of the running build: the runtime file the export plugin packed, otherwise
## (desktop/editor runs) the local file. Only release builds use its IDs (see resolve()).
static func load_runtime_config() -> Dictionary:
	if FileAccess.file_exists(RUNTIME_CONFIG_PATH):
		return load_config(RUNTIME_CONFIG_PATH)
	return load_config(LOCAL_CONFIG_PATH)

## Safe log text for a resolved ID set: names the source only, never an ID.
static func describe(ids: Dictionary) -> String:
	match String(ids.get("source", SOURCE_NONE)):
		SOURCE_TEST:
			return "AdMob: using Google test IDs"
		SOURCE_RELEASE:
			return "AdMob: using release IDs from the build configuration"
		_:
			return "AdMob: no release IDs configured, ads disabled"

## Runtime file contents the export plugin packs into a build. Release builds get only the banner
## unit ID (the app ID goes to the manifest); debug builds only the debug consent settings,
## never an ID.
static func build_runtime_config_text(config: Dictionary, is_debug: bool) -> String:
	var runtime := ConfigFile.new()
	if is_debug:
		runtime.set_value(SECTION_DEBUG, KEY_CONSENT_GEOGRAPHY, String(config.get(KEY_CONSENT_GEOGRAPHY, "disabled")))
		runtime.set_value(SECTION_DEBUG, KEY_TEST_DEVICE_HASHES, PackedStringArray(config.get(KEY_TEST_DEVICE_HASHES, PackedStringArray())))
	else:
		runtime.set_value(SECTION_ANDROID, KEY_BANNER_ID, String(config.get(KEY_BANNER_ID, "")))
	return runtime.encode_to_text()

## Regular-expression match helper.
static func _matches(pattern: String, text: String) -> bool:
	var regex := RegEx.new()
	regex.compile(pattern)
	return regex.search(text) != null
