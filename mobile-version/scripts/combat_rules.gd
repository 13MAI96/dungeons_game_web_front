class_name CombatRules

const ENERGY_MOVE_COST := 1
const ENERGY_ATTACK_COST := 1
const ENERGY_QUEST_COST := 1
const ENERGY_RETREAT_COST := 1
const REST_MANA_COST := 5
## Level XP bonus per monster in the dungeon, added to the run XP when the dungeon is completed
## (passed to commit_dungeon_experience() as its completion bonus). The completion dialog and the
## tutorial explain it (DNG-52).
const DUNGEON_COMPLETION_XP_PER_MONSTER := 1
## Run XP a successful treasure grants (was 5): about two monster kills, so it is worth the
## 45 % trap risk (DNG-32). Flat, like monster XP: a level-scaled reward was measured and nearly
## doubled XP per run from level 10 (see docs/balance-tuning-2026-12-01.md).
const QUEST_REWARD_EXPERIENCE := 12
## A successful treasure also restores this percentage of maximum energy (capped at the maximum),
## which more than pays back the energy spent opening it (DNG-32).
const QUEST_REWARD_ENERGY_PERCENT := 10
## Life a treasure trap takes (the trap message states it: "It was a trap: -2 life").
const QUEST_FAILURE_DAMAGE := 2
## A treasure (quest) succeeds on a d20 roll of this value or more; lower rolls trigger the trap.
const QUEST_SUCCESS_ROLL := 10
## Rest restores a fixed percentage of maximum energy and life, so its result is predictable
## (DNG-16; values chosen with the balance bot, see openspec/changes/rest-rework/design.md).
const REST_ENERGY_PERCENT := 20
const REST_LIFE_PERCENT := 30
## Reasons `get_rest_block_reason()` gives when Rest cannot be used ("" means it can).
const REST_BLOCKED_NO_MANA := "no_mana"
const REST_BLOCKED_FULL := "full"
## Reasons `get_attack_block_reason()` gives when an attack cannot be paid ("" means it can).
## Energy is checked first: running out of it also ends the run.
const ATTACK_BLOCKED_NO_ENERGY := "no_energy"
const ATTACK_BLOCKED_NO_MANA := "no_mana"
## Ability `type` of the abilities the player can pick in a fight (DNG-25).
const ABILITY_TYPE_ATTACK := "attack"
## Ability `type` of the class passives (DNG-56): never picked, always on once unlocked (level
## and class, see get_active_passives()). What each one does is its `effects` entry, how much is
## its PASSIVE_AMOUNT_FIELD.
const ABILITY_TYPE_PASSIVE := "passive"
## Ability field with the size of a passive's effect (e.g. 2 armor), kept in the data so balance
## can be tuned in data/player_abilities.json.
const PASSIVE_AMOUNT_FIELD := "passive_amount"
## Passive effects (DNG-56). Mana Shell: +amount mana after every fight round the player attacks
## in (a flee attempt is not one, DNG-58). Shield Wall:
## +amount armor while fighting (both ways: the monster's attacks and the player's counted armor
## only matter in fights). Quick Hands: +amount energy after every fight the player wins.
## Recoveries are capped at the maximum.
const PASSIVE_EFFECT_MANA_RECOVERY := "mana_recovery"
const PASSIVE_EFFECT_ARMOR_BOOST := "armor_boost"
const PASSIVE_EFFECT_ENERGY_RECOVERY := "energy_recovery"
## Dying in a dungeon (life at 0) takes this percentage of the current maximum life (rounded up,
## at least 1). The loss stacks over several deaths and is fully recovered on the next level up;
## if it brings maximum life to 0 the save is deleted. The help and warning texts read this value
## (DNG-35), so they never drift from the rule.
const DEATH_MAX_LIFE_PENALTY_PERCENT := 10
## Percentage of maximum life, energy and mana a sanctuary restores on every visit (full restore,
## unlimited uses per run). The tutorial reads it so the text never drifts from the rule.
const SANCTUARY_RESTORE_PERCENT := 100
## Armor block refund (DNG-37): every fight round costs energy even when nothing lands, so armour
## builds survived but ran out of energy. When the player's armour fully blocks a monster's attack
## (the attack roll did not beat the armour, see apply_armor_block_refund()), the player recovers
## this much energy, never above the maximum energy...
const ARMOR_BLOCK_ENERGY_REFUND := 1
## ...at most this many times per fight (one encounter with one monster; it starts again when the
## player meets that monster again, see start_fight()). Owner decision: start with 3 and tune only
## when the playtest bot shows a clear need.
const ARMOR_BLOCK_REFUNDS_PER_FIGHT := 3
## Monster runtime field counting the armor block refunds already given in the current fight.
const ARMOR_BLOCK_REFUNDS_FIELD := "armor_block_refunds"
const LEVEL_UP_POINTS := 3
const INITIAL_PROGRESSION_POINTS := 5
## Player level at which the class choice unlocks (also used by the Level Up and hub hints).
const CLASS_CHOICE_LEVEL := 10
## Experience needed to leave level 1. Lower than the regular step so the first level-up, the one
## that teaches the loop, comes in about 3 runs instead of about 5 (DNG-26).
## Only level 1 changes: level 2 still ends at 200 XP, level 3 at 300 and so on.
const FIRST_LEVEL_EXPERIENCE_THRESHOLD := 70
## Cumulative experience threshold step through level 10 (level N ends at N x 100 XP).
const EXPERIENCE_PER_LEVEL_THROUGH_TEN := 100
const ATTACK_BASE_DIFFICULTY := 10
const MIN_REQUIRED_ATTACK_ROLL := 3
const MAX_REQUIRED_ATTACK_ROLL := 19
const DODGE_BASE_DIFFICULTY := 20
const MIN_REQUIRED_DODGE_ROLL := 14
const MAX_REQUIRED_DODGE_ROLL := 20
## Dodge chance one step of the d20 dodge roll is worth (100 % / 20 faces), e.g. to describe an
## accuracy bonus as "-25% dodge".
const DODGE_PERCENT_PER_ROLL := 5
const ATTRIBUTE_SCALE_DIVISOR := 2.0
const STRENGTH_DAMAGE_BASELINE := 3
## Optional attack field (DNG-25): each point makes the attack one d20 step harder to dodge (the
## defender needs 1 more on its dodge roll, -5 % dodge chance). It is applied after the usual
## bounds and bounded again, so a natural 20 still always dodges. It does not change the armour
## roll: against slow monsters (already at the 5 % minimum dodge) it does nothing, which is what
## makes an accurate attack the pick against fast, high-dodge monsters only. (Also lowering the
## armour roll was measured and rejected: from level 7 it made Aimed Strike better than Strike
## against every monster, see docs/attack-selection-2026-12-02.md.)
const ACCURACY_BONUS_FIELD := "accuracy_bonus"
## Optional attack field (DNG-39): armour points of the defender the attack ignores. The armour
## roll uses `max(0, defender armour - piercing)`, so each 2 points make the attack one d20 step
## easier to land against an armoured defender (+5 % chance), bounded like every armour roll.
## Against a defender with little armour (already near the minimum roll) it does little or
## nothing, which is what makes a piercing attack the pick against armoured monsters only. The
## dodge roll is not affected.
const ARMOR_PIERCING_FIELD := "armor_piercing"
## Optional attack field (DNG-39): how many times the attacker's Strength damage bonus is added to
## the attack's damage (1 when absent). With a double bonus a two-energy attack keeps the same
## distance to two Strikes at every Strength (Heavy Attack: twice Strike's damage minus 2), so
## its damage per energy does not fall further behind as the player levels up.
const STRENGTH_BONUS_MULTIPLIER_FIELD := "strength_bonus_multiplier"
const THRESHOLD_CAP := 1 << 52
const PLAYER_ABILITIES_PATH := "res://data/player_abilities.json"
const PLAYER_CLASSES_PATH := "res://data/player_classes.json"
## Permanent stat gained per allocated point before a class is chosen. Armor gives 2 per point
## (DNG-27): with ATTRIBUTE_SCALE_DIVISOR 2, one point now always moves the attacker's d20 target
## by 1, instead of doing nothing on every odd point. Classes set their own growth in
## data/player_classes.json (Mage 1, Thief 2, Knight 4 armor per point).
const STAT_GROWTH := {
	"life": 5,
	"energy": 5,
	"mana": 4,
	"armor": 2,
	"speed": 1,
	"strength": 1,
}
const DEFAULT_PLAYER_ATTACK := {
	"id": "basic_attack",
	"name": "Strike",
	"unlock_level": 1,
	"type": "attack",
	"active": true,
	"damage": 3,
	"critical_threshold": 20,
	"critical_damage_percent": 100,
	"mana_cost": 0,
	"energy_cost": ENERGY_ATTACK_COST,
	"class_requirements": [],
	"simple_skill_group": "",
	"effects": [],
}
## Aimed Strike values used when data/player_abilities.json cannot be read (keep in sync with it).
const AIMED_STRIKE_FALLBACK_DAMAGE := 2
const AIMED_STRIKE_FALLBACK_ACCURACY := 5
## Armour piercing of Heavy Attack and Arcane Spark used when data/player_abilities.json cannot be
## read (keep in sync with it; values chosen in docs/balance-tuning-2026-12-02.md, DNG-39).
const HEAVY_ATTACK_FALLBACK_ARMOR_PIERCING := 10
const ARCANE_SPARK_FALLBACK_ARMOR_PIERCING := 10
const FALLBACK_PLAYER_ABILITIES := [
	{"id": "basic_attack", "name": "Strike", "unlock_level": 1, "type": "attack", "active": true, "damage": 3, "critical_threshold": 20, "critical_damage_percent": 100, "energy_cost": 1, "mana_cost": 0, "class_requirements": [], "simple_skill_group": "level_1_simple", "effects": []},
	{"id": "aimed_strike", "name": "Aimed Strike", "unlock_level": 1, "type": "attack", "active": true, "damage": AIMED_STRIKE_FALLBACK_DAMAGE, "critical_threshold": 20, "critical_damage_percent": 100, "energy_cost": 1, "mana_cost": 0, "accuracy_bonus": AIMED_STRIKE_FALLBACK_ACCURACY, "class_requirements": [], "simple_skill_group": "", "effects": []},
	{"id": "guarded_rest", "name": "Guarded Rest", "unlock_level": 1, "type": "self_effect", "active": true, "damage": 0, "critical_threshold": 20, "critical_damage_percent": 0, "energy_cost": 0, "mana_cost": REST_MANA_COST, "class_requirements": [], "simple_skill_group": "", "effects": ["rest"]},
	{"id": "heavy_attack", "name": "Heavy Attack", "unlock_level": 5, "type": "attack", "active": true, "damage": 4, "critical_threshold": 19, "critical_damage_percent": 50, "energy_cost": 2, "mana_cost": 0, "armor_piercing": HEAVY_ATTACK_FALLBACK_ARMOR_PIERCING, "strength_bonus_multiplier": 2, "class_requirements": [], "simple_skill_group": "", "effects": []},
	{"id": "arcane_spark", "name": "Arcane Spark", "unlock_level": 10, "type": "attack", "active": true, "damage": 2, "critical_threshold": 19, "critical_damage_percent": 10, "energy_cost": 1, "mana_cost": 2, "armor_piercing": ARCANE_SPARK_FALLBACK_ARMOR_PIERCING, "class_requirements": ["mage"], "simple_skill_group": "level_10_simple", "effects": []},
	{"id": "mana_shell", "name": "Mana Shell", "unlock_level": 10, "type": "passive", "active": false, "damage": 0, "critical_threshold": 20, "critical_damage_percent": 0, "energy_cost": 0, "mana_cost": 0, "class_requirements": ["mage"], "simple_skill_group": "level_10_simple", "effects": ["mana_recovery"], "passive_amount": 1},
	{"id": "shield_wall", "name": "Shield Wall", "unlock_level": 10, "type": "passive", "active": false, "damage": 0, "critical_threshold": 20, "critical_damage_percent": 0, "energy_cost": 0, "mana_cost": 0, "class_requirements": ["knight"], "simple_skill_group": "level_10_simple", "effects": ["armor_boost"], "passive_amount": 2},
	{"id": "quick_hands", "name": "Quick Hands", "unlock_level": 10, "type": "passive", "active": false, "damage": 0, "critical_threshold": 20, "critical_damage_percent": 0, "energy_cost": 0, "mana_cost": 0, "class_requirements": ["thief"], "simple_skill_group": "level_10_simple", "effects": ["energy_recovery"], "passive_amount": 1},
]
## (The passive amounts above are the DNG-56 starting values: Mana Shell 1, Shield Wall 2,
## Quick Hands 1; keep them in sync with the data file.)
## Copy of data/player_classes.json used when the file cannot be read. Armor growth keeps the
## class proportion to the base +2 (DNG-27): Mage half (1), Thief equal (2), Knight double (4).
const FALLBACK_PLAYER_CLASSES := [
	{"id": "mage", "name": "Mage", "progression": {"points_per_level": LEVEL_UP_POINTS, "stat_growth": {"life": 3, "energy": 4, "mana": 6, "armor": 1, "speed": 1, "strength": 1}, "automatic_increment_every": 2, "automatic_increments": {"mana": 1}}},
	{"id": "knight", "name": "Knight", "progression": {"points_per_level": LEVEL_UP_POINTS, "stat_growth": {"life": 7, "energy": 4, "mana": 3, "armor": 4, "speed": 1, "strength": 1}, "automatic_increment_every": 2, "automatic_increments": {"life": 1, "armor": 1}}},
	{"id": "thief", "name": "Thief", "progression": {"points_per_level": LEVEL_UP_POINTS, "stat_growth": {"life": 4, "energy": 7, "mana": 3, "armor": 2, "speed": 2, "strength": 1}, "automatic_increment_every": 2, "automatic_increments": {"energy": 1, "speed": 1}}},
]

