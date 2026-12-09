## ADDED Requirements

### Requirement: Tap-to-walk passes through the entrance
A walk started by a map tap SHALL pass over the green entrance without stopping when the tapped cell lies beyond it, and SHALL end on the entrance when the entrance is the tapped cell.

#### Scenario: Target beyond the entrance
- **WHEN** the only path to the tapped cell crosses the entrance
- **THEN** the hero walks over the entrance and arrives on the tapped cell

#### Scenario: Entrance is the target
- **WHEN** the player taps the entrance
- **THEN** the walk ends on it and Retreat is enabled

### Requirement: Fleeing explains how to fight again
After a successful flee the exploration feedback line SHALL say "You fled. Tap your square to fight again." ("Huiste. Tocá tu casillero para volver a pelear."), and a tap on the player's own cell holding a living monster SHALL start that fight again.

#### Scenario: Re-engage after fleeing
- **WHEN** the player flees and then taps their own cell
- **THEN** the encounter with the same monster opens
