extends RefCounted
## Automated player for balance measurement, driving the real main scene through its methods.
##
## Plays like a sensible player: spends points, explores with path-finding toward the nearest
## unexplored cell or living monster, collects treasure, rests when hurt, flees when weak, and
## walks back to retreat before energy runs out. "Hurt" is measured against the maximum life
## after the death sequel (DNG-45, see effective_life_ratio()). Sanctuaries fully restore life,
## energy and mana on every visit (2026-12-07), so the bot walks back to a known one when it is hurt or tired,
## and prefers it to retreating when it can reach it with the energy left. In a fight it picks, every round, the unlocked
## attack that needs the least expected energy to finish that monster (DNG-25, see
## choose_attack()). Overlay timers are skipped so runs are fast.
## Used by tools/playtest.gd (command line) and tests/verify_balance.gd.

const CombatRules := preload("res://scripts/combat_rules.gd")
const DungeonGenerator := preload("res://scripts/dungeon_generator.gd")
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const MAX_ACTIONS_PER_RUN := 3000
## Per-round counters the bot records from the fight log (DNG-27). They only observe the fight;
## the bot's decisions do not depend on them. "both_blocked" is a round where the player's
## attack and the monster's reply were both blocked by armour (no damage either way).
## "armor_refunds" counts the rounds in which an armour block gave energy back (DNG-37).
const ROUND_COUNTER_KEYS := ["rounds", "player_blocked", "monster_blocked", "both_blocked", "armor_refunds"]
## Stat order the bot spends level-up points in, per allocation strategy (cycled from the start
## on every Level Up visit). "default" is the original sensible player and is what
## tests/verify_balance.gd measures; the others exist to compare builds over the same seeds.
## "armored" is the tank order with Strength in place of the second Life point: an Armor-heavy
## build that can still finish fights (added for DNG-27 to measure what an Armor point is worth).
const ALLOCATION_ORDERS := {
	"default": ["strength", "life", "energy", "strength", "armor", "life", "speed", "energy"],
	"strength": ["strength"],
	"balanced": ["life", "strength", "energy", "armor", "speed", "mana"],
	"tank": ["life", "armor", "life", "armor", "energy"],
	"armored": ["life", "armor", "strength", "armor", "energy"],
}

## Mana the bot keeps for two Rests: an attack that costs mana is only used when the mana left
## afterwards still pays for two Rests (Rest is the bot's only way to heal away from a sanctuary).
## Measured (docs/attack-selection-2026-12-02.md): keeping only one Rest made the Mage bot spend
## its healing on Arcane Spark and dropped level-10+ completion by 7 to 17 points.
const RESTS_KEPT_IN_RESERVE := 2
const MANA_RESERVE := CombatRules.REST_MANA_COST * RESTS_KEPT_IN_RESERVE

var tree: SceneTree
var main: Control
var rng := RandomNumberGenerator.new()
## Key of ALLOCATION_ORDERS the bot uses when spending points.
var allocation_strategy := "default"
## Class id the bot picks at the class level (DNG-56: compare one class at a time, e.g. to
## measure its level-10 passive); "" picks a random class, as before.
var forced_class := ""

## `strategy` picks the point allocation (see ALLOCATION_ORDERS); unknown names fall back to default.
func _init(scene_tree: SceneTree, strategy: String = "default") -> void:
	tree = scene_tree
	allocation_strategy = strategy if ALLOCATION_ORDERS.has(strategy) else "default"

