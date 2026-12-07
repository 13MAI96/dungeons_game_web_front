extends SceneTree

func _init() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var root := scene.instantiate()
	get_root().add_child(root)
	await process_frame

	root.dungeon = _create_effect_dungeon()
	root.current_location = root.dungeon["locations"][0]
	root.previous_location = {}
	root.player_state["current_life"] = 5
	root.player_state["current_energy"] = 5
	root.player_state["current_mana"] = 2
	root._mark_visible_locations()
	root._render_map()

	root.move_player("right")
	await process_frame

	# The sanctuary fully restores life, energy and mana on every entry (owner rule, 2026-12-07).
	if not _is_fully_restored(root.player_state):
		push_error("Entering a sanctuary should restore life, energy and mana to their maximum.")
		quit(1)
		return

	if bool(root.dungeon["locations"][1]["visited"]):
		push_error("A sanctuary should never become visited, so it can heal again on the next entry.")
		quit(1)
		return

	# Leave and enter the same sanctuary again: it heals fully a second time.
	root.move_player("left")
	root.player_state["current_life"] = 2
	root.player_state["current_energy"] = 3
	root.player_state["current_mana"] = 1
	root.move_player("right")
	await process_frame
	if not _is_fully_restored(root.player_state):
		push_error("Re-entering the same sanctuary should restore life, energy and mana to their maximum again.")
		quit(1)
		return

	var energy_before_quest_move := int(root.player_state["current_energy"])
	root.next_quest_roll = 20.0
	root.move_player("right")
	await process_frame

	if not root.collect_treasure_button.visible:
		push_error("Quest location should show collect treasure action before resolution.")
		quit(1)
		return

	if int(root.player_state["current_energy"]) != energy_before_quest_move - 1:
		push_error("Moving to quest should consume movement energy before treasure resolution.")
		quit(1)
		return

	root._collect_treasure()
	await process_frame

	# A successful treasure costs 1 energy and then refills a share of maximum energy (DNG-32).
	var max_energy := int(root.player_state["energy"])
	var energy_refill := roundi(float(max_energy * CombatRules.QUEST_REWARD_ENERGY_PERCENT) / 100.0)
	if int(root.player_state["current_energy"]) != mini(energy_before_quest_move - 2 + energy_refill, max_energy):
		push_error("Quest should consume 1 energy and a success should refill %d energy." % energy_refill)
		quit(1)
		return

	var treasure_experience := CombatRules.QUEST_REWARD_EXPERIENCE
	if int(root.player_state["current_experience"]) != treasure_experience:
		push_error("Quest success should grant %d experience." % treasure_experience)
		quit(1)
		return

	if root.collect_treasure_button.visible:
		push_error("Resolved quest should hide collect treasure action.")
		quit(1)
		return

	root.current_location = root.dungeon["locations"][2]
	root.current_location["type"] = "EMPTY"
	root.rest_button.disabled = true
	root.dungeon_exit_pending = false
	# The treasure refill can bring energy back to full, and Rest is blocked at full life and
	# energy (DNG-16); spend one energy so this check is only about the exit state.
	root.player_state["current_energy"] = int(root.player_state["energy"]) - 1
	root._update_exploration_actions()
	if root.rest_button.disabled:
		push_error("Rest should be re-enabled on an empty tile when a new active dungeon is not exiting.")
		quit(1)
		return
	root.player_state["current_mana"] = int(root.player_state["mana"])
	var full_mana_before_rest := int(root.player_state["current_mana"])
	root._rest()
	if int(root.player_state["current_mana"]) != full_mana_before_rest - 5:
		push_error("Rest should be usable from an empty tile with full mana and consume 5 mana.")
		quit(1)
		return

	root.player_state["current_mana"] = 12
	root.player_state["current_life"] = 5
	root.player_state["current_energy"] = 5
	root._rest()

	# Rest restores fixed percentages of maximum life (10) and energy (25), rounded (DNG-16).
	var expected_life := 5 + roundi(10.0 * CombatRules.REST_LIFE_PERCENT / 100.0)
	var expected_energy := 5 + roundi(25.0 * CombatRules.REST_ENERGY_PERCENT / 100.0)
	if int(root.player_state["current_mana"]) != 7 or int(root.player_state["current_life"]) != expected_life or int(root.player_state["current_energy"]) != expected_energy:
		push_error("Rest should restore the fixed life and energy percentages while consuming 5 mana.")
		quit(1)
		return

	root.player_state["current_mana"] = 4
	root.player_state["current_life"] = 5
	root.player_state["current_energy"] = 5
	root._rest()

	if int(root.player_state["current_mana"]) != 4 or int(root.player_state["current_life"]) != 5 or int(root.player_state["current_energy"]) != 5:
		push_error("Rest should do nothing without enough mana.")
		quit(1)
		return

	root.current_location = root.dungeon["locations"][1]
	root._update_exploration_actions()
	if not root.retreat_button.disabled:
		push_error("Retreat should be disabled away from the entrance.")
		quit(1)
		return

	root.current_location = root.dungeon["locations"][0]
	root.player_state["current_energy"] = 1
	root._update_exploration_actions()
	var entrance_color: Color = root._get_location_color(root.current_location)
	if not entrance_color.is_equal_approx(Color(0.2, 0.7, 0.38, 1.0)):
		push_error("Entrance should remain green even when it is visited and current.")
		quit(1)
		return
	root._retreat()
	await process_frame
	if not root.new_game_view.visible or int(root.player_state["current_energy"]) != int(root.player_state["energy"]):
		push_error("Retreat from entrance should exit alive even when it spends the last energy point.")
		quit(1)
		return

	quit(0)

## True when current life, energy and mana all equal their maximum (life uses the effective
## maximum, which a death penalty can lower).
func _is_fully_restored(player: Dictionary) -> bool:
	return int(player["current_life"]) == CombatRules._get_effective_max_life(player) \
		and int(player["current_energy"]) == int(player["energy"]) \
		and int(player["current_mana"]) == int(player["mana"])

func _create_effect_dungeon() -> Dictionary:
	return {
		"number_of_columns": 3,
		"number_of_rows": 1,
		"q_locations": 3,
		"locations": [
			_create_location(1, 1, "ENTRANCE"),
			_create_location(2, 1, "SANCTUARY"),
			_create_location(3, 1, "QUEST"),
		],
	}

func _create_location(column: int, row: int, location_type: String) -> Dictionary:
	return {
		"_id": null,
		"column": column,
		"row": row,
		"type": location_type,
		"content": {},
		"visited": location_type == "ENTRANCE",
		"visible": location_type == "ENTRANCE",
		"show": false,
		"canVisit": false,
	}