static func create_default_player() -> Dictionary:
	return {
		"life": 10,
		"current_life": 10,
		"energy": 25,
		"current_energy": 25,
		"mana": 12,
		"current_mana": 12,
		"armor": 3,
		"current_armor": 3,
		"strength": 3,
		"current_strength": 3,
		"speed": 3,
		"current_speed": 3,
		"reputation": get_reputation_threshold(1),
		"current_reputation": 0,
		"current_experience": 0,
		"dungeon_experience": 0,
		"in_dungeon": false,
		"experience_next_level": get_experience_threshold(1),
		"level": 1,
		"level_up_available": true,
		"pending_level_points": INITIAL_PROGRESSION_POINTS,
		"reserved_progression_points": INITIAL_PROGRESSION_POINTS,
		"selected_class": "",
			"selected_simple_abilities": {},
			"reputation_level": 1,
			"reputation_next_level": get_reputation_threshold(1),
			"vision": 1,
				"life_sequel_active": false,
				"life_sequel_penalty": 0,
			"save_deleted": false,
			"attacks": [get_player_ability("basic_attack") if not get_player_ability("basic_attack").is_empty() else DEFAULT_PLAYER_ATTACK.duplicate(true)],
		}

## Total experience needed to leave `level` (cumulative). Level 1 ends at
## FIRST_LEVEL_EXPERIENCE_THRESHOLD (70); levels 2 to 10 end at level x 100; after level 10 each
## step grows by (10 + level / 10) percent.
static func get_experience_threshold(level: int) -> int:
	if level <= 1:
		return FIRST_LEVEL_EXPERIENCE_THRESHOLD
	if level <= 10:
		return level * EXPERIENCE_PER_LEVEL_THROUGH_TEN
	var threshold := 1000.0
	for current_level in range(11, level + 1):
		# Grows by (10 + level / 10) percent per level: level 11 needs 1111, level 20 about 2900.
		threshold += threshold * (10.0 + float(current_level) / 10.0) / 100.0
	# Capped far beyond any reachable level so the float never overflows into a negative int.
	return mini(roundi(threshold), THRESHOLD_CAP)

## Recomputes the saved "experience_next_level" from the current rules, so a save written before
## a threshold change (e.g. a level-1 save that still says 100) shows and uses the new value.
static func sync_experience_threshold(player: Dictionary) -> void:
	player["experience_next_level"] = get_experience_threshold(int(player.get("level", 1)))
	refresh_level_up_state(player)