## Plays `runs` dungeon runs per game, for `games` independent games. Returns aggregate metrics.
func run_playtest(runs: int, games: int, random_seed: int, dir: String) -> Dictionary:
	seed(random_seed)
	rng.seed = random_seed
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var totals := {
		"runs": 0, "completed": 0, "retreated": 0, "energy_out": 0, "abandoned": 0, "died": 0,
		"game_over": 0, "stuck": 0, "levels_reached": [], "runs_to_level": {}, "monsters_killed": 0,
		"fights": 0, "flee_attempts": 0, "actions": 0,
		"rounds": 0, "player_blocked": 0, "monster_blocked": 0, "both_blocked": 0, "armor_refunds": 0,
		"treasures": 0, "treasure_traps": 0,
	}
	for game in games:
		_start_game(dir, game)
		var runs_to_level: Dictionary = {}
		for run in runs:
			if bool(main.player_state.get("save_deleted", false)) or not main.new_game_view.visible:
				totals["game_over"] += 1
				break
			_spend_points()
			var level := int(main.player_state.get("level", 1))
			if not runs_to_level.has(level):
				runs_to_level[level] = run
			var experience_before := int(main.player_state.get("current_experience", 0))
			var rounds_before := _round_counters(totals)
			main.start_dungeon_exploration()
			var outcome: String = await _play_dungeon(totals)
			totals["runs"] += 1
			totals[outcome] = int(totals.get(outcome, 0)) + 1
			var band := "L1" if level <= 1 else ("L2-4" if level <= 4 else ("L5-9" if level <= 9 else "L10+"))
			var by_band: Dictionary = totals.get("by_level", {})
			var stats: Dictionary = by_band.get(band, {"runs": 0})
			stats["runs"] = int(stats["runs"]) + 1
			stats[outcome] = int(stats.get(outcome, 0)) + 1
			# Experience the run committed to the permanent total (0 when it was lost).
			stats["xp"] = int(stats.get("xp", 0)) + int(main.player_state.get("current_experience", 0)) - experience_before
			# Fight rounds of this run, added to the band so blocked rounds can be read per band.
			for key: String in ROUND_COUNTER_KEYS:
				stats[key] = int(stats.get(key, 0)) + int(totals[key]) - int(rounds_before[key])
			by_band[band] = stats
			totals["by_level"] = by_band
		_spend_points()
		totals["levels_reached"].append(int(main.player_state.get("level", 1)))
		for level: int in runs_to_level:
			var key := str(level)
			if not totals["runs_to_level"].has(key):
				totals["runs_to_level"][key] = []
			totals["runs_to_level"][key].append(runs_to_level[level])
		_end_game()
		await tree.process_frame
	var run_count := maxf(1.0, float(totals["runs"]))
	for key: String in ["completed", "retreated", "energy_out", "died", "stuck"]:
		totals["%s_rate" % key] = snappedf(float(totals[key]) / run_count, 0.001)
	# Average committed experience per run in each level band.
	for band: String in totals.get("by_level", {}):
		var band_stats: Dictionary = totals["by_level"][band]
		band_stats["xp_per_run"] = snappedf(float(band_stats.get("xp", 0)) / maxf(1.0, float(band_stats["runs"])), 0.1)
		_add_round_rates(band_stats)
	_add_round_rates(totals)
	totals["treasure_trap_rate"] = snappedf(float(totals["treasure_traps"]) / maxf(1.0, float(totals["treasures"])), 0.001)
	totals["allocation"] = allocation_strategy
	totals["class"] = forced_class if forced_class != "" else "random"
	var levels: Array = totals["levels_reached"]
	totals["avg_level"] = snappedf(float(levels.reduce(func(a, b): return a + b, 0)) / maxf(1.0, levels.size()), 0.01)
	for key: String in totals["runs_to_level"]:
		var values: Array = totals["runs_to_level"][key]
		totals["runs_to_level"][key] = snappedf(float(values.reduce(func(a, b): return a + b, 0)) / values.size(), 0.1)
	return totals

## Snapshot of the per-round counters, so one run's rounds can be added to its level band.
func _round_counters(totals: Dictionary) -> Dictionary:
	var snapshot := {}
	for key: String in ROUND_COUNTER_KEYS:
		snapshot[key] = int(totals[key])
	return snapshot

## Adds "<counter>_rate" (share of fight rounds) for every blocked-round counter in `stats`.
func _add_round_rates(stats: Dictionary) -> void:
	var rounds := maxf(1.0, float(stats.get("rounds", 0)))
	for key: String in ["player_blocked", "monster_blocked", "both_blocked"]:
		stats["%s_rate" % key] = snappedf(float(stats.get(key, 0)) / rounds, 0.001)

