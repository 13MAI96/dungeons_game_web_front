extends RefCounted
## Thin adapter over the Poing Studios AdMob plugin (v5.1.0, addons/admob) for AdBanner (DNG-22).
##
## Only loaded on Android when the native plugin is present (AdBanner.is_platform_supported()),
## so desktop runs, the editor and the headless tests never touch the plugin. AdBanner talks to
## this small interface instead of the plugin classes, which lets tests replace it with a fake:
##
##   request_consent(debug_geography, test_device_hashed_ids, on_done(error_message))
##   can_request_ads() -> bool
##   is_privacy_options_required() -> bool
##   show_privacy_options(on_done(error_message))
##   initialize(on_done())
##   load_banner(ad_unit_id, on_loaded(), on_failed(error_message))
##   banner_height_px() -> int
##   show_banner() / hide_banner() / destroy_banner()
##
## Error messages passed to the callbacks come from Google's SDKs and never contain ad IDs.

## UMP debug geography names accepted in config/admob.cfg ([debug] consent_debug_geography).
const DEBUG_GEOGRAPHIES := {
	"disabled": DebugGeography.Values.DISABLED,
	"eea": DebugGeography.Values.EEA,
	"not_eea": DebugGeography.Values.NOT_EEA,
}

var _ad_view: AdView = null

## Google's recommended start-up consent flow: update the consent information on every launch,
## then load and show the consent form when UMP says it is required (e.g. GDPR in the EEA/UK).
## `on_done` receives "" on success or the UMP error text; either way AdBanner then asks
## can_request_ads(), which also covers consent given in a previous session.
func request_consent(debug_geography: String, test_device_hashed_ids: PackedStringArray, on_done: Callable) -> void:
	var parameters := ConsentRequestParameters.new()
	parameters.tag_for_under_age_of_consent = false
	if DEBUG_GEOGRAPHIES.get(debug_geography, DebugGeography.Values.DISABLED) != DebugGeography.Values.DISABLED:
		var debug_settings := ConsentDebugSettings.new()
		debug_settings.debug_geography = DEBUG_GEOGRAPHIES[debug_geography]
		var hashes: Array[String] = []
		hashes.assign(Array(test_device_hashed_ids))
		debug_settings.test_device_hashed_ids = hashes
		parameters.consent_debug_settings = debug_settings
	UserMessagingPlatform.consent_information.update(parameters,
		func() -> void: _show_consent_form_if_required(on_done),
		func(form_error: FormError) -> void: on_done.call(_form_error_text(form_error)))

## Loads and shows the consent form only when consent is required and a form is available
## (the plugin has no loadAndShowConsentFormIfRequired(), so this is its equivalent).
func _show_consent_form_if_required(on_done: Callable) -> void:
	var consent := UserMessagingPlatform.consent_information
	if consent.get_consent_status() != ConsentInformation.ConsentStatus.REQUIRED or not consent.get_is_consent_form_available():
		on_done.call("")
		return
	UserMessagingPlatform.load_consent_form(
		func(form: ConsentForm) -> void:
			form.show(func(form_error: FormError) -> void: on_done.call(_form_error_text(form_error))),
		func(form_error: FormError) -> void: on_done.call(_form_error_text(form_error)))

## Equivalent of UMP's ConsentInformation.canRequestAds() (not exposed by the plugin): ads may be
## requested when consent was obtained (any choice, including declining personalised ads: Google
## then serves limited ads) or is not required where the user is.
func can_request_ads() -> bool:
	var status := UserMessagingPlatform.consent_information.get_consent_status()
	return status == ConsentInformation.ConsentStatus.OBTAINED or status == ConsentInformation.ConsentStatus.NOT_REQUIRED

## True when UMP requires an in-app entry point to change the consent choice (Settings button).
func is_privacy_options_required() -> bool:
	return UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() \
		== ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED

## Opens UMP's privacy options form so the player can change their consent.
func show_privacy_options(on_done: Callable) -> void:
	UserMessagingPlatform.show_privacy_options_form(
		func(form_error: FormError) -> void: on_done.call(_form_error_text(form_error)))

## Initialises the Google Mobile Ads SDK once consent allows it.
func initialize(on_done: Callable) -> void:
	var listener := OnInitializationCompleteListener.new()
	listener.on_initialization_complete = func(_status: InitializationStatus) -> void: on_done.call()
	MobileAds.initialize(listener)

## Creates a full-width anchored adaptive banner at the bottom of the safe area and loads it.
func load_banner(ad_unit_id: String, on_loaded: Callable, on_failed: Callable) -> void:
	destroy_banner()
	var ad_size := AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(AdSize.FULL_WIDTH)
	_ad_view = AdView.new(ad_unit_id, ad_size, AdPosition.BOTTOM)
	var listener := AdListener.new()
	listener.on_ad_loaded = func() -> void: on_loaded.call()
	listener.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		on_failed.call(error.message if error != null else "unknown error")
	_ad_view.ad_listener = listener
	_ad_view.load_ad(AdRequest.new())

## Height of the loaded banner in physical pixels (-1 when there is none).
func banner_height_px() -> int:
	return _ad_view.get_height_in_pixels() if _ad_view != null else -1

## Shows the native banner view (allowed screens).
func show_banner() -> void:
	if _ad_view != null:
		_ad_view.show()

## Hides the native banner view (exploration, combat).
func hide_banner() -> void:
	if _ad_view != null:
		_ad_view.hide()

## Removes the native banner view and frees it.
func destroy_banner() -> void:
	if _ad_view != null:
		_ad_view.destroy()
		_ad_view = null

## UMP error text for logs ("" when there is no error).
static func _form_error_text(form_error: FormError) -> String:
	if form_error == null:
		return ""
	return "UMP error %d: %s" % [form_error.error_code, form_error.message]
