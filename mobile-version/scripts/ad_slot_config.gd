extends RefCounted
## Reserved ad banner slot configuration.
##
## The slot is the layout reservation the AdMob banner (DNG-22, scripts/ad_banner.gd) is drawn
## over. AdBanner collapses it (`enabled = false`) at start-up and opens it only once a banner
## has loaded, with `height` set from the banner's real height (anchored adaptive banners are
## 50-90 dp). So it stays collapsed on desktop, in the editor and in tests, without consent,
## after a failed load or offline.

## Master switch. When false the slot takes no space on any screen.
static var enabled: bool = true

## Height used until a banner reports its own (and when it reports an invalid one).
const DEFAULT_HEIGHT := 60

## Banner height in logical pixels (~dp at the 390-wide viewport). 50 = standard banner.
static var height: int = DEFAULT_HEIGHT

## Non-interactive spacing between the slot and the nearest control (AdMob placement policy).
const GAP := 12

## Screens where a banner is allowed. Gameplay screens (exploration, combat) are excluded
## because AdMob discourages banners next to controls that are tapped continuously.
const SCREEN_MENU := "menu"
const SCREEN_HUB := "hub"
const SCREEN_SETTINGS := "settings"
const SCREEN_LEVEL_UP := "level_up"
const SCREEN_EXPLORE := "explore"
const SCREEN_ENCOUNTER := "encounter"
const ALLOWED_SCREENS := [SCREEN_MENU, SCREEN_HUB, SCREEN_SETTINGS, SCREEN_LEVEL_UP]

## True when the slot (and the banner) may show on `screen`.
static func allows(screen: String) -> bool:
	return enabled and ALLOWED_SCREENS.has(screen)

## Total vertical space reserved when the slot is visible (banner + separation gap).
static func reserved_height() -> int:
	return height + GAP
