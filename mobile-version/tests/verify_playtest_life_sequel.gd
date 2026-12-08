extends SceneTree
## Verifies the playtest-bot fix for DNG-45: the bot measures "hurt" against the maximum life
## after the death sequel (`life` minus `life_sequel_penalty`), not against the raw `life` stat.
##
## Before the fix the Strength-only playtest hit MAX_ACTIONS_PER_RUN in about a third of its runs
## at levels 6-9. Traces of those runs showed two loops of the bot (no game soft-lock):
## - Sanctuary ping-pong: life 6/10 with a sequel penalty of 4 is full life, but the bot read
##   60 % (< 70 %), walked onto the sanctuary (which cannot heal past 6) and off it, forever.
## - Rest loop: life 4/10 with a penalty of 6 at the entrance read 40 % (< 50 %), so the bot
##   pressed Rest every action; the game refused it (life and energy already full).
## Each check rebuilds one of those states on a small fixed map and requires that the bot now
## makes progress and that a whole run ends with a real outcome instead of "stuck".
## Run: godot --headless --path . -s res://tests/verify_playtest_life_sequel.gd

const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const PlaytestBot := preload("res://tools/playtest_bot.gd")
## Map helper shared with the DNG-42 regression (two characters per cell: symbol, "v" = seen).
const MapFixture := preload("res://tests/verify_dungeon_reachability.gd")
const TEST_SAVE_PATH := "user://verify_playtest_life_sequel.json"
const TEST_SETTINGS_PATH := "user://verify_playtest_life_sequel.cfg"
## Small map in the shape of the stuck runs: the sanctuary in a dead end next to the entrance,
## one level-1 Rat three steps the other way, walls below. S sanctuary, E entrance, M Rat,
## # wall, . empty; "v" = seen. From the entrance the sanctuary is closer than the Rat, so the
## old bot (wanting a sanctuary at a "60 %" life) walked S -> E -> S ... and never fought.
const SEQUEL_MAP := [
	"SvEv.v.vMv",
	"#v#v#v#v. ",
]
## Actions the bot gets to reach the Rat: three steps along the row, plus slack.
const TURNS_TO_REACH_MONSTER := 6
## Raw maximum life of the stuck Strength-only player (the build never raises Life).
const RAW_MAX_LIFE := 10
## Strength of the stuck player at level 7 (every point in Strength): Rats die in one blow, so
## the full run is short and its outcome does not depend on fight luck.
const STRONG_STRENGTH := 26
## Sequel penalties of the two traced loops: 4 (sanctuary ping-pong) and 6 (Rest loop).
const SANCTUARY_LOOP_PENALTY := 4
const REST_LOOP_PENALTY := 6
## Seed of the global random generator, so fights and treasures roll the same on every run.
const RANDOM_SEED := 45

func _init() -> void:
	await process_frame
	var checks: Array[Callable] = [
		_check_life_ratio_uses_sequel,
		_check_no_sanctuary_ping_pong,
		_check_no_blocked_rest_loop,
		_check_full_run_ends,
	]
	var passed := true
	for check: Callable in checks:
		if not await check.call():
			passed = false
			break
	_remove_test_files()
	if not passed:
		quit(1)
		return
	print("verify_playtest_life_sequel: all checks passed")
	quit(0)

## effective_life_ratio() is 100 % at the reduced maximum and 50 % at half of it.
func _check_life_ratio_uses_sequel() -> bool:
	var player := {"life": RAW_MAX_LIFE, "life_sequel_penalty": SANCTUARY_LOOP_PENALTY, "current_life": RAW_MAX_LIFE - SANCTUARY_LOOP_PENALTY}
	if not is_equal_approx(PlaytestBot.effective_life_ratio(player), 1.0):
		return _report("life 6/10 with a sequel penalty of 4 is full life (ratio 1.0), got %s" % PlaytestBot.effective_life_ratio(player))
	player["current_life"] = 3
	if not is_equal_approx(PlaytestBot.effective_life_ratio(player), 0.5):
		return _report("life 3 of an effective 6 should be a ratio of 0.5")
	return true