func _start_game(dir: String, index: int) -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate() as Control
	main.save_path = "%s/playtest_%d.json" % [dir, index]
	main.settings_path = "%s/playtest_settings.cfg" % dir
	var layout_rng := RandomNumberGenerator.new()
	layout_rng.seed = rng.randi()
	main.dungeon_rng = layout_rng
	tree.root.add_child(main)
	main._start_new_game()

func _end_game() -> void:
	tree.root.remove_child(main)
	main.free()

func _spend_points() -> void:
	CombatRules.convert_available_level_ups(main.player_state)
	var points := int(main.player_state.get("reserved_progression_points", 0))
	if points <= 0:
		return
	main._show_level_allocation_view()
	if int(main.player_state.get("level", 1)) >= 10 and String(main.player_state.get("selected_class", "")) == "":
		main._select_player_class(forced_class if forced_class != "" else _random_class_id())
	var order: Array = ALLOCATION_ORDERS[allocation_strategy]
	for i in points:
		main._stage_level_point(order[i % order.size()])
	main._confirm_level_allocation()
	if not main.new_game_view.visible:
		main._show_new_game_view()

## Id of a random class from the class data (the bot's choice when no class is forced).
func _random_class_id() -> String:
	var classes: Array = CombatRules.load_player_classes()
	return String(classes[rng.randi_range(0, classes.size() - 1)].get("id", ""))

## Settles timers the UI would wait for, so the bot never waits on real time.
func _settle() -> void:
	# The first-run tutorial opens on the first dungeon entry; skip it like a returning player.
	if main.tutorial_overlay.is_open():
		main.tutorial_overlay.skip()
	if main.damage_overlay.visible:
		main._hide_damage_overlay()
	if main.dungeon_exit_pending:
		main._finish_depleted_dungeon_exit()

func _play_dungeon(totals: Dictionary) -> String:
	for step in MAX_ACTIONS_PER_RUN:
		totals["actions"] += 1
		# Let deferred calls and freed nodes flush; the UI queues work every action.
		if step % 8 == 0:
			await tree.process_frame
		_settle()
		# The fight victory screen is an in-run summary, not a run result: press Continue and keep
		# playing (a run-safety warning from the same fight may follow and is handled below).
		if main.fight_victory_modal.visible:
			main._hide_fight_victory()
			continue
		# The run-safety warnings (turn back, low life, low energy) are in-run notices, not run
		# results: dismiss them and keep playing.
		if main.is_run_warning_visible():
			main._hide_game_result()
			continue
		if main.game_result_modal.visible:
			var title: String = main.game_result_title.text
			var message: String = main.game_result_message.text
			main._hide_game_result()
			return _classify(title, message)
		if main.monster_encounter_view.visible:
			_combat_turn(totals)
			continue
		if main.dungeon_explore_view.visible:
			if not _explore_turn(totals):
				return _stuck(totals, "no_path")
			continue
		return _stuck(totals, "no_view")
	return _stuck(totals, "action_limit")

func _stuck(totals: Dictionary, reason: String) -> String:
	var reasons: Dictionary = totals.get("stuck_reasons", {})
	var key := "%s@L%d(%dx%d,%d monsters)" % [reason, int(main.player_state.get("level", 1)), int(main.dungeon.get("number_of_columns", 0)), int(main.dungeon.get("number_of_rows", 0)), DungeonGenerator.count_total_monsters(main.dungeon)]
	reasons[key] = int(reasons.get(key, 0)) + 1
	totals["stuck_reasons"] = reasons
	# Leave the run so the game can continue.
	main.dungeon = {}
	main.current_location = {}
	main.active_monster_location = {}
	main.player_state["in_dungeon"] = false
	main.player_state["dungeon_experience"] = 0
	CombatRules.restore_status_after_alive_exit(main.player_state)
	main._show_new_game_view()
	return "stuck"

