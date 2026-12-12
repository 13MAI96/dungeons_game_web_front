## ADDED Requirements

### Requirement: The ad slot shows an AdMob banner after consent
On Android the game SHALL request a bottom anchored adaptive AdMob banner only after Google's User
Messaging Platform allows ad requests, SHALL size the ad slot from the loaded banner's real height
and SHALL show the banner only on the screens where the slot is allowed. Debug builds SHALL use
Google's test ad IDs; release builds SHALL use real IDs supplied at build time from outside the
repository and SHALL show no ads when none are supplied.

#### Scenario: Consent allows ads
- **WHEN** the consent flow finishes and ads may be requested
- **THEN** a banner is requested and, once loaded, the slot opens with the banner's height on the main menu, hub, settings and level up

#### Scenario: Gameplay screen with a loaded banner
- **WHEN** dungeon exploration or a monster encounter is shown while a banner is loaded
- **THEN** the banner is hidden and the screen uses the full safe area

#### Scenario: No banner
- **WHEN** the platform has no AdMob plugin (desktop, editor, tests), consent does not allow ads, the banner fails to load or the device is offline
- **THEN** the slot takes no space on any screen

#### Scenario: Debug build
- **WHEN** a debug build requests a banner
- **THEN** it uses Google's test banner unit, even when real IDs are configured

#### Scenario: Release build without real IDs
- **WHEN** a release build has no valid real AdMob IDs
- **THEN** no consent form is shown, no ad is requested and the slot takes no space