## Sanctuary ping-pong state: on the entrance at full (reduced) life and energy, the bot must not
## want a sanctuary, and within TURNS_TO_REACH_MONSTER turns it must walk to the Rat and fight
## it instead of bouncing between the entrance and the sanctuary.
func _check_no_sanctuary_ping_pong() -> bool:
	var setup := _start_fixture(SANCTUARY_LOOP_PENALTY)
	var main: Control = setup["main"]
	var bot = setup["bot"]
	var passed := true
	if bot._wants_sanctuary():
		passed = _report("at full reduced life (6/10, penalty 4) the bot should not want a sanctuary")
	else:
		for turn in TURNS_TO_REACH_MONSTER:
			if main.monster_encounter_view.visible:
				break
			bot._explore_turn(_new_totals())
		if not main.monster_encounter_view.visible:
			passed = _report("the bot did not reach the Rat in %d turns (stopped at %s,%s)" % [TURNS_TO_REACH_MONSTER, main.current_location.get("column"), main.current_location.get("row")])
	_end_fixture(main)
	return passed

## Rest-loop state: on the entrance at full (reduced) life 4/10 with full energy and mana, the bot
## must not choose the Rest the game refuses: its turn has to change the position.
func _check_no_blocked_rest_loop() -> bool:
	var setup := _start_fixture(REST_LOOP_PENALTY)
	var main: Control = setup["main"]
	var bot = setup["bot"]
	var passed := true
	if CombatRules.get_rest_block_reason(main.player_state) == "":
		passed = _report("the fixture should reproduce the refused Rest (life and energy full)")
	else:
		var start: Dictionary = main.current_location
		bot._explore_turn(_new_totals())
		if main.current_location == start:
			passed = _report("the bot stayed on the entrance (pressed the refused Rest) instead of exploring")
	_end_fixture(main)
	return passed

## A whole run from the entrance in the ping-pong state ends with a real outcome (the map is
## cleared), not with "stuck" at MAX_ACTIONS_PER_RUN.
func _check_full_run_ends() -> bool:
	var setup := _start_fixture(SANCTUARY_LOOP_PENALTY)
	var main: Control = setup["main"]
	var bot = setup["bot"]
	var totals := _new_totals()
	var outcome: String = await bot._play_dungeon(totals)
	var passed := true
	if outcome == "stuck":
		passed = _report("the run got stuck: %s" % totals.get("stuck_reasons", {}))
	elif outcome != "completed":
		passed = _report("the strong player should clear the small map, got %s" % outcome)
	_end_fixture(main)
	return passed

## Starts a game on SEQUEL_MAP with the stuck player's stats: Strength STRONG_STRENGTH, raw life
## RAW_MAX_LIFE reduced by `penalty`, healed to that reduced maximum, full energy and mana, on
## the entrance. Returns {"main": the main scene, "bot": a Strength-only bot driving it}.
func _start_fixture(penalty: int) -> Dictionary:
	seed(RANDOM_SEED)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = TEST_SAVE_PATH
	main.settings_path = TEST_SETTINGS_PATH
	root.add_child(main)
	main._start_new_game()
	main.start_dungeon_exploration()
	if main.tutorial_overlay.is_open():
		main.tutorial_overlay.skip()
	main.dungeon = MapFixture.map_from_rows(SEQUEL_MAP)
	main.current_location = DungeonGenerator.get_entrance(main.dungeon)
	var player: Dictionary = main.player_state
	player["life"] = RAW_MAX_LIFE
	player["life_sequel_active"] = true
	player["life_sequel_penalty"] = penalty
	player["current_life"] = RAW_MAX_LIFE - penalty
	for stat: String in ["strength", "current_strength"]:
		player[stat] = STRONG_STRENGTH
	player["current_energy"] = int(player["energy"])
	player["current_mana"] = int(player["mana"])
	var bot := PlaytestBot.new(self, "strength")
	bot.main = main
	return {"main": main, "bot": bot}

## Removes the fixture's main scene.
func _end_fixture(main: Control) -> void:
	root.remove_child(main)
	main.free()

## Counters _explore_turn() and _play_dungeon() write into, as PlaytestBot.run_playtest() builds them.
static func _new_totals() -> Dictionary:
	var totals := {"actions": 0, "fights": 0, "flee_attempts": 0, "monsters_killed": 0, "treasures": 0, "treasure_traps": 0}
	for key: String in PlaytestBot.ROUND_COUNTER_KEYS:
		totals[key] = 0
	return totals

## Deletes the save and settings files the fixtures wrote.
func _remove_test_files() -> void:
	for path: String in [TEST_SAVE_PATH, TEST_SETTINGS_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

## Pushes `message` as an error and returns false, so a check can `return _report(...)`.
static func _report(message: String) -> bool:
	push_error(message)
	return false
