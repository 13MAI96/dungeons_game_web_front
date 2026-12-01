## MODIFIED Requirements

### Requirement: New game action menu shows five options
The new game view SHALL define five lower action options: explore dungeon, challenge dungeon, manage equipment, shop, and exit. Challenge dungeon and shop are deferred actions and SHALL be hidden until they are implemented (see "Deferred actions are clearly unavailable").

#### Scenario: English new game actions are visible
- **WHEN** the device language is not Spanish and the new game view is displayed
- **THEN** the lower action list displays "Explore Dungeon", "Progression" (the manage-equipment action), and "Exit"
- **THEN** "Challenge Dungeon" and "Shop" are displayed only when deferred actions are enabled

#### Scenario: Spanish new game actions are visible
- **WHEN** the device language is Spanish and the new game view is displayed
- **THEN** the lower action list displays "Explorar Mazmorra", "Progresión" (the manage-equipment action), and "Salir"
- **THEN** "Desafiar Mazmorra" and "Tienda" are displayed only when deferred actions are enabled

#### Scenario: Explore dungeon opens exploration view
- **WHEN** the user selects the explore-dungeon action
- **THEN** the app displays the dungeon exploration view

### Requirement: Deferred actions are clearly unavailable
The new game view SHALL hide unimplemented actions until they are ready, behind a single code flag. When the flag shows them, they SHALL be identified as unavailable without allowing interaction.

#### Scenario: Player views deferred game actions
- **WHEN** the new game view is displayed and deferred actions are hidden (the default)
- **THEN** Challenge Dungeon and Shop are not shown and take no space

#### Scenario: Deferred actions are enabled for development
- **WHEN** the deferred-actions flag is turned on and the new game view displays Challenge Dungeon and Shop
- **THEN** both actions are marked Coming Soon in the active language
- **AND** both actions are disabled