func _classify(title: String, message: String) -> String:
	# Abandoning ends like a death (DNG-54, same Defeat / Game over title): its result starts
	# with the abandon line, so it is told apart from a real death first.
	if message.begins_with(main.tr("RESULT_ABANDONED_MESSAGE")):
		return "abandoned"
	if title == main.tr("RESULT_COMPLETED_TITLE"):
		return "completed"
	if title == main.tr("RESULT_DEFEAT_TITLE") or title == main.tr("RESULT_GAME_OVER_TITLE"):
		return "died"
	# The retreat result starts with this line, then the experience summary (DNG-17).
	if message.begins_with(main.tr("RESULT_RETREATED_MESSAGE")):
		return "retreated"
	return "energy_out"

## One fight round: flees when badly hurt (see effective_life_ratio()) or when no attack can be
## paid, otherwise fights with choose_attack() and counts the round into `totals`.
func _combat_turn(totals: Dictionary) -> void:
	var player: Dictionary = main.player_state
	var life_ratio := effective_life_ratio(player)
	var monster: Dictionary = main.active_monster_location.get("content", {})
	var monster_life := int(monster.get("current_life", monster.get("life", 0)))
	var attack_id := choose_attack(player, monster)
	# Flee when badly hurt and the monster is not almost dead, or when no attack is affordable.
	if attack_id == "" or (life_ratio <= 0.3 and monster_life > 2):
		totals["flee_attempts"] += 1
		main._flee_encounter()
		return
	var alive_before := DungeonGenerator.is_monster_alive(main.active_monster_location)
	var location: Dictionary = main.active_monster_location
	totals["fights"] += 1
	var uses: Dictionary = totals.get("attack_uses", {})
	uses[attack_id] = int(uses.get(attack_id, 0)) + 1
	totals["attack_uses"] = uses
	main._fight(attack_id)
	var monster_died := alive_before and not DungeonGenerator.is_monster_alive(location)
	if monster_died:
		totals["monsters_killed"] += 1
	_count_round(totals, monster_died)

## Id of the attack the bot uses this round against `monster`, or "" when none can be paid.
## The bot plays the attack choice like a careful player who knows the odds: among the
## unlocked attacks it can pay, it takes the one that needs the least expected energy to finish
## the monster from its current life, assuming the best attack is also picked in every later
## round (see expected_energy_to_kill()). This values damage per energy, the chance to land
## (dodge and armour), criticals and overkill: when one blow is enough the surest attack wins.
## Attacks that cost mana are skipped while they would leave less than MANA_RESERVE, unless no
## other attack can be paid. Ties keep data order (Strike first).
static func choose_attack(player: Dictionary, monster: Dictionary) -> String:
	var affordable: Array[Dictionary] = []
	var without_reserve_problem: Array[Dictionary] = []
	for attack: Dictionary in CombatRules.get_unlocked_attacks(player):
		if CombatRules.get_attack_block_reason(player, attack) != "":
			continue
		affordable.append(attack)
		var mana_cost := int(attack.get("mana_cost", 0))
		if mana_cost == 0 or int(player.get("current_mana", 0)) - mana_cost >= MANA_RESERVE:
			without_reserve_problem.append(attack)
	var candidates := without_reserve_problem if not without_reserve_problem.is_empty() else affordable
	if candidates.is_empty():
		return ""
	var monster_life := maxi(1, int(monster.get("current_life", monster.get("life", 1))))
	var plan := plan_attacks(player, monster, candidates, monster_life)
	return String(candidates[int(plan["choice"][monster_life])].get("id", ""))

## Expected energy to kill `monster` from full life when the best of `attacks` is used in every
## round (one attack in the list = that attack only). See plan_attacks().
static func expected_energy_to_kill(player: Dictionary, monster: Dictionary, attacks: Array[Dictionary]) -> float:
	var life := maxi(1, int(monster.get("current_life", monster.get("life", 1))))
	return float(plan_attacks(player, monster, attacks, life)["energy"][life])

