extends Node
## Bottom banner ad with Google UMP consent (DNG-22).
##
## Flow on Android with the Poing Studios AdMob plugin:
##   1. start(): pick the IDs (AdMobIds: test IDs in debug builds, real IDs in release builds,
##      no ads when a release build has none), then run the UMP consent flow.
##   2. Consent finished: ads are requested only when UMP allows it (can_request_ads()).
##   3. The SDK is initialised once and an anchored adaptive banner is loaded.
##   4. Loaded: AdSlotConfig.height becomes the banner's real height (logical pixels) and the
##      slot opens; the banner is shown only on screens AdSlotConfig allows (menu, hub, settings,
##      level up) and hidden during exploration and combat (set_screen()).
## The slot stays collapsed (AdSlotConfig.enabled = false) whenever there is no banner to show:
## non-Android platforms (desktop, editor, headless tests), missing plugin, no release IDs,
## consent not given, failed load or offline. A failed load is retried later with a growing delay.
##
## All plugin calls go through `backend` (scripts/admob_backend.gd on Android); tests pass a fake.

## Emitted when the slot opens, collapses or changes height: the UI must re-apply its insets.
signal slot_changed
## Emitted when UMP starts or stops requiring the "Privacy options" entry in Settings.
signal privacy_options_changed(required: bool)

const AdSlotConfig := preload("res://scripts/ad_slot_config.gd")
const AdMobIds := preload("res://scripts/admob_ids.gd")
## Adapter over the plugin; loaded by path only when the plugin is present (never in tests).
const BACKEND_SCRIPT := "res://scripts/admob_backend.gd"
## Engine singleton registered by the plugin's Android library.
const PLUGIN_SINGLETON := "PoingGodotAdMob"
## Seconds before retrying a failed load, by number of consecutive failures (the last repeats).
const RETRY_DELAYS: Array[float] = [30.0, 60.0, 120.0, 300.0]

## OFF: no ads on this build/platform. CONSENT: consent flow running. BLOCKED: consent does not
## allow ads. LOADING / LOADED / FAILED: banner request state.
enum State { OFF, CONSENT, BLOCKED, LOADING, LOADED, FAILED }

var state: State = State.OFF
## Plugin adapter (see admob_backend.gd for the interface); null when ads are off.
var backend: Object = null
## IDs resolved for this build ({"app_id", "banner_unit_id", "source"}); never logged.
var ids: Dictionary = {}
## True while UMP requires a "Privacy options" entry point in Settings.
var privacy_options_required := false
## Consecutive failed loads; picks the retry delay and resets on success.
var failed_loads := 0

var _screen: String = AdSlotConfig.SCREEN_MENU
var _sdk_initialized := false
var _retry_timer: Timer

## True on Android builds that include the native AdMob plugin.
static func is_platform_supported() -> bool:
	return OS.get_name() == "Android" and Engine.has_singleton(PLUGIN_SINGLETON)

## Converts a banner height in physical pixels to the game's logical pixels (canvas_items
## stretch), rounding up so the slot never cuts the banner. Returns 0 for invalid sizes.
static func pixels_to_logical(height_px: int, viewport_height: float, window_height: float) -> int:
	if height_px <= 0 or viewport_height <= 0.0 or window_height <= 0.0:
		return 0
	return int(ceil(float(height_px) * viewport_height / window_height))

## Creates the retry timer.
func _ready() -> void:
	_retry_timer = Timer.new()
	_retry_timer.name = "RetryTimer"
	_retry_timer.one_shot = true
	_retry_timer.timeout.connect(_on_retry_timeout)
	add_child(_retry_timer)

## Frees the native banner when the game closes.
func _exit_tree() -> void:
	if backend != null:
		backend.destroy_banner()

## Starts ads. Without arguments it uses the real plugin (Android only), the build type and the
## packed runtime configuration; tests pass a fake backend, a build type and a configuration.
## Always collapses the slot first: it opens only once a banner has loaded.
func start(p_backend: Object = null, is_debug: bool = OS.is_debug_build(), config: Dictionary = {}) -> void:
	_reset()
	_collapse_slot()
	if p_backend == null and is_platform_supported():
		p_backend = load(BACKEND_SCRIPT).new()
	backend = p_backend
	if backend == null:
		state = State.OFF
		return
	var settings := config if not config.is_empty() else AdMobIds.load_runtime_config()
	ids = AdMobIds.resolve(is_debug, settings)
	print(AdMobIds.describe(ids))
	if String(ids.get(AdMobIds.KEY_BANNER_ID, "")).is_empty():
		state = State.OFF
		backend = null
		return
	state = State.CONSENT
	# The consent test region is a debug-only tool; release builds always use the real region.
	var geography := String(settings.get(AdMobIds.KEY_CONSENT_GEOGRAPHY, "disabled")) if is_debug else "disabled"
	var hashes: PackedStringArray = settings.get(AdMobIds.KEY_TEST_DEVICE_HASHES, PackedStringArray()) if is_debug else PackedStringArray()
	backend.request_consent(geography, hashes, _on_consent_finished)