static func get_reputation_threshold(level: int) -> int:
	if level <= 10:
		return maxi(1, level) * 10
	var threshold := 100.0
	for current_level in range(11, level + 1):
		threshold += threshold * (25.0 + float(current_level) / 10.0) / 100.0
	# Capped far beyond any reachable level so the float never overflows into a negative int.
	return mini(roundi(threshold), THRESHOLD_CAP)

static func refresh_level_up_state(player: Dictionary) -> Dictionary:
	var current_level: int = int(player.get("level", 1))
	var threshold: int = int(player.get("experience_next_level", get_experience_threshold(current_level)))
	player["experience_next_level"] = threshold
	var reserved_points: int = int(player.get("reserved_progression_points", player.get("pending_level_points", 0)))
	player["reserved_progression_points"] = reserved_points
	player["pending_level_points"] = reserved_points
	player["level_up_available"] = reserved_points > 0 or int(player.get("current_experience", 0)) >= threshold
	return {"available": bool(player["level_up_available"]), "points": reserved_points, "convertible_levels": get_convertible_level_count(player)}

static func get_convertible_level_count(player: Dictionary) -> int:
	var level: int = int(player.get("level", 1))
	var experience: int = int(player.get("current_experience", 0))
	var count: int = 0
	var threshold: int = get_experience_threshold(level)
	while experience >= threshold:
		count += 1
		level += 1
		threshold = get_experience_threshold(level)
	return count

static func convert_available_level_ups(player: Dictionary) -> Dictionary:
	var converted_levels: int = 0
	var gained_points: int = 0
	var automatic_increments: Dictionary = {}
	while int(player.get("current_experience", 0)) >= get_experience_threshold(int(player.get("level", 1))):
		player["level"] = int(player.get("level", 1)) + 1
		converted_levels += 1
		gained_points += _get_points_per_level(player)
		var class_increments := _get_class_automatic_increments_for_level(player, int(player["level"]))
		_apply_stat_increments(player, class_increments, false)
		for stat_key: String in class_increments:
			automatic_increments[stat_key] = int(automatic_increments.get(stat_key, 0)) + int(class_increments[stat_key])

	if converted_levels > 0:
		_clear_life_sequel(player)
		player["reserved_progression_points"] = int(player.get("reserved_progression_points", player.get("pending_level_points", 0))) + gained_points
		player["pending_level_points"] = int(player["reserved_progression_points"])
		player["experience_next_level"] = get_experience_threshold(int(player.get("level", 1)))
		player["level_up_available"] = int(player["reserved_progression_points"]) > 0 or int(player.get("current_experience", 0)) >= int(player["experience_next_level"])
	else:
		refresh_level_up_state(player)
	return {"converted_levels": converted_levels, "points": gained_points, "automatic_increments": automatic_increments}

static func confirm_level_allocation(player: Dictionary, allocation: Dictionary, in_dungeon: bool = false) -> Dictionary:
	var reserved_points: int = int(player.get("reserved_progression_points", player.get("pending_level_points", 0)))
	if reserved_points <= 0:
		return {"confirmed": false, "message": "NO_PENDING_POINTS"}
	var used_points: int = 0

	for stat_variant: Variant in STAT_GROWTH.keys():
		var stat_name: String = String(stat_variant)
		var points: int = int(allocation.get(stat_name, 0))
		if points < 0:
			return {"confirmed": false, "message": "INVALID_ALLOCATION"}
		used_points += points
	if used_points <= 0:
		return {"confirmed": false, "message": "INCOMPLETE_ALLOCATION"}
	if used_points > reserved_points:
		return {"confirmed": false, "message": "ALLOCATION_EXCEEDS_RESERVE"}

	for stat_variant: Variant in STAT_GROWTH.keys():
		var stat_name: String = String(stat_variant)
		var points: int = int(allocation.get(stat_name, 0))
		if points <= 0:
			continue
		_apply_stat_increase(player, stat_name, get_stat_growth_for_player(player, stat_name) * points, in_dungeon)

	player["reserved_progression_points"] = reserved_points - used_points
	player["pending_level_points"] = int(player["reserved_progression_points"])
	player["experience_next_level"] = get_experience_threshold(int(player.get("level", 1)))
	player["level_up_available"] = int(player["reserved_progression_points"]) > 0 or int(player.get("current_experience", 0)) >= int(player["experience_next_level"])
	return {"confirmed": true, "level": int(player.get("level", 1)), "spent_points": used_points, "reserved_points": int(player["reserved_progression_points"])}

static func load_player_abilities() -> Array[Dictionary]:
	return _load_dictionary_array(PLAYER_ABILITIES_PATH, FALLBACK_PLAYER_ABILITIES)

static func load_player_classes() -> Array[Dictionary]:
	return _load_dictionary_array(PLAYER_CLASSES_PATH, FALLBACK_PLAYER_CLASSES)

static func get_available_player_abilities(player: Dictionary) -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	var selected_simple_abilities := player.get("selected_simple_abilities", {}) as Dictionary
	for ability: Dictionary in load_player_abilities():
		if int(player.get("level", 1)) < int(ability.get("unlock_level", 1)):
			continue
		if not _class_requirement_is_satisfied(player, ability):
			continue
		var simple_key := _get_simple_ability_key(ability)
		if simple_key != "":
			var selected_id: String = String(selected_simple_abilities.get(simple_key, ""))
			if selected_id != "" and selected_id != String(ability.get("id", "")):
				continue
		available.append(ability.duplicate(true))
	return available

static func select_simple_ability(player: Dictionary, ability_id: String) -> Dictionary:
	var ability := get_player_ability(ability_id)
	if ability.is_empty():
		return {"selected": false, "message": "ABILITY_NOT_FOUND"}
	var simple_key := _get_simple_ability_key(ability)
	if simple_key == "":
		return {"selected": false, "message": "ABILITY_NOT_SIMPLE"}
	if int(player.get("level", 1)) < int(ability.get("unlock_level", 1)) or not _class_requirement_is_satisfied(player, ability):
		return {"selected": false, "message": "ABILITY_LOCKED"}
	var selected_simple_abilities := player.get("selected_simple_abilities", {}) as Dictionary
	if selected_simple_abilities.has(simple_key) and String(selected_simple_abilities[simple_key]) != ability_id:
		return {"selected": false, "message": "SIMPLE_ABILITY_ALREADY_SELECTED"}
	selected_simple_abilities[simple_key] = ability_id
	player["selected_simple_abilities"] = selected_simple_abilities
	return {"selected": true, "ability_id": ability_id, "simple_key": simple_key}

static func get_player_ability(ability_id: String) -> Dictionary:
	for ability: Dictionary in load_player_abilities():
		if String(ability.get("id", "")) == ability_id:
			return ability.duplicate(true)
	return {}

## Replaces each saved player attack with the current definition from the ability data (matched
## by id), so balance changes to attacks reach existing saves. Unknown ids are kept as saved.
static func refresh_player_attacks(player: Dictionary) -> void:
	var refreshed: Array = []
	for attack_variant: Variant in player.get("attacks", []):
		if not attack_variant is Dictionary:
			continue
		var attack := attack_variant as Dictionary
		var current := get_player_ability(String(attack.get("id", "")))
		refreshed.append(current if not current.is_empty() else attack)
	if refreshed.is_empty():
		var basic := get_player_ability("basic_attack")
		refreshed.append(basic if not basic.is_empty() else DEFAULT_PLAYER_ATTACK.duplicate(true))
	player["attacks"] = refreshed

static func get_player_class(class_id: String) -> Dictionary:
	for player_class: Dictionary in load_player_classes():
		if String(player_class.get("id", "")) == class_id:
			return player_class.duplicate(true)
	return {}

static func select_player_class(player: Dictionary, class_id: String) -> Dictionary:
	if int(player.get("level", 1)) < CLASS_CHOICE_LEVEL:
		return {"selected": false, "message": "CLASS_LOCKED"}
	if String(player.get("selected_class", "")) != "":
		return {"selected": false, "message": "CLASS_ALREADY_SELECTED"}
	var player_class := get_player_class(class_id)
	if player_class.is_empty():
		return {"selected": false, "message": "CLASS_NOT_FOUND"}
	player["selected_class"] = class_id
	return {"selected": true, "class_id": class_id}

