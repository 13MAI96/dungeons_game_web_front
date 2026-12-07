extends SceneTree
## Verifies the dungeon-reachability change (DNG-42):
## - Every generated dungeon lets the player reach every monster, treasure (QUEST) and sanctuary
##   from the entrance through non-wall cells (walls = BLOCK; monsters, treasures and the
##   sanctuary can be walked through once dealt with, so they count as open cells here).
##   Checked over player levels 1-15 x SEEDS_PER_LEVEL seeds.
## - Generation stays deterministic: the same seed builds the same layout.
## - Regression (the 2026-12-02 tank playtest, seed 1, run stuck as no_path@L1): on that exact
##   map and position the playtest bot walks home through the monster it fled from instead of
##   reporting `no_path`. The map itself was fine; the bot's path search was the bug.
## Run: godot --headless --path . -s res://tests/verify_dungeon_reachability.gd

const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const PlaytestBot := preload("res://tools/playtest_bot.gd")
const TEST_SAVE_PATH := "user://verify_dungeon_reachability.json"
const TEST_SETTINGS_PATH := "user://verify_dungeon_reachability.cfg"
## The level-1 map of the 2026-12-02 tank playtest (seed 1) where the bot reported no_path, as the
## bot left it: E entrance, M living monster, m defeated monster, T treasure, S sanctuary,
## # wall, . empty, @ the player (an empty cell). Lower case v = seen by the player. The player
## had fled from the monster at (5,2) and stepped past it to (5,3): walls and living monsters
## surround it, and the way home is through the monster it fled from.
const NO_PATH_MAP := [
	". M .v.vEv",
	"T . .vmvMv",
	"M . Mv#v@v",
	". . . .vMv",
	". . S . . ",
]
## Energy the bot had left in that run (low enough to head home: 5 <= 2 steps + 4).
const NO_PATH_ENERGY := 5
## Lowest and highest player level whose dungeons are generated (map sizes change at 10 and
## grow to 15 x 15 at level 15).
const FIRST_LEVEL := 1
const LAST_LEVEL := 15
## Seeds generated per player level.
const SEEDS_PER_LEVEL := 300
## Location types the player must be able to reach from the entrance.
const OBJECTIVE_TYPES := [DungeonGenerator.LOCATION_MONSTER, DungeonGenerator.LOCATION_QUEST, DungeonGenerator.LOCATION_SANCTUARY]

func _init() -> void:
	var checks: Array[Callable] = [
		_check_every_objective_reachable,
		_check_generation_is_deterministic,
	]
	for check: Callable in checks:
		if not check.call():
			quit(1)
			return
	if not await _check_bot_walks_home_through_monster():
		quit(1)
		return
	print("verify_dungeon_reachability: all checks passed")
	quit(0)

## Generates LEVELS x SEEDS_PER_LEVEL dungeons and fails when any objective is walled off.
func _check_every_objective_reachable() -> bool:
	var bad_maps := 0
	var first_failure := ""
	for level in range(FIRST_LEVEL, LAST_LEVEL + 1):
		for seed_value in SEEDS_PER_LEVEL:
			var dungeon := _generate(level, seed_value)
			var unreachable := unreachable_objectives(dungeon)
			if unreachable.is_empty():
				continue
			bad_maps += 1
			if first_failure == "":
				first_failure = "level %d seed %d: %s unreachable\n%s" % [level, seed_value, str(unreachable), render(dungeon)]
	if bad_maps > 0:
		push_error("%d of %d generated dungeons have an unreachable objective; first: %s" % [bad_maps, (LAST_LEVEL - FIRST_LEVEL + 1) * SEEDS_PER_LEVEL, first_failure])
		return false
	return true

## Same seed and level twice must build identical locations (type and coordinates).
func _check_generation_is_deterministic() -> bool:
	for level: int in [1, 5, 12]:
		for seed_value in [0, 1, 42, 999]:
			if render(_generate(level, seed_value)) != render(_generate(level, seed_value)):
				push_error("generation is not deterministic at level %d seed %d" % [level, seed_value])
				return false
	return true

