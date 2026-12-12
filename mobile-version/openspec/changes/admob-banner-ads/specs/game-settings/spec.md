## ADDED Requirements

### Requirement: Players can change their ad consent
When Google's User Messaging Platform requires a privacy options entry point, Settings SHALL show a
"Privacy options" / "Opciones de privacidad" button that opens Google's privacy options form; after
the form closes the game SHALL apply the new choice (load or remove the banner).

#### Scenario: Privacy options required
- **WHEN** UMP reports that privacy options are required
- **THEN** Settings shows the Privacy options button

#### Scenario: Privacy options not required
- **WHEN** UMP does not require privacy options (or there is no AdMob plugin)
- **THEN** Settings does not show the button

#### Scenario: Consent withdrawn
- **WHEN** the player withdraws consent in the privacy options form
- **THEN** the banner is removed and the ad slot collapses