## Forgets any previous start(): removes its banner and stops its retry, so start() can run again.
func _reset() -> void:
	if backend != null:
		backend.destroy_banner()
	backend = null
	if is_instance_valid(_retry_timer):
		_retry_timer.stop()
	state = State.OFF
	ids = {}
	failed_loads = 0
	_sdk_initialized = false

## Tells the banner which screen is showing: visible on allowed screens, hidden elsewhere.
func set_screen(screen: String) -> void:
	_screen = screen
	_update_banner_visibility()

## True when the native banner should be on screen now.
func is_banner_showing() -> bool:
	return state == State.LOADED and AdSlotConfig.allows(_screen)

## Opens UMP's privacy options form (Settings → Privacy options).
func open_privacy_options() -> void:
	if backend != null and privacy_options_required:
		backend.show_privacy_options(_on_privacy_options_closed)

## Consent flow finished (or failed): update the Settings entry and apply the consent.
func _on_consent_finished(error_message: String) -> void:
	if not error_message.is_empty():
		print("AdMob: consent information not updated (%s); using the stored consent" % error_message)
	_refresh_privacy_options()
	_apply_consent()

## The player closed the privacy options form: their choice may have changed.
func _on_privacy_options_closed(error_message: String) -> void:
	if not error_message.is_empty():
		print("AdMob: privacy options form error (%s)" % error_message)
	_refresh_privacy_options()
	_apply_consent()

## Loads the banner when consent allows ads; otherwise removes it and collapses the slot.
func _apply_consent() -> void:
	if backend == null:
		return
	if not backend.can_request_ads():
		print("AdMob: consent does not allow ads; banner off")
		state = State.BLOCKED
		_retry_timer.stop()
		backend.destroy_banner()
		_collapse_slot()
		return
	if state == State.LOADING or state == State.LOADED:
		return
	if _sdk_initialized:
		_load_banner()
		return
	state = State.LOADING
	backend.initialize(_on_sdk_initialized)

## SDK ready: request the first banner.
func _on_sdk_initialized() -> void:
	_sdk_initialized = true
	_load_banner()

## Requests a banner with this build's ad unit.
func _load_banner() -> void:
	state = State.LOADING
	backend.load_banner(String(ids[AdMobIds.KEY_BANNER_ID]), _on_banner_loaded, _on_banner_failed)

## Banner loaded: size the slot from the banner's real height and open it.
func _on_banner_loaded() -> void:
	if state != State.LOADING:
		return  # Consent was withdrawn while the request was in flight.
	state = State.LOADED
	failed_loads = 0
	var height := pixels_to_logical(backend.banner_height_px(), _viewport_height(), _window_height())
	AdSlotConfig.height = height if height > 0 else AdSlotConfig.DEFAULT_HEIGHT
	AdSlotConfig.enabled = true
	_update_banner_visibility()
	slot_changed.emit()

## Height of the game's logical canvas (what the layout uses).
func _viewport_height() -> float:
	return get_viewport().get_visible_rect().size.y if is_inside_tree() else 0.0

## Height of the window in physical pixels; without a real window (headless) the canvas height,
## i.e. one logical pixel per physical pixel.
func _window_height() -> float:
	var window_height := float(DisplayServer.window_get_size().y)
	return window_height if window_height > 0.0 else _viewport_height()

## Banner failed (no fill, offline...): collapse the slot and retry later.
func _on_banner_failed(error_message: String) -> void:
	if state != State.LOADING:
		return  # A stale answer for a banner that was already removed.
	print("AdMob: banner failed to load (%s)" % error_message)
	state = State.FAILED
	backend.destroy_banner()
	_collapse_slot()
	var delay: float = RETRY_DELAYS[mini(failed_loads, RETRY_DELAYS.size() - 1)]
	failed_loads += 1
	if is_instance_valid(_retry_timer) and _retry_timer.is_inside_tree():
		_retry_timer.start(delay)

## Retry timer: try again if ads are still allowed.
func _on_retry_timeout() -> void:
	if state == State.FAILED:
		_apply_consent()

## Shows or hides the native banner for the current screen.
func _update_banner_visibility() -> void:
	if backend == null or state != State.LOADED:
		return
	if AdSlotConfig.allows(_screen):
		backend.show_banner()
	else:
		backend.hide_banner()

## Reads whether UMP requires the privacy options entry and reports changes.
func _refresh_privacy_options() -> void:
	var required: bool = backend != null and backend.is_privacy_options_required()
	if required != privacy_options_required:
		privacy_options_required = required
		privacy_options_changed.emit(required)

## Collapses the slot (no space reserved on any screen) and tells the UI when it changed.
func _collapse_slot() -> void:
	if not AdSlotConfig.enabled:
		return
	AdSlotConfig.enabled = false
	slot_changed.emit()