static func get_stat_growth_for_player(player: Dictionary, stat_name: String) -> int:
	var player_class := get_player_class(String(player.get("selected_class", "")))
	if player_class.has("progression") and player_class["progression"] is Dictionary:
		var progression := player_class["progression"] as Dictionary
		if progression.has("stat_growth") and progression["stat_growth"] is Dictionary:
			var stat_growth := progression["stat_growth"] as Dictionary
			if stat_growth.has(stat_name):
				return int(stat_growth[stat_name])
	return int(STAT_GROWTH.get(stat_name, 0))

static func apply_reputation_progression(player: Dictionary) -> Dictionary:
	var gained_levels: int = 0
	var reputation_level: int = int(player.get("reputation_level", 1))
	var threshold: int = int(player.get("reputation_next_level", player.get("reputation", get_reputation_threshold(reputation_level))))
	while int(player.get("current_reputation", 0)) >= threshold:
		reputation_level += 1
		gained_levels += 1
		threshold = get_reputation_threshold(reputation_level)
	player["reputation_level"] = reputation_level
	player["reputation"] = threshold
	player["reputation_next_level"] = threshold
	return {"gained_levels": gained_levels, "reputation_level": reputation_level, "threshold": threshold}

static func consume_movement_energy(player: Dictionary) -> void:
	_consume_energy(player, ENERGY_MOVE_COST)

static func retreat_from_entrance(player: Dictionary) -> Dictionary:
	_consume_energy(player, ENERGY_RETREAT_COST)
	restore_status_after_alive_exit(player)
	return {"retreated": true, "message_key": "EXPLORE_RETREAT_SUCCESS"}

static func attempt_flee(player: Dictionary, location: Dictionary, flee_roll: float = -1.0, monster_attack_roll: float = -1.0, player_dodge_roll: float = -1.0, monster_attack_index: int = -1) -> Dictionary:
	var result := {
		"fled": false,
		"failed": false,
		"player_damaged": false,
		"player_defeated": false,
		"counterattack_hit": false,
		"counterattack_miss": false,
		"counterattack_critical": false,
		"counterattack_dodged": false,
		"flee_roll": 0,
		"monster_attack_roll": 0,
		"player_dodge_roll": 0,
		"monster_attack_name": "",
		"monster_attack_effects": [],
		# Life the monster's counterattack took from the player (0 when it did not hit).
		"counterattack_damage": 0,
		# Energy given back because the player's armour blocked the counterattack (DNG-37).
		"armor_energy_refund": 0,
		"message_key": "ENCOUNTER_FLEE_SUCCESS",
	}
	_consume_energy(player, ENERGY_MOVE_COST)
	result["player_defeated"] = _is_depleted(player)
	if location.is_empty() or not location.has("content"):
		result["fled"] = true
		return result

	var monster := location["content"] as Dictionary
	_ensure_monster_runtime_stats(monster)
	var roll: int = _roll_twenty(flee_roll)
	result["flee_roll"] = roll
	var flee_value: int = roll + _get_speed(player) - _get_speed(monster)
	if flee_value > 0:
		result["fled"] = true
		location["content"] = monster
		return result

	result["failed"] = true
	result["message_key"] = "ENCOUNTER_FLEE_FAILED"
	var monster_attack := _get_monster_attack(monster, {"name": "Claw", "damage": 1, "mana_cost": 0, "effects": []}, monster_attack_index)
	_consume_mana(monster, int(monster_attack.get("mana_cost", 0)))
	result["monster_attack_name"] = String(monster_attack.get("name", ""))
	result["monster_attack_effects"] = _get_effect_ids(monster_attack)
	var counter := resolve_attack(monster, player, monster_attack, monster_attack_roll, player_dodge_roll)
	result["monster_attack_roll"] = int(counter["attack_roll"])
	result["player_dodge_roll"] = int(counter["dodge_roll"])
	result["counterattack_critical"] = bool(counter["critical"])
	result["counterattack_dodged"] = bool(counter["dodged"])
	result["counterattack_hit"] = bool(counter["hit"])
	result["counterattack_miss"] = bool(counter["miss"])
	if bool(counter["hit"]):
		result["player_damaged"] = true
		result["counterattack_damage"] = int(counter["damage"])
		_damage_actor(player, int(counter["damage"]))
	else:
		result["monster_attack_effects"] = []
	result["armor_energy_refund"] = apply_armor_block_refund(player, monster, counter)
	location["content"] = monster
	result["player_defeated"] = _is_depleted(player)
	return result

## One fight round: the player attacks the monster at `location`, then the monster replies if it
## survived. `attack_id` picks one of get_unlocked_attacks() (DNG-25); "" uses the player's
## first attack (the original single Fight button). The roll arguments force d20 results for
## tests (-1 rolls randomly). The result reports what happened, including "attack_id" and
## "attack_name" of the attack used; "attack_unavailable" is true (and nothing happens) when
## `attack_id` is not an unlocked attack, "insufficient_resources" when it cannot be paid.
static func attack_monster(player: Dictionary, location: Dictionary, attack_roll: float = -1.0, dodge_roll: float = -1.0, monster_attack_roll: float = -1.0, player_dodge_roll: float = -1.0, monster_attack_index: int = -1, attack_id: String = "") -> Dictionary:
	var result := {
		"hit": false,
		"miss": false,
		"critical": false,
		"dodged": false,
		"counterattack_hit": false,
		"counterattack_miss": false,
		"counterattack_critical": false,
		"counterattack_dodged": false,
		"monster_defeated": false,
		"player_damaged": false,
		"player_defeated": false,
		"experience_gained": 0,
		"player_attack_roll": 0,
		"monster_dodge_roll": 0,
		"monster_attack_roll": 0,
		"player_dodge_roll": 0,
		"monster_attack_name": "",
		"monster_attack_effects": [],
		"insufficient_resources": false,
		"attack_unavailable": false,
		"attack_id": "",
		"attack_name": "",
		# Life the player's attack took from the monster, and the counterattack from the player
		# (0 when that attack did not hit). Reported for the fight feedback; rules are unchanged.
		"player_attack_damage": 0,
		"counterattack_damage": 0,
		# Energy given back because the player's armour blocked the counterattack (DNG-37).
		"armor_energy_refund": 0,
		"message_key": "COMBAT_MISS",
	}
	if location.is_empty() or not location.has("content"):
		return result

	var monster := location["content"] as Dictionary
	_ensure_monster_runtime_stats(monster)
	var attack := _get_first_attack(player, DEFAULT_PLAYER_ATTACK) if attack_id == "" else get_unlocked_attack(player, attack_id)
	if attack.is_empty():
		result["attack_unavailable"] = true
		result["message_key"] = "COMBAT_ATTACK_UNAVAILABLE"
		return result
	result["attack_id"] = String(attack.get("id", ""))
	result["attack_name"] = String(attack.get("name", DEFAULT_PLAYER_ATTACK["name"]))
	var energy_cost := int(attack.get("energy_cost", ENERGY_ATTACK_COST))
	var mana_cost := int(attack.get("mana_cost", 0))
	if get_attack_block_reason(player, attack) != "":
		result["insufficient_resources"] = true
		result["message_key"] = "COMBAT_INSUFFICIENT_RESOURCES"
		return result
	_consume_energy(player, energy_cost)
	_consume_mana(player, mana_cost)

	var player_attack := resolve_attack(player, monster, attack, attack_roll, dodge_roll)
	result["player_attack_roll"] = int(player_attack["attack_roll"])
	result["monster_dodge_roll"] = int(player_attack["dodge_roll"])
	result["critical"] = bool(player_attack["critical"])
	result["dodged"] = bool(player_attack["dodged"])
	result["hit"] = bool(player_attack["hit"])
	result["miss"] = bool(player_attack["miss"])

	if bool(player_attack["hit"]):
		result["player_attack_damage"] = int(player_attack["damage"])
		_damage_actor(monster, int(player_attack["damage"]))
		result["message_key"] = "COMBAT_CRITICAL_HIT" if bool(player_attack["critical"]) else "COMBAT_HIT"
	elif bool(player_attack["dodged"]):
		result["message_key"] = "COMBAT_DODGED"
	else:
		result["message_key"] = "COMBAT_MISS"

	if int(monster.get("current_life", monster.get("life", 0))) <= 0:
		monster["current_life"] = 0
		monster["life"] = 0
		location["visited"] = true
		var experience := int(monster.get("experience", 0))
		_add_experience(player, experience)
		result["monster_defeated"] = true
		result["experience_gained"] = experience
		result["message_key"] = "COMBAT_EXPERIENCE_GAINED"
	else:
		var monster_attack := _get_monster_attack(monster, {"name": "Claw", "damage": 1, "mana_cost": 0, "effects": []}, monster_attack_index)
		_consume_mana(monster, int(monster_attack.get("mana_cost", 0)))
		result["monster_attack_name"] = String(monster_attack.get("name", ""))
		result["monster_attack_effects"] = _get_effect_ids(monster_attack)
		var counter := resolve_attack(monster, player, monster_attack, monster_attack_roll, player_dodge_roll)
		result["monster_attack_roll"] = int(counter["attack_roll"])
		result["player_dodge_roll"] = int(counter["dodge_roll"])
		result["counterattack_critical"] = bool(counter["critical"])
		result["counterattack_dodged"] = bool(counter["dodged"])
		result["counterattack_hit"] = bool(counter["hit"])
		result["counterattack_miss"] = bool(counter["miss"])
		if bool(counter["hit"]):
			result["player_damaged"] = true
			result["message_key"] = "COMBAT_COUNTERATTACK_HIT"
			result["counterattack_damage"] = int(counter["damage"])
			_damage_actor(player, int(counter["damage"]))
		else:
			result["monster_attack_effects"] = []
		result["armor_energy_refund"] = apply_armor_block_refund(player, monster, counter)

	_apply_round_passives(player, result)  # Mana Shell, Quick Hands (DNG-56).
	location["content"] = monster
	result["player_defeated"] = int(player.get("current_life", 0)) <= 0
	return result