## Exact attack plan against `monster` by dynamic programming over its remaining life, from the
## d20 odds of CombatRules.get_attack_outcome_chances(). For every remaining life h (1..`life`):
##   E[h] = min over attacks of (energy cost + P(hit) E[h - damage] + P(critical) E[h - critical damage]) / P(damage)
## with E[0] = 0 (a round that does no damage is simply repeated). Returns {"energy": E as an
## Array indexed by remaining life, "choice": index in `attacks` of the best attack per life}.
## The monster's replies are not modelled: the plan minimises the energy spent on the kill.
static func plan_attacks(player: Dictionary, monster: Dictionary, attacks: Array[Dictionary], life: int) -> Dictionary:
	var strength := int(player.get("current_strength", player.get("strength", 0)))
	# Per attack, computed once: [energy, P(hit), hit damage, P(critical), critical damage].
	var profiles: Array[Array] = []
	for attack: Dictionary in attacks:
		var chances := CombatRules.get_attack_outcome_chances(player, monster, attack)
		profiles.append([
			maxf(1.0, float(attack.get("energy_cost", CombatRules.ENERGY_ATTACK_COST))),
			float(chances["hit"]), CombatRules.get_attack_damage(attack, false, strength),
			float(chances["critical"]), CombatRules.get_attack_damage(attack, true, strength),
		])
	var energy: Array[float] = [0.0]
	var choice: Array[int] = [-1]
	for remaining in range(1, life + 1):
		var best := INF
		var best_index := 0
		for index in profiles.size():
			var profile: Array = profiles[index]
			var damage_chance := float(profile[1]) + float(profile[3])
			if damage_chance <= 0.0:
				continue
			var after_hit := energy[maxi(0, remaining - int(profile[2]))]
			var after_critical := energy[maxi(0, remaining - int(profile[4]))]
			var value := (float(profile[0]) + float(profile[1]) * after_hit + float(profile[3]) * after_critical) / damage_chance
			# Strictly better only, so a tie keeps the earlier attack (data order).
			if value < best - 0.000001:
				best = value
				best_index = index
		energy.append(best)
		choice.append(best_index)
	return {"energy": energy, "choice": choice}

## Reads the round just fought from the fight log: the player's attack is the last entry when the
## monster died, otherwise the second to last (the monster's reply is the last one). An armor
## block refund line (DNG-37) comes after the monster's reply: it is counted and set aside first.
func _count_round(totals: Dictionary, monster_died: bool) -> void:
	var entries: Array[Dictionary] = main.fight_log.entries.duplicate()
	if not entries.is_empty() and String(entries[entries.size() - 1].get("outcome", "")) == CombatFeedback.OUTCOME_ENERGY_REFUND:
		entries.pop_back()
		totals["armor_refunds"] += 1
	var round_size := 1 if monster_died else 2
	if entries.size() < round_size:
		return  # No attack happened (unaffordable); nothing to count.
	var player_entry: Dictionary = entries[entries.size() - round_size]
	var player_blocked := String(player_entry.get("outcome", "")) == CombatFeedback.OUTCOME_BLOCKED
	var monster_blocked := not monster_died and String(entries[entries.size() - 1].get("outcome", "")) == CombatFeedback.OUTCOME_BLOCKED
	totals["rounds"] += 1
	totals["player_blocked"] += int(player_blocked)
	totals["monster_blocked"] += int(monster_blocked)
	totals["both_blocked"] += int(player_blocked and monster_blocked)

## Share (0..1) of the life the player can have right now: current life over the maximum life
## after the death sequel (CombatRules.get_effective_max_life(): `life` minus
## `life_sequel_penalty`, which lasts until the next level up). DNG-45: the bot used the raw
## `life` stat, so after a death a fully healed player still looked hurt (e.g. 6/10 with a
## penalty of 4 = 60 %): it walked to the sanctuary and back forever (the sanctuary could not
## heal it any further), or kept pressing a Rest the game refused, until MAX_ACTIONS_PER_RUN.
## The Strength-only build never raises Life, so its penalty is a large share of its maximum.
static func effective_life_ratio(player: Dictionary) -> float:
	var max_life := CombatRules.get_effective_max_life(player)
	return float(player["current_life"]) / maxf(1.0, float(max_life))