## Regression for the DNG-42 playtest stop: on NO_PATH_MAP the bot must not give up. The plain
## home search (living monsters block) finds nothing, as in the failing run; the turn must still
## step up onto the monster it fled from (starting a fight) instead of reporting no_path.
func _check_bot_walks_home_through_monster() -> bool:
	await process_frame
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	root.add_child(main)
	main._start_new_game()
	main.start_dungeon_exploration()
	if main.tutorial_overlay.is_open():
		main.tutorial_overlay.skip()
	main.dungeon = map_from_rows(NO_PATH_MAP)
	main.current_location = DungeonGenerator.get_location(main.dungeon, 5, 3)
	main.player_state["current_energy"] = NO_PATH_ENERGY
	main.player_state["current_life"] = int(main.player_state["life"])
	var bot := PlaytestBot.new(self, "tank")
	bot.main = main
	var passed := true
	if unreachable_objectives(main.dungeon).size() > 0:
		passed = _report("the DNG-42 map should be fully reachable through non-wall cells")
	elif bot._step_toward(bot._home_predicate()) != "":
		passed = _report("the fixture should reproduce the failing state (no monster-free way home)")
	elif not bot._explore_turn({"treasures": 0, "treasure_traps": 0}):
		passed = _report("the bot reported no_path although the way home crosses a monster")
	elif main.current_location != DungeonGenerator.get_location(main.dungeon, 5, 2) or not main.monster_encounter_view.visible:
		passed = _report("the bot should step up onto the monster at (5,2) and fight it")
	root.remove_child(main)
	main.free()
	for path: String in [TEST_SAVE_PATH, TEST_SETTINGS_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return passed

## Pushes `message` as an error and returns false, so a check can `return _report(...)`.
static func _report(message: String) -> bool:
	push_error(message)
	return false

## Builds a dungeon from rows of two-character cells (symbol, then "v" when seen), as in
## NO_PATH_MAP. Monsters are level-1 Rats; "m" is a defeated one. The entrance and every cell
## marked "@" or "m" also count as visited.
static func map_from_rows(rows: Array) -> Dictionary:
	var types := {"E": DungeonGenerator.LOCATION_ENTRANCE, "M": DungeonGenerator.LOCATION_MONSTER, "m": DungeonGenerator.LOCATION_MONSTER, "T": DungeonGenerator.LOCATION_QUEST, "S": DungeonGenerator.LOCATION_SANCTUARY, "#": DungeonGenerator.LOCATION_BLOCK, ".": DungeonGenerator.LOCATION_EMPTY, "@": DungeonGenerator.LOCATION_EMPTY}
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var rat: Dictionary = DungeonGenerator.get_monster_templates()[0]
	var locations: Array = []
	for row in rows.size():
		var line: String = rows[row]
		for column in line.length() / 2:
			var symbol := line[column * 2]
			var location := DungeonGenerator._create_location(column + 1, row + 1)
			location["type"] = types[symbol]
			location["content"] = {}
			location["visible"] = line[column * 2 + 1] == "v"
			location["visited"] = symbol in ["E", "@", "m"]
			if location["type"] == DungeonGenerator.LOCATION_MONSTER:
				location["content"] = DungeonGenerator.create_monster_from_template_for_level(rat, rng, 1)
				if symbol == "m":
					location["content"]["current_life"] = 0
			locations.append(location)
	return {
		"_id": null, "number_of_columns": String(rows[0]).length() / 2, "number_of_rows": rows.size(),
		"locations": locations, "q_locations": locations.size(), "total_monsters": 0,
		"defeated_monsters": 0, "completed": false,
	}

## A dungeon for `level` built from a RandomNumberGenerator seeded with `seed_value`.
static func _generate(level: int, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return DungeonGenerator.create_dungeon(1, rng, level)

## Coordinates (Vector2i(column, row)) of every monster, treasure or sanctuary that a breadth-first
## search from the entrance over non-BLOCK cells does not reach. Empty when all are reachable.
static func unreachable_objectives(dungeon: Dictionary) -> Array[Vector2i]:
	var open_cells := {}
	for location: Dictionary in dungeon["locations"]:
		if location["type"] != DungeonGenerator.LOCATION_BLOCK:
			open_cells[Vector2i(int(location["column"]), int(location["row"]))] = location
	var entrance := DungeonGenerator.get_entrance(dungeon)
	var start := Vector2i(int(entrance["column"]), int(entrance["row"]))
	var reached := {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var neighbour := cell + offset
			if open_cells.has(neighbour) and not reached.has(neighbour):
				reached[neighbour] = true
				frontier.append(neighbour)
	var unreachable: Array[Vector2i] = []
	for cell: Vector2i in open_cells:
		if open_cells[cell]["type"] in OBJECTIVE_TYPES and not reached.has(cell):
			unreachable.append(cell)
	return unreachable

## The dungeon as text, one line per row: E entrance, M monster, T treasure, S sanctuary,
## # wall, . empty. Used in failure messages and to compare layouts.
static func render(dungeon: Dictionary) -> String:
	var symbols := {"ENTRANCE": "E", "MONSTER": "M", "QUEST": "T", "SANCTUARY": "S", "BLOCK": "#", "EMPTY": "."}
	var lines: PackedStringArray = []
	for row in range(1, int(dungeon["number_of_rows"]) + 1):
		var line := ""
		for column in range(1, int(dungeon["number_of_columns"]) + 1):
			line += String(symbols.get(DungeonGenerator.get_location(dungeon, column, row)["type"], "?"))
		lines.append(line)
	return "\n".join(lines)