static func resolve_attack(attacker: Dictionary, defender: Dictionary, attack: Dictionary, attack_roll: float = -1.0, dodge_roll: float = -1.0) -> Dictionary:
	var roll := _roll_twenty(attack_roll)
	var required_attack_roll := get_required_attack_roll(attacker, defender, attack)
	var resolved := roll - required_attack_roll + 1
	var critical_threshold := _get_critical_threshold(attack)
	var critical := roll >= critical_threshold
	var result := {
		"attack_roll": roll,
		"dodge_roll": 0,
		"resolved_value": resolved,
		"hit": false,
		"miss": false,
		"critical": critical,
		"dodged": false,
		"damage": get_attack_damage(attack, critical, _get_strength(attacker)),
	}
	if critical:
		result["hit"] = true
		return result
	if resolved <= 0.0:
		result["miss"] = true
		return result

	var defender_roll := _roll_twenty(dodge_roll)
	result["dodge_roll"] = defender_roll
	var required_dodge_roll := get_required_dodge_roll(attacker, defender, attack)
	if defender_roll >= required_dodge_roll:
		result["dodged"] = true
		return result

	result["hit"] = true
	return result

## Lowest d20 roll that beats the defender's armour: the bounded
## `10 + armour / 2 - Strength / 2`, where an attack with ARMOR_PIERCING_FIELD ignores that many
## armour points (DNG-39). Accuracy does not change it (accuracy only affects dodge).
static func get_required_attack_roll(attacker: Dictionary, defender: Dictionary, attack: Dictionary = {}) -> int:
	var counted_armor := maxi(0, _get_armor(defender) - get_armor_piercing(attack))
	return clampi(
		ATTACK_BASE_DIFFICULTY + _get_effective_attribute(counted_armor) - _get_effective_attribute(_get_strength(attacker)),
		MIN_REQUIRED_ATTACK_ROLL,
		MAX_REQUIRED_ATTACK_ROLL
	)

## Lowest d20 roll with which the defender dodges `attack`: the bounded
## `20 + attacker Speed / 2 - defender Speed / 2`, then raised by the attack's accuracy bonus
## (bounded again, so a natural 20 always dodges).
static func get_required_dodge_roll(attacker: Dictionary, defender: Dictionary, attack: Dictionary = {}) -> int:
	var base_roll := clampi(
		DODGE_BASE_DIFFICULTY + _get_effective_attribute(_get_speed(attacker)) - _get_effective_attribute(_get_speed(defender)),
		MIN_REQUIRED_DODGE_ROLL,
		MAX_REQUIRED_DODGE_ROLL
	)
	return clampi(base_roll + get_accuracy_bonus(attack), MIN_REQUIRED_DODGE_ROLL, MAX_REQUIRED_DODGE_ROLL)

## The attack's ACCURACY_BONUS_FIELD (0 when it has none, never negative).
static func get_accuracy_bonus(attack: Dictionary) -> int:
	return maxi(0, int(attack.get(ACCURACY_BONUS_FIELD, 0)))

## The attack's ARMOR_PIERCING_FIELD (0 when it has none, never negative).
static func get_armor_piercing(attack: Dictionary) -> int:
	return maxi(0, int(attack.get(ARMOR_PIERCING_FIELD, 0)))

## The attack's STRENGTH_BONUS_MULTIPLIER_FIELD (1 when it has none, never below 0).
static func get_strength_bonus_multiplier(attack: Dictionary) -> int:
	return maxi(0, int(attack.get(STRENGTH_BONUS_MULTIPLIER_FIELD, 1)))

## Chances of each outcome of one attack, from the same rolls resolve_attack() uses:
## "critical" (bypasses armour and dodge), "hit" (non-critical, not dodged), "dodged" and
## "miss" (blocked by armour). The four add up to 1.
static func get_attack_outcome_chances(attacker: Dictionary, defender: Dictionary, attack: Dictionary) -> Dictionary:
	var critical_threshold := _get_critical_threshold(attack)
	var required_attack_roll := get_required_attack_roll(attacker, defender, attack)
	var critical_chance := float(21 - critical_threshold) / 20.0
	# Non-critical rolls that still beat the armour: required roll up to critical threshold - 1.
	var passing_chance := float(maxi(0, critical_threshold - required_attack_roll)) / 20.0
	var dodge_chance := float(21 - get_required_dodge_roll(attacker, defender, attack)) / 20.0
	return {
		"critical": critical_chance,
		"hit": passing_chance * (1.0 - dodge_chance),
		"dodged": passing_chance * dodge_chance,
		"miss": 1.0 - critical_chance - passing_chance,
	}

## Life the attack is expected to take from the defender in one round (criticals included).
## With `life_cap` >= 0 each outcome counts at most that much, so an attack that only needs to
## land once (the defender has little life left) is valued by its chance to land.
static func get_expected_attack_damage(attacker: Dictionary, defender: Dictionary, attack: Dictionary, life_cap: int = -1) -> float:
	var chances := get_attack_outcome_chances(attacker, defender, attack)
	var strength := _get_strength(attacker)
	var hit_damage := get_attack_damage(attack, false, strength)
	var critical_damage := get_attack_damage(attack, true, strength)
	if life_cap >= 0:
		hit_damage = mini(hit_damage, life_cap)
		critical_damage = mini(critical_damage, life_cap)
	return float(chances["critical"]) * critical_damage + float(chances["hit"]) * hit_damage

## Critical threshold of an attack, bounded like the attack roll (a 20 is always critical).
static func _get_critical_threshold(attack: Dictionary) -> int:
	return clampi(int(attack.get("critical_threshold", 20)), MIN_REQUIRED_ATTACK_ROLL, 20)

## Strength above the starting value adds damage: +1 for every 2 points above 3.
static func get_strength_damage_bonus(strength: int) -> int:
	return maxi(0, floori(float(strength - STRENGTH_DAMAGE_BASELINE) / 2.0))

## Damage of `attack` for an attacker with `strength`: the attack's base damage plus the Strength
## bonus (times STRENGTH_BONUS_MULTIPLIER_FIELD), then raised by the critical percentage when
## `critical`.
static func get_attack_damage(attack: Dictionary, critical: bool = false, strength: int = STRENGTH_DAMAGE_BASELINE) -> int:
	var strength_bonus := get_strength_damage_bonus(strength) * get_strength_bonus_multiplier(attack)
	var base_damage := int(attack.get("damage", 0)) + strength_bonus
	if not critical:
		return base_damage
	var critical_damage_percent := int(attack.get("critical_damage_percent", 100))
	var multiplier := 1.0 + float(critical_damage_percent) / 100.0
	return floori(float(base_damage) * multiplier)