## One exploration action; treasure outcomes are counted into `totals`.
func _explore_turn(totals: Dictionary) -> bool:
	var player: Dictionary = main.player_state
	if main.collect_treasure_button.visible and not main.collect_treasure_button.disabled:
		var life_before := int(player["current_life"])
		main._collect_treasure()
		# A trap is the only treasure outcome that lowers life.
		totals["treasures"] += 1
		totals["treasure_traps"] += int(int(main.player_state["current_life"]) < life_before)
		return true
	var at_entrance: bool = main.current_location.get("type") == DungeonGenerator.LOCATION_ENTRANCE
	var energy := int(player["current_energy"])
	var home_distance := _distance_to_entrance()
	var life_ratio := effective_life_ratio(player)
	# Rest when hurt and the game allows it (mana for it, and something to restore). DNG-45: the
	# rule's own check is used so a blocked Rest is never chosen; a blocked Rest changes nothing
	# and the bot would repeat it until the action cap.
	if life_ratio < 0.5 and CombatRules.get_rest_block_reason(player) == "":
		main._rest()
		return true
	# Head home while there is still enough energy to get back and retreat.
	var going_home := energy <= home_distance + 4 or (life_ratio < 0.3 and int(player["current_mana"]) < CombatRules.REST_MANA_COST)
	# A reachable sanctuary refills everything, so it beats ending the run with a retreat.
	if going_home and _can_reach_sanctuary(energy, home_distance):
		main.move_player(_step_toward(_sanctuary_predicate()))
		return true
	if going_home and at_entrance:
		main._retreat()
		return true
	var target := _step_toward(_home_predicate() if going_home else _target_predicate())
	if target == "":
		if at_entrance:
			main._retreat()
			return true
		target = _step_toward(_home_predicate())
		if target == "":
			# DNG-42: after fleeing, the bot may have stepped past the monster it fled from, leaving
			# living monsters as the only way back. A player would fight (or flee) through them.
			target = _step_toward(_home_predicate(), true)
		if target == "":
			return false
	main.move_player(target)
	return true

## Matches the entrance, where the bot retreats.
func _home_predicate() -> Callable:
	return func(location: Dictionary) -> bool:
		return location.get("type") == DungeonGenerator.LOCATION_ENTRANCE

## Matches the next exploration target: a living monster, an unopened treasure, a sanctuary when
## the bot wants one (see _wants_sanctuary) or a cell not seen yet.
func _target_predicate() -> Callable:
	return func(location: Dictionary) -> bool:
		if DungeonGenerator.is_monster_alive(location):
			return true
		if location.get("type") == DungeonGenerator.LOCATION_QUEST and not bool(location.get("visited", false)):
			return true
		if location.get("type") == DungeonGenerator.LOCATION_SANCTUARY:
			return _wants_sanctuary()
		return not bool(location.get("visible", false))

## Matches a sanctuary cell (any of them: they never get used up).
func _sanctuary_predicate() -> Callable:
	return func(location: Dictionary) -> bool:
		return location.get("type") == DungeonGenerator.LOCATION_SANCTUARY

## True when a visit to a sanctuary is worth a detour while exploring: life below 70 % of the
## maximum after the death sequel (effective_life_ratio(), DNG-45) or energy
## below half of its maximum. Mana alone is not a reason (Rest is the only thing that spends it
## outside fights, and the bot keeps a reserve).
func _wants_sanctuary() -> bool:
	var player: Dictionary = main.player_state
	return effective_life_ratio(player) < 0.7 \
		or float(player["current_energy"]) < float(player["energy"]) * 0.5

