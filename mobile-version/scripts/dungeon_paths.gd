extends RefCounted
## Shortest way back to the dungeon entrance (DNG-29).
##
## The exploration view uses it to show how far the green entrance is and how much energy the
## walk back plus Retreat needs, and to warn the player before that energy runs short.
## Only cells the player could walk right now count: cells already seen on the map, that are not
## walls (BLOCK) and do not hold a monster that is still alive (stepping there starts a fight
## instead of a plain step). The player's own cell always counts, even during an encounter.

## Returned by steps_to_entrance() when no known walkable path reaches the entrance.
const NO_PATH := -1
## Grid offsets of the four directions a player can move in (no diagonals).
const NEIGHBOUR_OFFSETS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## True when the player could step on `location` on the way back: seen on the map, not a wall
## and without a living monster.
static func is_known_walkable(location: Dictionary) -> bool:
	if location.is_empty() or not bool(location.get("visible", false)):
		return false
	if location.get("type") == DungeonGenerator.LOCATION_BLOCK:
		return false
	return not DungeonGenerator.is_monster_alive(location)

## Number of moves of the shortest known walkable path from `from_location` to the entrance,
## found with a breadth-first search over the dungeon grid. 0 when `from_location` is the
## entrance, NO_PATH when the entrance cannot be reached through known walkable cells.
static func steps_to_entrance(dungeon: Dictionary, from_location: Dictionary) -> int:
	var entrance := DungeonGenerator.get_entrance(dungeon)
	if entrance.is_empty() or from_location.is_empty():
		return NO_PATH
	var cells := _index_by_coordinates(dungeon)
	var start := Vector2i(int(from_location["column"]), int(from_location["row"]))
	var goal := Vector2i(int(entrance["column"]), int(entrance["row"]))
	var steps_to: Dictionary = {start: 0}  # cell -> moves from the start; doubles as "visited"
	var frontier: Array[Vector2i] = [start]
	var next_index := 0
	while next_index < frontier.size():
		var cell: Vector2i = frontier[next_index]
		next_index += 1
		if cell == goal:
			return int(steps_to[cell])
		for offset: Vector2i in NEIGHBOUR_OFFSETS:
			var neighbour := cell + offset
			if steps_to.has(neighbour) or not is_known_walkable(cells.get(neighbour, {})):
				continue
			steps_to[neighbour] = int(steps_to[cell]) + 1
			frontier.append(neighbour)
	return NO_PATH

## Energy needed to get out alive from `steps` moves away: every step costs
## CombatRules.ENERGY_MOVE_COST and Retreat itself costs CombatRules.ENERGY_RETREAT_COST.
## Arriving on the entrance with 0 energy already ends the run, so this is the real minimum.
static func return_energy_cost(steps: int) -> int:
	return steps * CombatRules.ENERGY_MOVE_COST + CombatRules.ENERGY_RETREAT_COST

## Every location of `dungeon` keyed by its Vector2i(column, row), for O(1) neighbour lookups.
static func _index_by_coordinates(dungeon: Dictionary) -> Dictionary:
	var cells := {}
	for location: Dictionary in dungeon.get("locations", []):
		cells[Vector2i(int(location["column"]), int(location["row"]))] = location
	return cells