## Why the player cannot rest right now: REST_BLOCKED_NO_MANA when current mana is below the
## cost, REST_BLOCKED_FULL when life and energy are already at maximum (resting would only
## waste mana), or "" when Rest is allowed. The mana reason wins when both apply.
static func get_rest_block_reason(player: Dictionary) -> String:
	if int(player.get("current_mana", 0)) < REST_MANA_COST:
		return REST_BLOCKED_NO_MANA
	var life_full := int(player.get("current_life", 0)) >= get_effective_max_life(player)
	var energy_full := int(player.get("current_energy", 0)) >= int(player.get("energy", 0))
	if life_full and energy_full:
		return REST_BLOCKED_FULL
	return ""

## Spends REST_MANA_COST mana to restore REST_LIFE_PERCENT of maximum life and
## REST_ENERGY_PERCENT of maximum energy (each capped at its maximum).
## Returns {"rested": false, "reason": <REST_BLOCKED_*>} when Rest is blocked (nothing changes),
## or {"rested": true, "life_restored", "energy_restored", "mana_spent", "message_key"} with
## the points really gained, so the UI can show the exact result.
static func rest(player: Dictionary) -> Dictionary:
	var reason := get_rest_block_reason(player)
	if reason != "":
		return {"rested": false, "reason": reason}
	var life_before := int(player.get("current_life", 0))
	var energy_before := int(player.get("current_energy", 0))
	player["current_mana"] = int(player.get("current_mana", 0)) - REST_MANA_COST
	_restore_energy(player, REST_ENERGY_PERCENT)
	_restore_life(player, REST_LIFE_PERCENT)
	return {
		"rested": true,
		"life_restored": int(player["current_life"]) - life_before,
		"energy_restored": int(player["current_energy"]) - energy_before,
		"mana_spent": REST_MANA_COST,
		"message_key": "COMBAT_REST",
	}

static func rest_with_mana(player: Dictionary) -> Dictionary:
	return rest(player)

## Applies a sanctuary: restores current life, energy and mana to SANCTUARY_RESTORE_PERCENT
## (100 %) of their maximum. It works every time the player enters a sanctuary, any number of
## times per run, so the location is never marked visited (a visited sanctuary would stop
## main.move_player() from applying the effect and would paint the map cell as an ordinary room).
static func apply_sanctuary(player: Dictionary) -> Dictionary:
	_restore_life(player, SANCTUARY_RESTORE_PERCENT)
	_restore_energy(player, SANCTUARY_RESTORE_PERCENT)
	_restore_mana(player, SANCTUARY_RESTORE_PERCENT)
	return {
		"sanctuary": true,
		"restore_percent": SANCTUARY_RESTORE_PERCENT,
		"message_key": "COMBAT_SANCTUARY",
	}

## Opens a treasure (quest location): spends ENERGY_QUEST_COST energy and marks it visited, then
## rolls a d20. On QUEST_SUCCESS_ROLL or more it grants QUEST_REWARD_EXPERIENCE run XP and
## restores QUEST_REWARD_ENERGY_PERCENT of maximum energy; otherwise the trap takes
## QUEST_FAILURE_DAMAGE life. The result reports the real amounts ("experience_gained",
## "energy_restored", "life_lost"), so the UI message states exactly what happened.
static func resolve_quest(player: Dictionary, location: Dictionary, quest_roll: float = -1.0) -> Dictionary:
	_consume_energy(player, ENERGY_QUEST_COST)
	location["visited"] = true
	var roll := _roll_twenty(quest_roll)
	if roll >= QUEST_SUCCESS_ROLL:
		var experience := QUEST_REWARD_EXPERIENCE
		_add_experience(player, experience)
		var energy_before := int(player.get("current_energy", 0))
		_restore_energy(player, QUEST_REWARD_ENERGY_PERCENT)
		return {
			"success": true,
			"experience_gained": experience,
			"energy_restored": int(player["current_energy"]) - energy_before,
			"message_key": "COMBAT_QUEST_SUCCESS",
		}

	_lose_life(player, QUEST_FAILURE_DAMAGE)
	return {
		"success": false,
		"player_damaged": true,
		"life_lost": QUEST_FAILURE_DAMAGE,
		"message_key": "COMBAT_QUEST_TRAP",
	}

static func restore_status_after_alive_exit(player: Dictionary) -> void:
	player["current_life"] = get_effective_max_life(player)
	player["current_energy"] = int(player.get("energy", 0))
	player["current_mana"] = int(player.get("mana", 0))
	player["current_armor"] = int(player.get("armor", 0))
	player["current_strength"] = int(player.get("strength", 0))
	player["current_speed"] = int(player.get("speed", 0))
	refresh_level_up_state(player)
	apply_reputation_progression(player)

static func restore_status(player: Dictionary) -> void:
	restore_status_after_alive_exit(player)
	discard_dungeon_experience(player)

## Maximum life the player would lose by dying right now: DEATH_MAX_LIFE_PENALTY_PERCENT of the
## current (already reduced) maximum life, rounded up, at least 1. Integer maths, so e.g. 30 max
## life costs exactly 3 (the old float maths turned 30 x 0.10 into 3.0000000000000004 and 4).
static func get_death_life_penalty(player: Dictionary) -> int:
	var current_max_life: int = get_effective_max_life(player)
	var rounded_up_penalty: int = (current_max_life * DEATH_MAX_LIFE_PENALTY_PERCENT + 99) / 100
	return maxi(1, rounded_up_penalty)

## Applies a dungeon death: the run XP is lost and maximum life drops by
## get_death_life_penalty() until the next level up (or the save is deleted when it reaches 0).
static func apply_death_sequel(player: Dictionary) -> Dictionary:
	discard_dungeon_experience(player)
	var current_max_life: int = get_effective_max_life(player)
	var sequel_amount: int = get_death_life_penalty(player)
	var reduced_life: int = current_max_life - sequel_amount
	player["life_sequel_active"] = true
	player["life_sequel_penalty"] = int(player.get("life_sequel_penalty", 0)) + sequel_amount
	if reduced_life <= 0:
		player["current_life"] = 0
		player["save_deleted"] = true
		return {"save_deleted": true, "message_key": "COMBAT_SAVE_DELETED"}
	player["current_life"] = reduced_life
	player["current_energy"] = int(player.get("energy", 0))
	player["current_mana"] = int(player.get("mana", 0))
	return {"save_deleted": false, "sequel_amount": sequel_amount, "message_key": "COMBAT_DEATH_SEQUEL"}

## Maximum life the player really has right now: the trained `life` stat minus the death penalty
## (`life_sequel_penalty`), which lasts until the next level up (DNG-35). Every heal is capped
## here, and the UI shows it as the maximum of the life bar and uses it for the low-life warning
## (DNG-46). The raw `life` stat is still the trained value (Level Up rows, save data).
static func get_effective_max_life(player: Dictionary) -> int:
	return maxi(0, int(player.get("life", 0)) - get_life_penalty(player))

## Maximum life currently lost to deaths, until the next level up; 0 when no penalty is active.
## The UI shows it as the "(max −N until level up)" hint beside the life bar (DNG-46).
static func get_life_penalty(player: Dictionary) -> int:
	return maxi(0, int(player.get("life_sequel_penalty", 0)))

## Starts a new fight with the monster at `location` (DNG-37): clears the count of armor block
## refunds, so every encounter allows ARMOR_BLOCK_REFUNDS_PER_FIGHT again (also when the player
## fled and comes back to the same monster). main.gd calls it when the player steps on a monster
## or fights a fled monster again; resuming a saved fight keeps the count.
static func start_fight(location: Dictionary) -> void:
	var monster: Variant = location.get("content", null)
	if monster is Dictionary:
		(monster as Dictionary).erase(ARMOR_BLOCK_REFUNDS_FIELD)

## True when `counter` (a resolve_attack() result of a monster attacking the player) was fully
## blocked by armour: a non-critical attack whose d20 roll did not beat the armour check of
## get_required_attack_roll() (the rules' "miss", logged as "bounced off your armor"), so it took
## no life. A dodge does not count: that attack beat the armour and the player's dodge roll avoided
## it. A critical always lands, so it is never a block.
static func is_armor_block(counter: Dictionary) -> bool:
	return bool(counter.get("miss", false)) and not bool(counter.get("critical", false)) and not bool(counter.get("hit", false))