## True when the bot is not standing on a sanctuary and the nearest known one can be reached
## through seen cells, without crossing living monsters, with the `energy` it has left (each step
## costs CombatRules.ENERGY_MOVE_COST and the bot keeps at least one point so the last step does
## not deplete it). The detour is also skipped when even full energy would not lift the
## "head home" threshold there (maximum energy too small for the way back from the sanctuary,
## at most `home_distance` + the detour): the bot would bounce between the sanctuary and the
## way home until the action cap.
func _can_reach_sanctuary(energy: int, home_distance: int) -> bool:
	if main.current_location.get("type") == DungeonGenerator.LOCATION_SANCTUARY:
		return false
	var steps := _steps_to(_sanctuary_predicate())
	if steps <= 0 or steps * CombatRules.ENERGY_MOVE_COST >= energy:
		return false
	return int(main.player_state["energy"]) > home_distance + steps + 4

## Number of steps of the shortest path to the nearest cell matching `predicate`, with the same
## rules as _step_toward() (only seen cells, no living monsters on the way); -1 when there is none.
func _steps_to(predicate: Callable) -> int:
	var start := Vector2i(int(main.current_location["column"]), int(main.current_location["row"]))
	var distance := {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		var location: Dictionary = DungeonGenerator.get_location(main.dungeon, cell.x, cell.y)
		if cell != start and predicate.call(location):
			return int(distance[cell])
		if cell != start and (DungeonGenerator.is_monster_alive(location) or not bool(location.get("visible", false))):
			continue
		for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next := cell + offset
			if distance.has(next):
				continue
			var neighbor: Dictionary = DungeonGenerator.get_location(main.dungeon, next.x, next.y)
			if neighbor.is_empty() or neighbor.get("type") == DungeonGenerator.LOCATION_BLOCK:
				continue
			distance[next] = int(distance[cell]) + 1
			queue.append(next)
	return -1

## First step of the shortest path to the nearest cell matching `predicate` ("" if none).
## Paths only cross seen cells. Living monsters stop a path unless `through_monsters` is true:
## then stepping on one is allowed (it starts a fight, as for a player who has to get past it).
## DNG-42: without that fallback the bot reported `no_path` when the only way back to the
## entrance crossed a monster it had fled from.
func _step_toward(predicate: Callable, through_monsters: bool = false) -> String:
	var start := Vector2i(int(main.current_location["column"]), int(main.current_location["row"]))
	var first_step := {start: ""}
	var queue: Array[Vector2i] = [start]
	var directions := {"left": Vector2i(-1, 0), "right": Vector2i(1, 0), "up": Vector2i(0, -1), "down": Vector2i(0, 1)}
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		var location: Dictionary = DungeonGenerator.get_location(main.dungeon, cell.x, cell.y)
		if cell != start and predicate.call(location):
			return String(first_step[cell])
		# Do not path through unknown cells beyond the frontier, nor through living monsters
		# unless `through_monsters` allows it.
		var blocked_by_monster := DungeonGenerator.is_monster_alive(location) and not through_monsters
		if cell != start and (blocked_by_monster or not bool(location.get("visible", false))):
			continue
		for direction: String in directions:
			var next: Vector2i = cell + directions[direction]
			if first_step.has(next):
				continue
			var neighbor: Dictionary = DungeonGenerator.get_location(main.dungeon, next.x, next.y)
			if neighbor.is_empty() or neighbor.get("type") == DungeonGenerator.LOCATION_BLOCK:
				continue
			first_step[next] = direction if cell == start else first_step[cell]
			queue.append(next)
	return ""

func _distance_to_entrance() -> int:
	var entrance: Dictionary = DungeonGenerator.get_entrance(main.dungeon)
	var target := Vector2i(int(entrance["column"]), int(entrance["row"]))
	var start := Vector2i(int(main.current_location["column"]), int(main.current_location["row"]))
	var distance := {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if cell == target:
			return int(distance[cell])
		for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next := cell + offset
			if distance.has(next):
				continue
			var location: Dictionary = DungeonGenerator.get_location(main.dungeon, next.x, next.y)
			if location.is_empty() or location.get("type") == DungeonGenerator.LOCATION_BLOCK:
				continue
			distance[next] = int(distance[cell]) + 1
			queue.append(next)
	return 99
