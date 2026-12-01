extends RefCounted
## Shortest known walks over the dungeon grid: the way back to the entrance (DNG-29) and the
## walk to a tapped map cell (DNG-33).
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
	if _coordinates(entrance) == _coordinates(from_location):
		return 0
	# The way back only counts an entrance the player could walk onto (seen), unlike a tap target.
	if not is_known_walkable(entrance):
		return NO_PATH
	var path := find_walk_path(dungeon, from_location, entrance)
	return path.size() if not path.is_empty() else NO_PATH

## True when a walk started by a map tap (DNG-33) may end on `location` with its last step:
## any cell the walk could also pass through (is_known_walkable), a seen cell with a living
## monster (stepping there starts the fight, like the D-pad), or a cell not seen yet, since
## stepping into the unknown is what exploring is. Seen walls never qualify.
static func is_walk_destination(location: Dictionary) -> bool:
	if location.is_empty():
		return false
	if not bool(location.get("visible", false)):
		return true
	return location.get("type") != DungeonGenerator.LOCATION_BLOCK

## Shortest walk from `from_location` to `to_location`, found with a breadth-first search over
## the dungeon grid (orthogonal moves only). Returns the cells to step on in order, as
## Vector2i(column, row), without the start and ending with the destination; [] when the
## destination is the start or cannot be reached. Every cell before the destination must be
## known walkable (is_known_walkable); the destination itself only has to pass
## is_walk_destination(), so an unseen cell next to the known area or a monster can be tapped.
static func find_walk_path(dungeon: Dictionary, from_location: Dictionary, to_location: Dictionary) -> Array[Vector2i]:
	var no_path: Array[Vector2i] = []
	if from_location.is_empty() or not is_walk_destination(to_location):
		return no_path
	var cells := _index_by_coordinates(dungeon)
	var start := _coordinates(from_location)
	var goal := _coordinates(to_location)
	if start == goal:
		return no_path
	var came_from: Dictionary = {start: start}  # cell -> the cell it was reached from; doubles as "visited"
	var frontier: Array[Vector2i] = [start]
	var next_index := 0
	while next_index < frontier.size():
		var cell: Vector2i = frontier[next_index]
		next_index += 1
		for offset: Vector2i in NEIGHBOUR_OFFSETS:
			var neighbour := cell + offset
			if came_from.has(neighbour):
				continue
			if neighbour == goal:
				came_from[neighbour] = cell
				return _rebuild_path(came_from, start, goal)
			if not is_known_walkable(cells.get(neighbour, {})):
				continue
			came_from[neighbour] = cell
			frontier.append(neighbour)
	return no_path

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

## Grid coordinates Vector2i(column, row) of `location`.
static func _coordinates(location: Dictionary) -> Vector2i:
	return Vector2i(int(location["column"]), int(location["row"]))

## The cells from just after `start` to `goal`, read backwards through the `came_from` links of
## find_walk_path() and returned in walking order.
static func _rebuild_path(came_from: Dictionary, start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var cell := goal
	while cell != start:
		path.push_front(cell)
		cell = came_from[cell]
	return path