## Armor block refund (DNG-37): when `counter` is an armour block (is_armor_block()) and the fight
## with `monster` has given fewer than ARMOR_BLOCK_REFUNDS_PER_FIGHT refunds, gives the player
## ARMOR_BLOCK_ENERGY_REFUND energy (never above the maximum energy). Returns the energy really
## recovered: 0 when it was not a block, the cap was reached or energy was already full (a refund
## of 0 does not use up one of the fight's refunds).
static func apply_armor_block_refund(player: Dictionary, monster: Dictionary, counter: Dictionary) -> int:
	if not is_armor_block(counter):
		return 0
	var refunds_given := int(monster.get(ARMOR_BLOCK_REFUNDS_FIELD, 0))
	if refunds_given >= ARMOR_BLOCK_REFUNDS_PER_FIGHT:
		return 0
	var energy_before := int(player.get("current_energy", 0))
	var recovered := mini(ARMOR_BLOCK_ENERGY_REFUND, int(player.get("energy", 0)) - energy_before)
	if recovered <= 0:
		return 0
	player["current_energy"] = energy_before + recovered
	monster[ARMOR_BLOCK_REFUNDS_FIELD] = refunds_given + 1
	return recovered

static func _roll_twenty(value: float) -> int:
	if value >= 0.0:
		return clampi(roundi(value), 1, 20)
	return randi_range(1, 20)

static func _ensure_monster_runtime_stats(monster: Dictionary) -> void:
	if not monster.has("max_life"):
		monster["max_life"] = int(monster.get("life", 1))
	if not monster.has("current_life"):
		monster["current_life"] = int(monster.get("life", monster.get("max_life", 1)))
	if not monster.has("life"):
		monster["life"] = int(monster.get("current_life", monster.get("max_life", 1)))
	if not monster.has("max_mana"):
		monster["max_mana"] = int(monster.get("mana", 0))
	if not monster.has("current_mana"):
		monster["current_mana"] = int(monster.get("mana", monster.get("max_mana", 0)))
	if not monster.has("strength"):
		monster["strength"] = int(monster.get("damage", 1))
	if not monster.has("speed"):
		monster["speed"] = 3
	if not monster.has("level"):
		monster["level"] = 1
	if not monster.has("attacks"):
		monster["attacks"] = [{"name": "Strike", "damage": int(monster.get("damage", 1)), "critical_threshold": 20, "critical_damage_percent": 100, "mana_cost": 0, "effects": []}]

static func _damage_actor(actor: Dictionary, amount: int) -> void:
	actor["current_life"] = int(actor.get("current_life", actor.get("life", 0))) - amount
	if actor.has("max_life"):
		actor["life"] = int(actor["current_life"])

static func _consume_energy(player: Dictionary, amount: int) -> void:
	player["current_energy"] = maxi(0, int(player.get("current_energy", 0)) - amount)

static func _consume_mana(actor: Dictionary, amount: int) -> void:
	actor["current_mana"] = maxi(0, int(actor.get("current_mana", 0)) - amount)

static func _restore_energy(player: Dictionary, percent: int) -> void:
	var maximum := int(player.get("energy", 0))
	var restored := int(player.get("current_energy", 0)) + roundi(float(maximum * percent) / 100.0)
	player["current_energy"] = mini(restored, maximum)

static func _restore_life(player: Dictionary, percent: int) -> void:
	var maximum := get_effective_max_life(player)
	var restored := int(player.get("current_life", 0)) + roundi(float(maximum * percent) / 100.0)
	player["current_life"] = mini(restored, maximum)

static func _restore_mana(player: Dictionary, percent: int) -> void:
	var maximum := int(player.get("mana", 0))
	var restored := int(player.get("current_mana", 0)) + roundi(float(maximum * percent) / 100.0)
	player["current_mana"] = mini(restored, maximum)

static func _lose_life(player: Dictionary, amount: int) -> void:
	player["current_life"] = int(player.get("current_life", 0)) - amount

static func _add_experience(player: Dictionary, amount: int) -> void:
	if bool(player.get("in_dungeon", false)):
		player["dungeon_experience"] = int(player.get("dungeon_experience", 0)) + amount
		return
	player["current_experience"] = int(player.get("current_experience", 0)) + amount

static func begin_dungeon_experience(player: Dictionary) -> void:
	player["in_dungeon"] = true
	player["dungeon_experience"] = 0

static func commit_dungeon_experience(player: Dictionary, completion_bonus: int = 0) -> int:
	var gained := int(player.get("dungeon_experience", 0)) + maxi(0, completion_bonus)
	player["current_experience"] = int(player.get("current_experience", 0)) + gained
	player["dungeon_experience"] = 0
	player["in_dungeon"] = false
	refresh_level_up_state(player)
	return gained

static func discard_dungeon_experience(player: Dictionary) -> void:
	player["dungeon_experience"] = 0
	player["in_dungeon"] = false

## True when the player can pay the energy and mana cost of `attack`, or of their first attack
## when `attack` is empty.
static func can_afford_attack(player: Dictionary, attack: Dictionary = {}) -> bool:
	var checked := attack if not attack.is_empty() else _get_first_attack(player, DEFAULT_PLAYER_ATTACK)
	return get_attack_block_reason(player, checked) == ""

## True when at least one of the player's unlocked attacks can be paid right now.
static func can_afford_any_attack(player: Dictionary) -> bool:
	for attack: Dictionary in get_unlocked_attacks(player):
		if get_attack_block_reason(player, attack) == "":
			return true
	return false

## Why the player cannot use `attack` right now: ATTACK_BLOCKED_NO_ENERGY when current energy is
## below its energy cost, ATTACK_BLOCKED_NO_MANA when current mana is below its mana cost, or ""
## when it can be paid. Energy wins when both apply.
static func get_attack_block_reason(player: Dictionary, attack: Dictionary) -> String:
	if int(player.get("current_energy", 0)) < int(attack.get("energy_cost", ENERGY_ATTACK_COST)):
		return ATTACK_BLOCKED_NO_ENERGY
	if int(player.get("current_mana", 0)) < int(attack.get("mana_cost", 0)):
		return ATTACK_BLOCKED_NO_MANA
	return ""

## Attacks the player can pick in a fight (DNG-25), in data order: every active "attack"
## ability whose level, class and simple-skill conditions the player meets (see
## get_available_player_abilities()). Derived from the level and class, so nothing new is
## saved and old saves get their attacks too. Falls back to the player's first attack when the
## data has none.
static func get_unlocked_attacks(player: Dictionary) -> Array[Dictionary]:
	var attacks: Array[Dictionary] = []
	for ability: Dictionary in get_available_player_abilities(player):
		if String(ability.get("type", "")) == ABILITY_TYPE_ATTACK and bool(ability.get("active", true)):
			attacks.append(ability)
	if attacks.is_empty():
		attacks.append(_get_first_attack(player, DEFAULT_PLAYER_ATTACK))
	return attacks

## The unlocked attack with id `attack_id`, or {} when the player has not unlocked it.
static func get_unlocked_attack(player: Dictionary, attack_id: String) -> Dictionary:
	for attack: Dictionary in get_unlocked_attacks(player):
		if String(attack.get("id", "")) == attack_id:
			return attack
	return {}

# --- Class passives (DNG-56) -----------------------------------------------------------------

## Passive abilities the player has right now: every "passive" ability whose level, class and
## simple-skill conditions the player meets (see get_available_player_abilities()). Derived from
## level and class like get_unlocked_attacks(), so old saves get them too. Monsters (no class)
## and players without a class have none.
static func get_active_passives(player: Dictionary) -> Array[Dictionary]:
	var passives: Array[Dictionary] = []
	if String(player.get("selected_class", "")) == "":
		return passives  # Every passive needs a class: skip loading the data (monsters, low levels).
	for ability: Dictionary in get_available_player_abilities(player):
		if String(ability.get("type", "")) == ABILITY_TYPE_PASSIVE:
			passives.append(ability)
	return passives

