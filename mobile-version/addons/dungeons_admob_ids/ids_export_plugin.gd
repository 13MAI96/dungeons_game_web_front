@tool
extends EditorExportPlugin
## Puts the right AdMob IDs into an Android export without ever storing real IDs in tracked
## files (DNG-22).
##
## - Debug export: forces Google's test app ID into the manifest and packs only the debug consent
##   settings (UMP test geography) as res://config/admob_runtime.cfg. The game uses the test
##   banner unit in debug builds whatever the configuration says (AdMobIds.resolve()).
## - Release export: reads the real app and banner unit IDs from the untracked config/admob.cfg,
##   overridden by the DUNGEONS_ADMOB_ANDROID_* environment variables (CI secrets). The app ID
##   goes to the manifest (through the Poing plugin's `admob/general/android/app_id` project
##   setting, changed in memory only and restored in _export_end, so project.godot keeps the
##   test ID); the banner unit ID is packed into the build. Without valid real IDs the export
##   still succeeds with the test app ID and an empty banner unit: the release game shows no ads.
##
## IDs are never printed; logs only name their source (AdMobIds.describe()).

const AdMobIds := preload("res://scripts/admob_ids.gd")
## Project setting the Poing Studios plugin reads when it writes the manifest's APPLICATION_ID.
const APP_ID_SETTING := "admob/general/android/app_id"

## Setting value before this export changed it; restored in _export_end().
var _saved_app_id: Variant = null
var _app_id_overridden := false

## Name shown by Godot for this export plugin.
func _get_name() -> String:
	return "DungeonsAdMobIds"

## Only Android exports carry AdMob IDs.
func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid

## Chooses the IDs for this export and applies them (see the class comment).
func _export_begin(features: PackedStringArray, is_debug: bool, _path: String, _flags: int) -> void:
	if not features.has("android"):
		return
	var config := AdMobIds.apply_environment(AdMobIds.load_config(AdMobIds.LOCAL_CONFIG_PATH))
	var app_id := AdMobIds.TEST_APP_ID
	if is_debug:
		print("AdMob export: debug build, Google test IDs")
	elif AdMobIds.has_release_ids(config):
		app_id = String(config[AdMobIds.KEY_APP_ID])
		print("AdMob export: release build, real IDs from config/admob.cfg or the environment")
	else:
		config[AdMobIds.KEY_BANNER_ID] = ""
		push_warning("AdMob export: release build WITHOUT real AdMob IDs (config/admob.cfg missing or invalid, no DUNGEONS_ADMOB_ANDROID_* variables): the game will show no ads.")
	_override_app_id(app_id)
	var runtime_text := AdMobIds.build_runtime_config_text(config, is_debug)
	add_file(AdMobIds.RUNTIME_CONFIG_PATH, runtime_text.to_utf8_buffer(), false)

## Restores the app ID project setting so the real ID never stays in memory to be saved.
func _export_end() -> void:
	if _app_id_overridden:
		ProjectSettings.set_setting(APP_ID_SETTING, _saved_app_id)
		_app_id_overridden = false
		_saved_app_id = null

## Sets the manifest app ID for this export only, remembering the previous value.
func _override_app_id(app_id: String) -> void:
	if not _app_id_overridden:
		_saved_app_id = ProjectSettings.get_setting(APP_ID_SETTING, AdMobIds.TEST_APP_ID)
		_app_id_overridden = true
	ProjectSettings.set_setting(APP_ID_SETTING, app_id)