## Total PASSIVE_AMOUNT_FIELD of the player's active passives with the effect `effect_id`
## (PASSIVE_EFFECT_*), or 0 when none applies.
static func get_passive_amount(player: Dictionary, effect_id: String) -> int:
	var amount := 0
	for passive: Dictionary in get_active_passives(player):
		if _get_effect_ids(passive).has(effect_id):
			amount += maxi(0, int(passive.get(PASSIVE_AMOUNT_FIELD, 0)))
	return amount

## Data name of the player's active passive with `effect_id` ("Mana Shell"), or "" without one.
## The UI translates it with LocalizedNames.ability() for its messages.
static func get_passive_name(player: Dictionary, effect_id: String) -> String:
	for passive: Dictionary in get_active_passives(player):
		if _get_effect_ids(passive).has(effect_id):
			return String(passive.get("name", ""))
	return ""

## Applies the passives that trigger at the end of a fight round to `player` and records what
## they really gave in `round_result` (an attack_monster() result):
## - "passive_mana_restored": Mana Shell mana after every round (capped at maximum mana);
## - "passive_energy_restored": Quick Hands energy when the round won the fight (capped at
##   maximum energy).
## Both are 0 when the passive is missing or the stat was already full.
static func _apply_round_passives(player: Dictionary, round_result: Dictionary) -> void:
	round_result["passive_mana_restored"] = _recover_stat(player, "mana", get_passive_amount(player, PASSIVE_EFFECT_MANA_RECOVERY))
	var energy_amount := get_passive_amount(player, PASSIVE_EFFECT_ENERGY_RECOVERY) if bool(round_result.get("monster_defeated", false)) else 0
	round_result["passive_energy_restored"] = _recover_stat(player, "energy", energy_amount)

## Adds `amount` to `current_<stat_name>`, capped at the `stat_name` maximum, and returns the
## points really added (0 when already full or `amount` <= 0).
static func _recover_stat(player: Dictionary, stat_name: String, amount: int) -> int:
	if amount <= 0:
		return 0
	var current_key := "current_%s" % stat_name
	var before := int(player.get(current_key, 0))
	player[current_key] = maxi(before, mini(before + amount, int(player.get(stat_name, 0))))
	return int(player[current_key]) - before

static func _get_first_attack(actor: Dictionary, fallback: Dictionary) -> Dictionary:
	var attacks: Array = actor.get("attacks", [])
	if attacks.is_empty():
		return fallback.duplicate(true)
	return (attacks[0] as Dictionary).duplicate(true)

static func _get_monster_attack(monster: Dictionary, fallback: Dictionary, preferred_index: int = -1) -> Dictionary:
	var attacks: Array = monster.get("attacks", [])
	if attacks.is_empty():
		return fallback.duplicate(true)

	var affordable_attacks: Array[Dictionary] = []
	var current_mana: int = int(monster.get("current_mana", monster.get("mana", 0)))
	for attack: Variant in attacks:
		if attack is Dictionary and int((attack as Dictionary).get("mana_cost", 0)) <= current_mana:
			affordable_attacks.append((attack as Dictionary).duplicate(true))

	if affordable_attacks.is_empty():
		return fallback.duplicate(true)
	if preferred_index >= 0 and preferred_index < affordable_attacks.size():
		return affordable_attacks[preferred_index].duplicate(true)
	return affordable_attacks[randi_range(0, affordable_attacks.size() - 1)].duplicate(true)

static func _get_effect_ids(attack: Dictionary) -> Array[String]:
	var effect_ids: Array[String] = []
	if attack.has("effects") and attack["effects"] is Array:
		for effect_id: Variant in attack["effects"]:
			effect_ids.append(String(effect_id))
	return effect_ids

static func _load_dictionary_array(path: String, fallback: Array) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if FileAccess.file_exists(path):
		var content: String = FileAccess.get_file_as_string(path)
		var parsed: Variant = JSON.parse_string(content)
		if parsed is Array:
			for item: Variant in parsed:
				if item is Dictionary:
					items.append((item as Dictionary).duplicate(true))
	if items.is_empty():
		for fallback_item: Variant in fallback:
			if fallback_item is Dictionary:
				items.append((fallback_item as Dictionary).duplicate(true))
	return items

static func _get_points_per_level(player: Dictionary) -> int:
	var player_class := get_player_class(String(player.get("selected_class", "")))
	if player_class.has("progression") and player_class["progression"] is Dictionary:
		var progression := player_class["progression"] as Dictionary
		return maxi(1, int(progression.get("points_per_level", LEVEL_UP_POINTS)))
	return LEVEL_UP_POINTS

static func _get_class_automatic_increments_for_level(player: Dictionary, level: int) -> Dictionary:
	var increments: Dictionary = {}
	var player_class := get_player_class(String(player.get("selected_class", "")))
	if player_class.is_empty() or not player_class.has("progression") or not player_class["progression"] is Dictionary:
		return increments
	var progression := player_class["progression"] as Dictionary
	var cadence: int = int(progression.get("automatic_increment_every", 0))
	if cadence <= 0 or level % cadence != 0:
		return increments
	if progression.has("automatic_increments") and progression["automatic_increments"] is Dictionary:
		for stat_variant: Variant in (progression["automatic_increments"] as Dictionary).keys():
			var stat_key := String(stat_variant)
			if STAT_GROWTH.has(stat_key):
				increments[stat_key] = int((progression["automatic_increments"] as Dictionary)[stat_key])
	return increments

static func _apply_stat_increments(player: Dictionary, increments: Dictionary, in_dungeon: bool) -> void:
	for stat_variant: Variant in increments.keys():
		var stat_key := String(stat_variant)
		if not STAT_GROWTH.has(stat_key):
			continue
		_apply_stat_increase(player, stat_key, int(STAT_GROWTH[stat_key]) * int(increments[stat_key]), in_dungeon)

static func _apply_stat_increase(player: Dictionary, stat_name: String, increase: int, in_dungeon: bool) -> void:
	player[stat_name] = int(player.get(stat_name, 0)) + increase
	if not in_dungeon:
		player["current_%s" % stat_name] = int(player.get("current_%s" % stat_name, player.get(stat_name, 0))) + increase

## Ends the death penalty on a level up: maximum life is back to the trained `life` stat, and
## current life rises by the maximum life just regained (capped at the new maximum), so a hero
## at 18/18 with a 2 point penalty reads 20/20 afterwards instead of 18/20 (DNG-53 g).
static func _clear_life_sequel(player: Dictionary) -> void:
	if bool(player.get("life_sequel_active", false)):
		var restored_max_life := get_life_penalty(player)
		player["life_sequel_active"] = false
		player["life_sequel_penalty"] = 0
		var current_life := int(player.get("current_life", 0))
		var raised_life := mini(current_life + restored_max_life, get_effective_max_life(player))
		player["current_life"] = maxi(current_life, raised_life)  # never lowers life

static func _class_requirement_is_satisfied(player: Dictionary, ability: Dictionary) -> bool:
	if not ability.has("class_requirements") or not ability["class_requirements"] is Array:
		return true
	var required_classes := ability["class_requirements"] as Array
	if required_classes.is_empty():
		return true
	var selected_class := String(player.get("selected_class", ""))
	for required_class: Variant in required_classes:
		if String(required_class) == selected_class:
			return true
	return false

static func _get_simple_ability_key(ability: Dictionary) -> String:
	var group := String(ability.get("simple_skill_group", ""))
	if group != "":
		return group
	if bool(ability.get("simple", false)):
		return "level_%s" % str(int(ability.get("unlock_level", 1)))
	return ""

## Armour counted in a fight roll: the actor's armour plus Shield Wall (DNG-56) for a Knight
## from level 10. Only fight rolls read it, so the bonus exists only during fights.
static func _get_armor(actor: Dictionary) -> int:
	return int(actor.get("current_armor", actor.get("armor", 0))) + get_passive_amount(actor, PASSIVE_EFFECT_ARMOR_BOOST)

static func _get_strength(actor: Dictionary) -> int:
	return int(actor.get("current_strength", actor.get("strength", 0)))

static func _get_speed(actor: Dictionary) -> int:
	return int(actor.get("current_speed", actor.get("speed", 0)))

static func _get_effective_attribute(value: int) -> int:
	return floori(float(maxi(0, value)) / ATTRIBUTE_SCALE_DIVISOR)

static func _is_depleted(player: Dictionary) -> bool:
	return int(player.get("current_life", 0)) <= 0 or int(player.get("current_energy", 0)) <= 0
