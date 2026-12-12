extends Control

const SaveGame := preload("res://scripts/save_game.gd")
const SettingsStore := preload("res://scripts/settings_store.gd")
const UiTheme := preload("res://scripts/ui_theme.gd")
const AdSlotConfig := preload("res://scripts/ad_slot_config.gd")
## AdMob banner and UMP consent (DNG-22): opens/collapses the ad slot and shows the banner.
const AdBanner := preload("res://scripts/ad_banner.gd")
const LocalizedNames := preload("res://scripts/localized_names.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
## Canonical stat order shared by every stat list on screen (DNG-19).
const StatOrder := preload("res://scripts/stat_order.gd")
const Tutorial := preload("res://scripts/tutorial.gd")
## Fight feedback (DNG-13): plain-language log entries, the log widget and floating numbers.
const CombatFeedback := preload("res://scripts/combat_feedback.gd")
const FightLog := preload("res://scripts/fight_log.gd")
const TextWrap := preload("res://scripts/text_wrap.gd")
## One button per unlocked attack in the encounter, above Flee (DNG-25).
const AttackButtons := preload("res://scripts/attack_buttons.gd")
const DamageNumbers := preload("res://scripts/damage_numbers.gd")
## Shortest known path back to the entrance and the energy it needs (DNG-29).
const DungeonPaths := preload("res://scripts/dungeon_paths.gd")

const LOCALE_ENGLISH := "en"
const LOCALE_SPANISH := "es"

const START_GAME_KEY := "MENU_START_GAME"
const LOAD_GAME_KEY := "MENU_LOAD_GAME"
const SETTINGS_KEY := "MENU_SETTINGS"
const CHARACTER_PLACEHOLDER_KEY := "NEW_GAME_CHARACTER_PLACEHOLDER"
const EXPLORE_DUNGEON_KEY := "NEW_GAME_EXPLORE_DUNGEON"
const CHALLENGE_DUNGEON_KEY := "NEW_GAME_CHALLENGE_DUNGEON"
const MANAGE_EQUIPMENT_KEY := "NEW_GAME_MANAGE_EQUIPMENT"
const SHOP_KEY := "NEW_GAME_SHOP"
const EXIT_KEY := "NEW_GAME_EXIT"
## Rest button label with its mana cost ("Rest · 5 mana").
const REST_KEY := "EXPLORE_REST_WITH_COST"
## Parts of the result line after resting, with the real points gained and spent (DNG-16). Each
## part is shown only when its amount is not zero (DNG-52), joined by REST_RESULT_SEPARATOR:
## "+3 life, +2 energy, −5 mana", or "+2 energy, −5 mana" when life was already full.
const REST_RESULT_LIFE_KEY := "EXPLORE_REST_RESULT_LIFE"
const REST_RESULT_ENERGY_KEY := "EXPLORE_REST_RESULT_ENERGY"
const REST_RESULT_MANA_KEY := "EXPLORE_REST_RESULT_MANA"
const REST_RESULT_SEPARATOR := ", "
## Reasons shown inside the Rest button while it is disabled, by CombatRules.REST_BLOCKED_* reason.
const REST_BLOCKED_KEYS := {
	CombatRules.REST_BLOCKED_NO_MANA: "EXPLORE_REST_NEEDS_MANA",
	CombatRules.REST_BLOCKED_FULL: "EXPLORE_REST_NOT_NEEDED",
}
const RETREAT_KEY := "EXPLORE_RETREAT"
## Collect Treasure button label with its energy cost ("Collect Treasure · 1 energy", DNG-52),
## like the Rest button shows its mana cost.
const COLLECT_TREASURE_KEY := "EXPLORE_COLLECT_TREASURE_WITH_COST"
const FLEE_KEY := "ENCOUNTER_FLEE"
const PLAYER_TITLE_KEY := "ENCOUNTER_PLAYER"
const ALLOCATION_TITLE_KEY := "LEVEL_ALLOCATION_TITLE"
const ALLOCATION_REMAINING_KEY := "LEVEL_ALLOCATION_REMAINING"
const ALLOCATION_CONFIRM_KEY := "LEVEL_ALLOCATION_CONFIRM"
const ALLOCATION_BACK_KEY := "LEVEL_ALLOCATION_BACK"
const ALLOCATION_NO_POINTS_KEY := "LEVEL_ALLOCATION_NO_POINTS"
const CLASS_CHOICE_TITLE_KEY := "LEVEL_CLASS_CHOICE_TITLE"
const PROGRESSION_PENDING_KEY := "LEVEL_PROGRESSION_PENDING"
const DUNGEON_ENERGY_DEPLETED_KEY := "DUNGEON_ENERGY_DEPLETED"
const DUNGEON_LIFE_DEPLETED_KEY := "DUNGEON_LIFE_DEPLETED"
## Line added to a depletion result stating how much provisional dungeon experience was lost.
const DUNGEON_EXPERIENCE_LOST_KEY := "DUNGEON_EXPERIENCE_LOST"
## One-time low-energy warning shown during a run (title, and message with energy / run XP).
const LOW_ENERGY_TITLE_KEY := "LOW_ENERGY_TITLE"
const LOW_ENERGY_MESSAGE_KEY := "LOW_ENERGY_MESSAGE"
## Variant used when the run has not earned dungeon experience yet (nothing to lose but the run).
const LOW_ENERGY_MESSAGE_NO_EXPERIENCE_KEY := "LOW_ENERGY_MESSAGE_NO_EXPERIENCE"
## Opening sentence of the low-energy warning with the energy left ({amount}), and its singular
## variant for exactly 1 ("Te queda 1 de energía.", DNG-52).
const LOW_ENERGY_LEFT_KEY := "LOW_ENERGY_LEFT"
const LOW_ENERGY_LEFT_ONE_KEY := "LOW_ENERGY_LEFT_ONE"
## Delay before a run-safety warning (low energy, low life, turn back) when a short feedback
## overlay (0.8 s) is still visible.
const LOW_ENERGY_WARNING_DELAY_SECONDS := 0.85
## The warning fires when current energy drops to this percentage of maximum energy or below.
const LOW_ENERGY_WARNING_PERCENT := 25
## Flag stored in the dungeon dictionary (saved with the run) so the warning shows once per run.
const LOW_ENERGY_WARNED_FLAG := "low_energy_warned"
## One-time low-life warning (DNG-31): title, and message with the life left / run XP at risk
## (named placeholders {life}, {experience}).
const LOW_LIFE_TITLE_KEY := "LOW_LIFE_TITLE"
const LOW_LIFE_MESSAGE_KEY := "LOW_LIFE_MESSAGE"
## Variant used when the run has not earned run XP yet.
const LOW_LIFE_MESSAGE_NO_EXPERIENCE_KEY := "LOW_LIFE_MESSAGE_NO_EXPERIENCE"
## Variant used when the next death would take maximum life to 0 and delete the save (DNG-38):
## it says plainly that the hero would be lost (placeholder {life}).
const LOW_LIFE_MESSAGE_LAST_LIFE_KEY := "LOW_LIFE_MESSAGE_LAST_LIFE"
## Variants of LOW_LIFE_MESSAGE / LOW_LIFE_MESSAGE_NO_EXPERIENCE used when a death penalty is
## already active (DNG-55): like the abandon dialog they also state the resulting total,
## "... and 2 more maximum life (−6 in total) until you level up." ({penalty}, {total}).
const LOW_LIFE_MESSAGE_WITH_TOTAL_KEY := "LOW_LIFE_MESSAGE_WITH_TOTAL"
const LOW_LIFE_MESSAGE_NO_EXPERIENCE_WITH_TOTAL_KEY := "LOW_LIFE_MESSAGE_NO_EXPERIENCE_WITH_TOTAL"
## Opening sentence of every low-life warning with the life left ({amount}), and its singular
## variant for exactly 1 ("Te queda 1 de vida.", DNG-52).
const LOW_LIFE_LEFT_KEY := "LOW_LIFE_LEFT"
const LOW_LIFE_LEFT_ONE_KEY := "LOW_LIFE_LEFT_ONE"
## Advice line of the low-life warning when Rest can be used right now.
const LOW_LIFE_ADVICE_REST_KEY := "LOW_LIFE_ADVICE_REST"
## Advice line of the low-life warning when Rest is not affordable (not enough mana).
const LOW_LIFE_ADVICE_NO_REST_KEY := "LOW_LIFE_ADVICE_NO_REST"
## The low-life warning fires when current life drops to this percentage of maximum life or below
## (the maximum after any death penalty, CombatRules.get_effective_max_life(), DNG-46).
const LOW_LIFE_WARNING_PERCENT := 30
## Flag stored in the dungeon dictionary (saved with the run) so the low-life warning shows once.
const LOW_LIFE_WARNED_FLAG := "low_life_warned"
## One-time "turn back now" warning (DNG-29): title, and message with the energy needed to get
## out, the energy left and the run XP at risk ({cost}, {energy}, {experience}).
const TURN_BACK_TITLE_KEY := "TURN_BACK_TITLE"
const TURN_BACK_MESSAGE_KEY := "TURN_BACK_MESSAGE"
## Variant used when the run has not earned run XP yet.
const TURN_BACK_MESSAGE_NO_EXPERIENCE_KEY := "TURN_BACK_MESSAGE_NO_EXPERIENCE"
## Flag stored in the dungeon dictionary (saved with the run) so "turn back now" shows once.
const TURN_BACK_WARNED_FLAG := "turn_back_warned"
## Safety margin, in steps, between the energy left and the energy needed to get out. At or
## under it the return cost turns to the warning colour and "turn back now" is shown.
const RETURN_COST_MARGIN_STEPS := 2
## Retreat caption away from the entrance with the way back: "Retreat at the green entrance:
## 6 steps · 7 energy" ({steps}, {energy}); the singular variant is used for one step.
const RETURN_COST_KEY := "EXPLORE_RETURN_COST"
const RETURN_COST_ONE_STEP_KEY := "EXPLORE_RETURN_COST_ONE_STEP"
## Colour of the return cost caption while energy is within the safety margin of the cost.
## A lighter UiTheme.DANGER, so the small caption stays readable on the dark background.
const RETURN_COST_WARNING_COLOR := Color("e2735a")
## Taps that arrive this soon after a screen, modal or overlay change are ignored, so a fast
## second tap meant for the previous screen cannot trigger a button on the new one (DNG-9).
const SCREEN_CHANGE_INPUT_COOLDOWN_MSEC := 300
const FIGHT_VICTORY_TITLE_KEY := "FIGHT_VICTORY_TITLE"
const FIGHT_VICTORY_DEFEATED_KEY := "FIGHT_VICTORY_DEFEATED"
const FIGHT_VICTORY_EXPERIENCE_KEY := "FIGHT_VICTORY_EXPERIENCE"
const FIGHT_VICTORY_RUN_TOTAL_KEY := "FIGHT_VICTORY_RUN_TOTAL"
## Victory line when Quick Hands gave energy for the win (DNG-56): "Quick Hands: +1 energy.".
const FIGHT_VICTORY_PASSIVE_ENERGY_KEY := "FIGHT_VICTORY_PASSIVE_ENERGY"
const MONSTER_INFO_KEY := "ENCOUNTER_MONSTER_INFO"
const MONSTER_ATTACKS_TITLE_KEY := "ENCOUNTER_MONSTER_ATTACKS_TITLE"
const MONSTER_ATTACK_LINE_KEY := "ENCOUNTER_MONSTER_ATTACK_LINE"
const SETTINGS_TITLE_KEY := "SETTINGS_TITLE"
const SETTINGS_LANGUAGE_KEY := "SETTINGS_LANGUAGE"
const SETTINGS_ENGLISH_KEY := "SETTINGS_ENGLISH"
const SETTINGS_SPANISH_KEY := "SETTINGS_SPANISH"
const SETTINGS_BACK_KEY := "SETTINGS_BACK"
const COMING_SOON_KEY := "COMING_SOON"
const CONFIRM_NEW_GAME_TITLE_KEY := "CONFIRM_NEW_GAME_TITLE"
const CONFIRM_NEW_GAME_MESSAGE_KEY := "CONFIRM_NEW_GAME_MESSAGE"
const CONFIRM_EXIT_TITLE_KEY := "CONFIRM_EXIT_TITLE"
const CONFIRM_EXIT_MESSAGE_KEY := "CONFIRM_EXIT_MESSAGE"
## Accept label of the hub Exit confirmation ("Exit"), so the button names the action.
const CONFIRM_EXIT_ACCEPT_KEY := "CONFIRM_EXIT_ACCEPT"
## Level Up Back with staged (unconfirmed) points: "Discard changes?" (DNG-11).
const CONFIRM_DISCARD_TITLE_KEY := "CONFIRM_DISCARD_TITLE"
const CONFIRM_DISCARD_MESSAGE_KEY := "CONFIRM_DISCARD_MESSAGE"
const CONFIRM_DISCARD_ACCEPT_KEY := "CONFIRM_DISCARD_ACCEPT"
const CONFIRM_ACCEPT_KEY := "CONFIRM_ACCEPT"
const CONFIRM_CANCEL_KEY := "CONFIRM_CANCEL"
const RESULT_CONTINUE_KEY := "RESULT_CONTINUE"
const RESULT_COMPLETED_TITLE_KEY := "RESULT_COMPLETED_TITLE"
## Dungeon-complete reward line ({total} level XP, {reputation}) and the line that explains the
## level XP as run XP plus the completion bonus ({run}, {bonus}, {per_monster}, DNG-52).
const DUNGEON_COMPLETED_REWARDS_KEY := "DUNGEON_COMPLETED_REWARDS"
const DUNGEON_COMPLETED_XP_BREAKDOWN_KEY := "DUNGEON_COMPLETED_XP_BREAKDOWN"
const RESULT_RETREATED_TITLE_KEY := "RESULT_RETREATED_TITLE"
const RESULT_RETREATED_MESSAGE_KEY := "RESULT_RETREATED_MESSAGE"
## Retreat result line with the dungeon experience banked by retreating ("You kept +47 experience").
const RESULT_RETREATED_KEPT_KEY := "RESULT_RETREATED_KEPT"
## Retreat result line when the run earned no experience, so the summary never says "+0".
const RESULT_RETREATED_NOTHING_KEPT_KEY := "RESULT_RETREATED_NOTHING_KEPT"
## Retreat result line with the total experience and what is missing for the next level.
const RESULT_RETREATED_PROGRESS_KEY := "RESULT_RETREATED_PROGRESS"
## Retreat result line when the total experience already reaches the next level.
const RESULT_RETREATED_LEVEL_READY_KEY := "RESULT_RETREATED_LEVEL_READY"
## Reason shown under the Retreat button while it is disabled (the player is not on the entrance).
const RETREAT_BLOCKED_KEY := "EXPLORE_RETREAT_ENTRANCE_ONLY"
## Fixed height of the Retreat reason caption: one CaptionLabel line, reserved even when empty.
const RETREAT_HINT_HEIGHT := 18
## Font size of the Rest reason caption drawn inside the bottom of the Rest button (DNG-36), and
## of the monsters-left chip (DNG-34).
const ACTION_HINT_FONT_SIZE := UiTheme.FONT_STAT
## Height of the Rest reason caption inside the Rest button: one ACTION_HINT_FONT_SIZE line.
const REST_HINT_HEIGHT := 17
## Space between the Rest reason caption and the bottom border of the Rest button.
const REST_HINT_BOTTOM_GAP := 4
## Hub actions that are not implemented yet (Challenge Dungeon, Shop) are hidden until they are
## ready (DNG-36). Set to true to show them again, disabled and marked Coming Soon.
const SHOW_COMING_SOON_ACTIONS := false
## Exploration HUD counter of the monsters still alive: "Monsters left: N" (DNG-34).
const MONSTERS_LEFT_KEY := "HUD_MONSTERS_LEFT"
## StatHelp topic opened by tapping the counter: how a dungeon is completed.
const MONSTERS_LEFT_HELP_TOPIC := "monsters_left"
## Height of the monsters-left chip. It sits on the top edge of the HUD card, half above it, so
## it uses the card's existing top margin and adds no height to the HUD (the map keeps its size).
const MONSTERS_LEFT_CHIP_HEIGHT := 20
## Distance from the right edge of the HUD card to the chip (clear of the rounded corner).
const MONSTERS_LEFT_CHIP_INSET := 16
const RESULT_ENDED_TITLE_KEY := "RESULT_ENDED_TITLE"
const RESULT_DEFEAT_TITLE_KEY := "RESULT_DEFEAT_TITLE"
const RESULT_GAME_OVER_TITLE_KEY := "RESULT_GAME_OVER_TITLE"
const HUB_LEVEL_KEY := "HUB_LEVEL"
const AD_PLACEHOLDER_KEY := "AD_PLACEHOLDER"
const MONSTER_INFO_CLOSE_KEY := "ENCOUNTER_MONSTER_INFO_CLOSE"
const CONFIRM_QUIT_TITLE_KEY := "CONFIRM_QUIT_TITLE"
const CONFIRM_QUIT_MESSAGE_KEY := "CONFIRM_QUIT_MESSAGE"
## Backdrop of the run results (dungeon completed, expedition ended, defeat): almost opaque,
## the screen behind them no longer matters.
const RESULT_SCRIM_COLOR := Color(UiTheme.BACKGROUND, 0.96)
## Backdrop of the run-safety warnings (low life, low energy, turn back): the same dim as the
## confirmation dialogs, so the map stays visible behind them (DNG-55). They reused the result
## backdrop before, which showed the "Low life" dialog over an almost black screen.
const RUN_WARNING_SCRIM_COLOR := UiTheme.SCRIM
const CONFIRM_ABANDON_TITLE_KEY := "CONFIRM_ABANDON_TITLE"
const CONFIRM_ABANDON_MESSAGE_KEY := "CONFIRM_ABANDON_MESSAGE"
const RESULT_ABANDONED_MESSAGE_KEY := "RESULT_ABANDONED_MESSAGE"
## Abandoning counts as a death (DNG-54): accept label of the abandon dialog, and the message
## used instead of CONFIRM_ABANDON_MESSAGE ({experience}, {penalty}) when that death would take
## maximum life to 0 and delete the save.
const CONFIRM_ABANDON_ACCEPT_KEY := "CONFIRM_ABANDON_ACCEPT"
const CONFIRM_ABANDON_MESSAGE_LAST_LIFE_KEY := "CONFIRM_ABANDON_MESSAGE_LAST_LIFE"
## Abandon message when a death penalty is already active (DNG-55): it also states the resulting
## total, "... and 8 more maximum life (−12 in total) until you level up." ({experience},
## {penalty}, {total}).
const CONFIRM_ABANDON_MESSAGE_WITH_TOTAL_KEY := "CONFIRM_ABANDON_MESSAGE_WITH_TOTAL"
## Explore with unspent level points (DNG-53 b): title, message ({points}) and its one-point
## variant, Spend (opens Progression) and Explore anyway (starts the run) button labels.
const CONFIRM_UNSPENT_POINTS_TITLE_KEY := "CONFIRM_UNSPENT_POINTS_TITLE"
const CONFIRM_UNSPENT_POINTS_MESSAGE_KEY := "CONFIRM_UNSPENT_POINTS_MESSAGE"
const CONFIRM_UNSPENT_POINTS_MESSAGE_ONE_KEY := "CONFIRM_UNSPENT_POINTS_MESSAGE_ONE"
const CONFIRM_UNSPENT_POINTS_SPEND_KEY := "CONFIRM_UNSPENT_POINTS_SPEND"
const CONFIRM_UNSPENT_POINTS_EXPLORE_KEY := "CONFIRM_UNSPENT_POINTS_EXPLORE"
## Exploration feedback line after a successful flee: how to fight that monster again (DNG-53 c).
const FLED_MESSAGE_KEY := "EXPLORE_FLED_MESSAGE"
## Hub warning line shown while the next death (or abandon) would delete the save (DNG-53 e).
const HUB_LAST_LIFE_WARNING_KEY := "HUB_LAST_LIFE_WARNING"
const CANNOT_AFFORD_ATTACK_KEY := "ENCOUNTER_CANNOT_AFFORD_ATTACK"
## Reasons shown inside a disabled attack button (DNG-25), by CombatRules.ATTACK_BLOCKED_* reason,
## each with the missing cost: "Needs 2 energy", "Needs 3 mana".
const ATTACK_BLOCKED_KEYS := {
	CombatRules.ATTACK_BLOCKED_NO_ENERGY: "ENCOUNTER_ATTACK_NEEDS_ENERGY",
	CombatRules.ATTACK_BLOCKED_NO_MANA: "ENCOUNTER_ATTACK_NEEDS_MANA",
}
## Accuracy note on the cost line of an attack with an accuracy bonus: "-25% dodge".
const ATTACK_ACCURACY_KEY := "ENCOUNTER_ATTACK_ACCURACY"
## Cost-line note of an armour-piercing attack: "−10 armor" / "−10 armadura" (DNG-39).
const ATTACK_PIERCING_KEY := "ENCOUNTER_ATTACK_PIERCING"
## Main menu branding: translated game title and the logo drawn above the menu buttons.
const GAME_TITLE_KEY := "GAME_TITLE"
const GAME_LOGO_ASSET := "res://assets/ui/logo.svg"
## Encounter header "<monster> Lv. <level>" and the name used when a monster has none.
const MONSTER_NAME_LEVEL_KEY := "ENCOUNTER_MONSTER_NAME_LEVEL"
const FALLBACK_MONSTER_NAME_KEY := "ENCOUNTER_MONSTER"
## Smallest font the encounter monster name may shrink to so it stays on one line (DNG-48).
const MONSTER_NAME_MIN_FONT_SIZE := 14
## Non-breaking space: keeps "Nv. 25" / "Lv. 25" together when the monster name has to wrap.
const NO_BREAK_SPACE := "\u00a0"
## Space between the stat rows of the fight panels: tighter than elsewhere so the encounter with
## the penalty hint, four attacks and a long name still fits a phone screen (DNG-48).
const ENCOUNTER_STAT_SEPARATION := 3
## Tooltips of the D-pad arrow buttons (visible on hover with a mouse).
const DIRECTION_TOOLTIP_KEYS := {
	"left": "DIRECTION_LEFT",
	"right": "DIRECTION_RIGHT",
	"up": "DIRECTION_UP",
	"down": "DIRECTION_DOWN",
}
## Settings button that reopens the "how to play" tutorial.
const SETTINGS_HOW_TO_PLAY_KEY := "SETTINGS_HOW_TO_PLAY"
## Settings button that opens Google's privacy options form (shown only when UMP requires it).
const SETTINGS_PRIVACY_OPTIONS_KEY := "SETTINGS_PRIVACY_OPTIONS"
## Treasure result lines; they take the real amounts as {xp}, {energy} and {life} (DNG-32).
const TREASURE_SUCCESS_KEY := "COMBAT_QUEST_SUCCESS"
const TREASURE_TRAP_KEY := "COMBAT_QUEST_TRAP"
## Level Up stat guide: card title and the "+N per point" growth line of each stat.
const ALLOCATION_GUIDE_TITLE_KEY := "LEVEL_ALLOCATION_GUIDE_TITLE"
const ALLOCATION_GUIDE_GROWTH_KEY := "LEVEL_ALLOCATION_GUIDE_GROWTH"
## Progression hints (DNG-15): where the starting points come from, how many points each level
## gives and when the class choice unlocks. Shown on Level Up and under the hub level.
const LEVEL_HINT_START_POINTS_KEY := "LEVEL_HINT_START_POINTS"
const LEVEL_HINT_LEVEL_POINTS_KEY := "LEVEL_HINT_LEVEL_POINTS"
const LEVEL_HINT_CLASS_UNLOCK_KEY := "LEVEL_HINT_CLASS_UNLOCK"
const HUB_HINT_START_POINTS_KEY := "HUB_HINT_START_POINTS"
const HUB_HINT_CLASS_READY_KEY := "HUB_HINT_CLASS_READY"
## Stats that take level-up points (allocation rows and stat guide). Like every stat list
## below, it says which stats a screen shows; the display order always comes from
## StatOrder.CANONICAL through StatOrder.select() (DNG-19).
const ALLOCATABLE_STATS := ["life", "energy", "mana", "armor", "strength", "speed"]
## Space (px) between the Level Up list (rows, life penalty hint) and its vertical scrollbar (DNG-55).
const ALLOCATION_SCROLLBAR_GAP := 10
const DIRECTION_ICON_PATHS := {
	"left": "res://assets/icons/arrow_left.svg",
	"right": "res://assets/icons/arrow_right.svg",
	"up": "res://assets/icons/arrow_up.svg",
	"down": "res://assets/icons/arrow_down.svg",
}
const MAP_CELL_MIN := 24
const MAP_CELL_MAX := 64
## Grid offset (column, row) of each movement direction; shared by the D-pad and map cell taps.
const DIRECTION_OFFSETS := {
	"left": Vector2i(-1, 0),
	"right": Vector2i(1, 0),
	"up": Vector2i(0, -1),
	"down": Vector2i(0, 1),
}
## Metadata key on each rendered map cell holding its dungeon coordinates as Vector2i(column, row).
const MAP_CELL_COORDINATES_META := &"map_coordinates"
## Smallest tap target of a map cell next to the player (DNG-20). Cells smaller than this on
## narrow or short screens still react to taps this far around their centre.
const MAP_CELL_TAP_TARGET_MIN := UiTheme.TOUCH_MIN
## Map cell coordinates that mean "no cell" (a tap that is on no map cell).
const NO_MAP_CELL := Vector2i(-1, -1)
## Default pause in seconds between the steps of a walk to a tapped map cell (DNG-33), long
## enough to see each step. It seeds map_walk_step_seconds, which tests set to 0.
const MAP_WALK_STEP_SECONDS := 0.15
## Feedback line text when the tapped map cell is a wall the player has seen (DNG-33).
const MAP_TAP_WALL_KEY := "MAP_TAP_WALL"
## Feedback line text when no known walkable path leads to the tapped map cell (DNG-33).
const MAP_TAP_UNREACHABLE_KEY := "MAP_TAP_UNREACHABLE"
## Name of the brick pattern node drawn over seen walls (read by the tests).
const WALL_PATTERN_NODE_NAME := "WallPattern"
const MAP_FRAME_PADDING := 8
const LOCATION_COLOR_UNSEEN := Color(0.043, 0.031, 0.024, 1.0)
const LOCATION_COLOR_ENTRANCE := Color(0.2, 0.7, 0.38, 1.0)
## Light green of the ring inside the entrance cell and of the arrow pointing to an off-map entrance.
const ENTRANCE_HIGHLIGHT_COLOR := Color("a6f7bd")
## Icon of the arrow drawn at the map edge toward an entrance outside the visible window. It points
## right and is rotated toward the entrance.
const ENTRANCE_ARROW_ICON := "res://assets/icons/arrow_right.svg"
const LOCATION_COLOR_VISITED := Color(0.38, 0.38, 0.38, 1.0)
const LOCATION_COLOR_MONSTER := Color(0.65, 0.16, 0.16, 1.0)
## Slate stone of a seen wall (DNG-33): clearly lighter and cooler than the near-black unseen
## cells and the brown floor, and drawn with a brick pattern on top (see _create_wall_pattern).
const LOCATION_COLOR_BLOCK := Color(0.3, 0.31, 0.36, 1.0)
## Light stone edge around a seen wall cell.
const WALL_EDGE_COLOR := Color(0.58, 0.6, 0.66, 1.0)
## Dark mortar joints between the bricks of a seen wall cell.
const WALL_MORTAR_COLOR := Color(0.11, 0.11, 0.13, 1.0)
const LOCATION_COLOR_SANCTUARY := Color(0.16, 0.5, 0.62, 1.0)
const LOCATION_COLOR_QUEST := Color(0.45, 0.32, 0.72, 1.0)
const LOCATION_COLOR_FLOOR := Color(0.3, 0.24, 0.18, 1.0)

const CHARACTER_ASSET := "res://assets/characters/player.svg"
const FALLBACK_MONSTER_ASSET := "res://assets/monsters/fallback.svg"
const DAMAGE_FEEDBACK_ASSET := "res://assets/feedback/bomb_explosion.svg"
const EXPERIENCE_FEEDBACK_ASSET := "res://assets/feedback/underhand.svg"
const MAP_VIEW_COLUMNS := 5
const MAP_VIEW_ROWS := 7
const STAT_ICON_PATHS := {
	"energy": "res://assets/icons/energy.svg",
	"life": "res://assets/icons/life.svg",
	"mana": "res://assets/icons/mana.svg",
	"armor": "res://assets/icons/armor.svg",
	"strength": "res://assets/icons/strength.svg",
	"speed": "res://assets/icons/speed.svg",
	"reputation": "res://assets/icons/reputation.svg",
	"experience": "res://assets/icons/experience.svg",
	"dungeon_experience": "res://assets/icons/dungeon_experience.svg",
}
## Height of the stat bar track. The number is drawn beside the track (DNG-18), so the track
## can be slimmer than the 24 px row, which keeps the whole row as the tap target.
const STAT_BAR_TRACK_HEIGHT := 14
## Minimum width of the right-aligned "current/max" column of a stat row: fits "999/999" at
## the stat value font size, so the values of stacked rows line up (DNG-18).
const STAT_VALUE_MIN_WIDTH := 56
## Smallest font size a stat value may shrink to so that a wide number ("5000/5328") still fits
## STAT_VALUE_MIN_WIDTH and the column keeps its width on every row and screen (DNG-53 f).
const STAT_VALUE_MIN_FONT_SIZE := 10
## Minimum width of the hub character portrait: narrower than the other character images so
## the hub stat rows, with their number column, fit large phones (DNG-18).
const HUB_PORTRAIT_MIN_WIDTH := 112
## Meta key holding the stat key on stat rows and Level Up guide entries (read by the tests).
const STAT_KEY_META := &"stat_key"
const STAT_COLORS := {
	"life": "#eb8b8b",
	"energy": "#e7e757",
	"mana": "#82c4c4",
	"armor": "#c2c2c2",
	"strength": "#f3b267",
	"speed": "#8fd3ff",
	"reputation": "#85db7a",
	"experience": "#797bf5",
	"dungeon_experience": "#38bdf8",
}
const LOCATION_ICON_PATHS := {
	"MONSTER": "res://assets/icons/monster.svg",
	"QUEST": "res://assets/icons/quest.svg",
	"SANCTUARY": "res://assets/icons/sanctuary.svg",
}
const MONSTER_ASSET_PATHS := {
	"Rat": "res://assets/monsters/rat.svg",
	"Snake": "res://assets/monsters/snake.svg",
	"Giant Spider": "res://assets/monsters/giant_spider.svg",
	"Bat": "res://assets/monsters/bat.svg",
	"Golem": "res://assets/monsters/golem.svg",
	"Wasp": "res://assets/monsters/wasp.svg",
	"Wolf": "res://assets/monsters/wolf.svg",
	"Giant Scorpion": "res://assets/monsters/giant_scorpion.svg",
	"Kobold": "res://assets/monsters/kobold.svg",
	"Goblin": "res://assets/monsters/goblin.svg",
}
## Player stats on the hub; the fight panel shows the same ones plus run XP.
const PLAYER_STATS := ["life", "energy", "mana", "armor", "strength", "speed", "reputation", "experience"]
## Player stats on the fight panel: the hub stats plus the XP earned in this run.
const ENCOUNTER_PLAYER_STATS := PLAYER_STATS + ["dungeon_experience"]
## Player stats on the exploration HUD: the resources spent while exploring and both XP counters.
const EXPLORATION_STATS := ["life", "energy", "mana", "experience", "dungeon_experience"]
## Monster stats on the fight panel.
const MONSTER_STATS := ["life", "mana", "armor", "strength", "speed"]
## Stats whose bar carries a text label next to the icon (DNG-23): the progression counters,
## whose meaning an icon alone does not tell. Both XP counters share one icon style, so the
## label tells level XP ("Level XP" / "XP nivel") from run XP ("Run XP" / "XP expedición"),
## and the reputation trophy bar would otherwise be an unexplained "0/10". The label reuses
## the stat name of the stat help popup (DNG-7), so the bar and its help use the same words.
## Maps stat key to its translation key.
const STAT_BAR_LABEL_KEYS := {
	"reputation": "STAT_REPUTATION",
	"experience": "STAT_EXPERIENCE",
	"dungeon_experience": "STAT_DUNGEON_EXPERIENCE",
}
## Width (logical px) of the stat label column on compact rows (every current screen). It fits
## the longest label, "XP expedición" (81 px at UiTheme.FONT_STAT); longer texts are trimmed,
## which tests/verify_stat_bars.gd and tests/verify_stat_labels.gd reject.
const STAT_LABEL_WIDTH_COMPACT := 82
## Width (logical px) of the stat label column on regular (non-compact) rows.
const STAT_LABEL_WIDTH := 96
## Hint shown under the life bar while a death penalty lowers maximum life (DNG-46), with the
## life lost as its %s placeholder: "(max −4 until level up)".
const LIFE_PENALTY_HINT_KEY := "LIFE_PENALTY_HINT"

var dungeon: Dictionary = {}
var current_location: Dictionary = {}
var previous_location: Dictionary = {}
var active_monster_location: Dictionary = {}
var player_state: Dictionary = CombatRules.create_default_player()
var map_cells: Array[Control] = []
## Coordinates of the map cell under the last press on the map (NO_MAP_CELL when none). A tap
## acts only when it is released on the same cell, so a press swallowed by the input cooldown or
## a finger sliding to another cell does not move the player.
var map_tap_pressed_cell: Vector2i = NO_MAP_CELL
## Pause in seconds between the steps of a walk to a tapped map cell (DNG-33). 0 or less takes
## the whole walk at once, which the tests use to stay fast and deterministic.
var map_walk_step_seconds: float = MAP_WALK_STEP_SECONDS
## Cells still to step on, in order, in the walk to a tapped map cell; empty when no walk runs.
var map_walk_path: Array[Vector2i] = []
## One-shot timer that paces the steps of a walk to a tapped map cell. It is a child of this
## node, so a walk can never outlive the scene.
var map_walk_timer: Timer
## True only while the walk itself calls move_player(): any other move cancels the walk.
var map_walk_stepping: bool = false
var next_attack_roll: float = -1.0
var next_counter_roll: float = -1.0
var next_dodge_roll: float = -1.0
var next_player_dodge_roll: float = -1.0
var next_quest_roll: float = -1.0
var next_flee_roll: float = -1.0
## Message of the last exploration action (rest result, sanctuary, treasure...). It is cleared
## on the next move; the exploration feedback label shows it with the Rest-blocked reason.
var explore_message: String = ""
var character_portrait: TextureRect
var exploration_stats_container: VBoxContainer
var monster_stat_bars: VBoxContainer
var encounter_player_stat_bars: VBoxContainer
var monster_image_asset: TextureRect
var encounter_player_asset: TextureRect
var collect_treasure_button: Button
var damage_overlay: ColorRect
var damage_overlay_icon: TextureRect
var damage_overlay_text: Label
var monster_roll_display: Label
var player_roll_display: Label
var level_allocation_view: Control
var settings_view: Control
var settings_title: Label
var settings_language_label: Label
var settings_english_button: Button
var settings_spanish_button: Button
var settings_back_button: Button
var action_confirmation: Control
var confirmation_title: Label
var confirmation_message: Label
var confirmation_accept_button: Button
var confirmation_cancel_button: Button
var pending_confirmation_action: Callable
## Translation keys of the open confirmation ({"title", "message", "accept"}), empty when closed.
## Every confirmation sets all of them, so no text can carry over from a previous dialog, and a
## language change can re-translate the open dialog.
var confirmation_text_keys: Dictionary = {}
## Action of the open confirmation's Cancel button when it does more than closing the dialog
## (e.g. "Explore anyway", DNG-53 b). System back never runs it: back only closes the dialog.
var pending_cancel_action: Callable
var ad_slot: Panel
var ad_slot_label: Label
## Banner + consent controller (DNG-22); keeps AdSlotConfig in step with the real banner.
var ad_banner: Node
var current_screen: String = AdSlotConfig.SCREEN_MENU
var safe_insets: Dictionary = {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
var explore_hud: MarginContainer
var hub_level_label: Label
## Hub caption under the level: starting points, class unlock level or class ready (DNG-15).
var hub_progression_hint_label: Label
## Hub warning line under the progression hint, shown only on the last life (DNG-53 e).
var hub_last_life_warning_label: Label
var map_player_marker: Panel
## Cell size (px) the map was last drawn with; lets a HUD resize redraw the map only when the
## size it computes changed (DNG-47).
var map_rendered_cell_size := 0
## True while a deferred map refit is scheduled, so a frame with many layout changes refits once (DNG-55).
var map_refit_queued := false
## True while a deferred _restore_screen_rects() is scheduled (DNG-55).
var screen_rect_restore_queued := false
## Caption under the Rest/Retreat row that says why Retreat is disabled (DNG-17) and how far
## the entrance is in steps and energy (DNG-29).
var retreat_hint_label: Label
## Caption inside the bottom of the disabled Rest button that says why Rest is disabled (DNG-36).
var rest_hint_label: Label
## Disabled Rest button style with room for rest_hint_label under the label (see _add_rest_hint).
var rest_disabled_with_reason_style: StyleBoxFlat
## Chip on the exploration HUD card with the monsters still alive (DNG-34) and its text.
var monsters_left_chip: PanelContainer
var monsters_left_label: Label
## True while a game (new or loaded) is in progress; controls saving when the app is backgrounded.
var session_active: bool = false
var save_failure_reported: bool = false
## Optional seeded generator for dungeon layouts (tests and tools/playtest.gd); null = random.
var dungeon_rng: RandomNumberGenerator = null
var game_result_modal: ColorRect
var game_result_title: Label
var game_result_message: Label
var game_result_continue_button: Button
var progression_indicator: Panel
var allocation_remaining_label: Label
## Level Up captions under the remaining points: points per level and class unlock (DNG-15).
var allocation_points_hint_label: Label
var allocation_class_hint_label: Label
var allocation_buttons_container: VBoxContainer
var allocation_confirm_button: Button
## Top section of the Level Up list (DNG-50/51): the class choices while the class is
## available, then the chosen class card.
var class_choice_container: VBoxContainer
## Scrollable list of the Level Up screen (class section, stat rows and stat guide).
var allocation_scroll: ScrollContainer
## True right after a class is chosen, so the chosen class card shows the "Class chosen!" feedback
## once; reset each time the Level Up screen opens.
var class_just_chosen := false
var monster_info_button: Button
var monster_info_modal: Control
var monster_info_text: Label
## Static texts of runtime-built screens, kept so a language change can re-translate them.
var allocation_title_label: Label
var allocation_back_button: Button
var monster_info_title: Label
var monster_info_close_button: Button
var dungeon_exit_pending: bool = false
var staged_allocation: Dictionary = {}
var save_path: String = SaveGame.DEFAULT_SAVE_PATH
var settings_path: String = SettingsStore.DEFAULT_SETTINGS_PATH
var pending_game_result_title: String = ""
var pending_game_result_message: String = ""
## Shared popup that explains a stat when its bar is tapped (every screen uses this one).
var stat_help_popup: StatHelp
## "How to play" overlay: shown on the first dungeon entry and from Settings.
var tutorial_overlay: Tutorial
var settings_tutorial_button: Button
## Settings → Privacy options (DNG-22): visible only while UMP requires the entry point.
var settings_privacy_button: Button
## Level Up card that lists what each allocatable stat does and its growth per point.
var allocation_stat_guide: VBoxContainer
## Engine time (Time.get_ticks_msec) until which real taps are swallowed; see _start_input_cooldown().
var input_cooldown_until_msec: int = 0
var fight_victory_modal: ColorRect
var fight_victory_title: Label
var fight_victory_message: Label
var fight_victory_continue_button: Button
## Run-safety warning ({"title", "message"}) raised while the fight victory screen was open;
## shown when it is dismissed. Empty when nothing is waiting.
var run_warning_after_victory: Dictionary = {}
## Last attacks of the current encounter, above the attack buttons (DNG-13).
var fight_log: FightLog
## Attack choice of the encounter (DNG-25); its first button is `fight_button`.
var attack_buttons: AttackButtons
## Layer for the damage numbers that float over the fighters' portraits (DNG-13).
var damage_numbers: DamageNumbers

@onready var main_menu_view: Control = $MainMenuView
@onready var new_game_view: Control = $NewGameView
@onready var dungeon_explore_view: Control = $DungeonExploreView
@onready var monster_encounter_view: Control = $MonsterEncounterView
@onready var start_game_button: Button = $MainMenuView/MenuArea/MenuButtons/StartGameButton
@onready var load_game_button: Button = $MainMenuView/MenuArea/MenuButtons/LoadGameButton
@onready var settings_button: Button = $MainMenuView/MenuArea/MenuButtons/SettingsButton
@onready var game_logo: TextureRect = $MainMenuView/Branding/BrandingStack/LogoFrame/Logo
@onready var game_title_label: Label = $MainMenuView/Branding/BrandingStack/GameTitle
@onready var character_placeholder: Label = $NewGameView/CharacterArea/CharacterColumns/CharacterImageSlot/CharacterImagePlaceholder
@onready var stats_column: VBoxContainer = $NewGameView/CharacterArea/CharacterColumns/StatsColumn
@onready var explore_dungeon_button: Button = $NewGameView/ActionArea/ActionButtons/ExploreDungeonButton
@onready var challenge_dungeon_button: Button = $NewGameView/ActionArea/ActionButtons/ChallengeDungeonButton
@onready var manage_equipment_button: Button = $NewGameView/ActionArea/ActionButtons/ManageEquipmentButton
@onready var shop_button: Button = $NewGameView/ActionArea/ActionButtons/ShopButton
@onready var exit_button: Button = $NewGameView/ActionArea/ActionButtons/ExitButton
@onready var map_grid: GridContainer = $DungeonExploreView/MapArea/MapFrame/MapGrid
@onready var move_left_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/DirectionPad/DirectionRow/MoveLeftButton
@onready var move_up_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/DirectionPad/DirectionRow/VerticalDirections/MoveUpButton
@onready var move_down_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/DirectionPad/DirectionRow/VerticalDirections/MoveDownButton
@onready var move_right_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/DirectionPad/DirectionRow/MoveRightButton
@onready var rest_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/ExploreSecondaryActions/RestButton
@onready var retreat_button: Button = $DungeonExploreView/ExploreActions/ExploreActionStack/ExploreSecondaryActions/RetreatButton
@onready var explore_feedback: Label = $DungeonExploreView/ExploreActions/ExploreActionStack/ExploreFeedback
@onready var monster_image: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/MonsterRow/MonsterImage
@onready var monster_name: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/MonsterRow/MonsterPanel/MonsterName
@onready var monster_stats: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/MonsterRow/MonsterPanel/MonsterStats
@onready var encounter_player_title: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/PlayerRow/EncounterPlayerPanel/EncounterPlayerTitle
@onready var encounter_player_stats: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/PlayerRow/EncounterPlayerPanel/EncounterPlayerStats
@onready var encounter_player_image: Label = $MonsterEncounterView/EncounterInfoArea/EncounterStack/PlayerRow/EncounterPlayerImage
@onready var fight_button: Button = $MonsterEncounterView/EncounterActions/EncounterActionButtons/FightButton
@onready var flee_button: Button = $MonsterEncounterView/EncounterActions/EncounterActionButtons/FleeButton
@onready var encounter_feedback: Label = $MonsterEncounterView/EncounterActions/EncounterActionButtons/EncounterFeedback

func _ready() -> void:
	TranslationServer.set_locale(SettingsStore.load_locale(_get_supported_locale(), settings_path))
	theme = UiTheme.build()
	$Background.color = UiTheme.BACKGROUND
	_build_runtime_ui()
	_start_ads()
	_load_game_logo()
	_apply_menu_text()
	_apply_player_stats()
	_connect_navigation_signals()
	_update_load_game_button()
	get_viewport().size_changed.connect(Callable(self, "_on_viewport_size_changed"))
	_watch_screen_changes_for_input_cooldown()
	_show_main_menu_view()

func _get_supported_locale() -> String:
	return LOCALE_SPANISH if OS.get_locale_language() == LOCALE_SPANISH else LOCALE_ENGLISH

## Loads the main menu logo. The art is optional: when the file is missing or fails to load
## the logo stays empty (hidden) and the title alone brands the menu, instead of crashing.
func _load_game_logo() -> void:
	var logo_texture: Texture2D = null
	if ResourceLoader.exists(GAME_LOGO_ASSET):
		logo_texture = load(GAME_LOGO_ASSET) as Texture2D
	game_logo.texture = logo_texture
	game_logo.visible = logo_texture != null

# --- Input cooldown after screen changes (DNG-9) -----------------------------------------

## Every screen, modal and overlay that can appear or disappear. Showing or hiding any of them
## counts as a screen change for the input cooldown.
func _screen_change_watched_nodes() -> Array[Control]:
	return [
		main_menu_view, new_game_view, dungeon_explore_view, monster_encounter_view, settings_view,
		level_allocation_view, monster_info_modal, action_confirmation, game_result_modal,
		fight_victory_modal, damage_overlay, tutorial_overlay,
	]

## Starts the input cooldown whenever a watched screen, modal or overlay changes visibility.
## Hooking visibility_changed keeps the rule central: every current and future code path that
## switches screens or opens/closes a modal gets the cooldown without touching each button.
func _watch_screen_changes_for_input_cooldown() -> void:
	var start_cooldown := Callable(self, "_start_input_cooldown")
	for node: Control in _screen_change_watched_nodes():
		if is_instance_valid(node) and not node.visibility_changed.is_connected(start_cooldown):
			node.visibility_changed.connect(start_cooldown)

## Ignores real taps for SCREEN_CHANGE_INPUT_COOLDOWN_MSEC from now.
func _start_input_cooldown() -> void:
	input_cooldown_until_msec = Time.get_ticks_msec() + SCREEN_CHANGE_INPUT_COOLDOWN_MSEC

## True while taps are still being ignored after the last screen change.
func is_input_cooldown_active() -> bool:
	return Time.get_ticks_msec() < input_cooldown_until_msec

## True for the events a tap or click produces (press and release). On Android a touch also
## arrives as an emulated mouse button event, so both kinds are gated.
func _is_tap_event(event: InputEvent) -> bool:
	return event is InputEventScreenTouch or event is InputEventMouseButton

## Swallows taps during the cooldown. _input runs before the GUI receives the event, so marking
## it handled keeps it away from every button. Only real input events are affected: code (and
## the playtest bot) calling the action methods directly is never blocked.
func _input(event: InputEvent) -> void:
	if _is_tap_event(event) and is_input_cooldown_active():
		get_viewport().set_input_as_handled()

## Sets every static UI text from the translation files. Called on start and again after a
## language change, so it must cover every text that is not rebuilt when a screen opens.
func _apply_menu_text() -> void:
	game_title_label.text = tr(GAME_TITLE_KEY)
	start_game_button.text = tr(START_GAME_KEY)
	load_game_button.text = tr(LOAD_GAME_KEY)
	settings_button.text = tr(SETTINGS_KEY)
	character_placeholder.text = tr(CHARACTER_PLACEHOLDER_KEY)
	explore_dungeon_button.text = tr(EXPLORE_DUNGEON_KEY)
	challenge_dungeon_button.text = "%s — %s" % [tr(CHALLENGE_DUNGEON_KEY), tr(COMING_SOON_KEY)]
	manage_equipment_button.text = tr(MANAGE_EQUIPMENT_KEY)
	shop_button.text = "%s — %s" % [tr(SHOP_KEY), tr(COMING_SOON_KEY)]
	challenge_dungeon_button.disabled = true
	shop_button.disabled = true
	_apply_coming_soon_visibility()
	exit_button.text = tr(EXIT_KEY)
	rest_button.text = tr(REST_KEY) % str(CombatRules.REST_MANA_COST)
	retreat_button.text = tr(RETREAT_KEY)
	_update_retreat_hint()
	_update_rest_hint()
	_update_monsters_left()
	collect_treasure_button.text = tr(COLLECT_TREASURE_KEY) % str(CombatRules.ENERGY_QUEST_COST)
	_refresh_attack_buttons()
	flee_button.text = tr(FLEE_KEY)
	encounter_player_title.text = tr(PLAYER_TITLE_KEY)
	encounter_player_image.text = tr(PLAYER_TITLE_KEY)
	if is_instance_valid(allocation_confirm_button):
		allocation_confirm_button.text = tr(ALLOCATION_CONFIRM_KEY)
	if is_instance_valid(monster_info_button):
		monster_info_button.text = tr(MONSTER_INFO_KEY)
	if is_instance_valid(settings_title):
		settings_title.text = tr(SETTINGS_TITLE_KEY)
	if is_instance_valid(settings_language_label):
		settings_language_label.text = tr(SETTINGS_LANGUAGE_KEY)
	if is_instance_valid(settings_english_button):
		settings_english_button.text = tr(SETTINGS_ENGLISH_KEY)
	if is_instance_valid(settings_spanish_button):
		settings_spanish_button.text = tr(SETTINGS_SPANISH_KEY)
	if is_instance_valid(settings_back_button):
		settings_back_button.text = tr(SETTINGS_BACK_KEY)
	if is_instance_valid(settings_tutorial_button):
		settings_tutorial_button.text = tr(SETTINGS_HOW_TO_PLAY_KEY)
	if is_instance_valid(settings_privacy_button):
		settings_privacy_button.text = tr(SETTINGS_PRIVACY_OPTIONS_KEY)
	if is_instance_valid(tutorial_overlay):
		tutorial_overlay.refresh_texts()
	if is_instance_valid(confirmation_accept_button):
		_refresh_confirmation_text()
	if is_instance_valid(game_result_continue_button):
		game_result_continue_button.text = tr(RESULT_CONTINUE_KEY)
	if is_instance_valid(ad_slot_label):
		ad_slot_label.text = tr(AD_PLACEHOLDER_KEY)
	if is_instance_valid(allocation_title_label):
		allocation_title_label.text = tr(ALLOCATION_TITLE_KEY)
		allocation_back_button.text = tr(ALLOCATION_BACK_KEY)
	if is_instance_valid(monster_info_title):
		monster_info_title.text = tr(MONSTER_ATTACKS_TITLE_KEY)
		monster_info_close_button.text = tr(MONSTER_INFO_CLOSE_KEY)
	manage_equipment_button.tooltip_text = tr(PROGRESSION_PENDING_KEY)
	_apply_direction_tooltips()
	_update_hub_header()
	_update_allocation_hints()

## Shows or hides the Coming Soon hub actions (Challenge Dungeon, Shop) following
## SHOW_COMING_SOON_ACTIONS. Hidden buttons keep their text and disabled state, so turning the
## flag on brings them back exactly as before (DNG-36).
func _apply_coming_soon_visibility() -> void:
	challenge_dungeon_button.visible = SHOW_COMING_SOON_ACTIONS
	shop_button.visible = SHOW_COMING_SOON_ACTIONS

func _apply_player_stats() -> void:
	_populate_stat_bars(stats_column, PLAYER_STATS, player_state, true)
	if is_instance_valid(exploration_stats_container):
		_populate_stat_bars(exploration_stats_container, EXPLORATION_STATS, player_state, true)
	_update_progression_indicator()
	_update_hub_header()

## Hub header: "Level 10", or "Level 10 · Mage" once a class is chosen (DNG-51), and the
## progression hint under it.
func _update_hub_header() -> void:
	if is_instance_valid(hub_level_label):
		var level := int(player_state.get("level", 1))
		if _has_selected_class():
			var class_label := _get_class_display_name(String(player_state["selected_class"]))
			hub_level_label.text = tr(HUB_LEVEL_WITH_CLASS_KEY).format({"level": level, "class": class_label})
		else:
			hub_level_label.text = tr(HUB_LEVEL_KEY) % str(level)
	_update_hub_progression_hint()
	_update_hub_last_life_warning()

## Shows the hub "last life" warning while the next death (or abandoning a dungeon, which counts
## as one) would take maximum life to 0 and delete the save, so the player knows before Explore
## and not only after the first step in a dungeon (DNG-53 e). Hidden otherwise.
func _update_hub_last_life_warning() -> void:
	if not is_instance_valid(hub_last_life_warning_label):
		return
	var on_last_life := session_active and next_death_deletes_save()
	TextWrap.set_label_text(hub_last_life_warning_label, tr(HUB_LAST_LIFE_WARNING_KEY) if on_last_life else "")
	hub_last_life_warning_label.visible = on_last_life

## True once the player has picked a class (from level CombatRules.CLASS_CHOICE_LEVEL on).
func _has_selected_class() -> bool:
	return String(player_state.get("selected_class", "")) != ""

## Hub caption under the level (DNG-15). A level-1 player with unspent points is told where the
## starting points are spent; before the class level the player sees when the class unlocks; at
## that level without a class, that the choice is waiting in Progression. Hidden otherwise.
func _get_hub_progression_hint_text() -> String:
	var level := int(player_state.get("level", 1))
	var reserved := int(player_state.get("reserved_progression_points", player_state.get("pending_level_points", 0)))
	if _has_selected_class():
		return ""
	if level <= 1 and reserved > 0:
		return tr(HUB_HINT_START_POINTS_KEY) % str(CombatRules.INITIAL_PROGRESSION_POINTS)
	if level < CombatRules.CLASS_CHOICE_LEVEL:
		return tr(LEVEL_HINT_CLASS_UNLOCK_KEY) % str(CombatRules.CLASS_CHOICE_LEVEL)
	return tr(HUB_HINT_CLASS_READY_KEY)

## Shows the hub hint text, or hides the caption when there is nothing to say.
func _update_hub_progression_hint() -> void:
	if not is_instance_valid(hub_progression_hint_label):
		return
	var hint := _get_hub_progression_hint_text()
	TextWrap.set_label_text(hub_progression_hint_label, hint)
	hub_progression_hint_label.visible = hint != ""

func _connect_navigation_signals() -> void:
	var request_new_game := Callable(self, "_request_new_game")
	var load_game := Callable(self, "_load_game")
	var request_exit_to_menu := Callable(self, "_request_exit_to_menu")
	var start_explore := Callable(self, "_request_explore")
	var move_left := Callable(self, "_move_left")
	var move_up := Callable(self, "_move_up")
	var move_down := Callable(self, "_move_down")
	var move_right := Callable(self, "_move_right")
	var retreat := Callable(self, "_retreat")
	var rest := Callable(self, "_rest")
	var collect_treasure := Callable(self, "_collect_treasure")
	var flee := Callable(self, "_flee_encounter")
	var show_allocation := Callable(self, "_show_level_allocation_view")
	var show_settings := Callable(self, "_show_settings_view")

	if not start_game_button.pressed.is_connected(request_new_game):
		start_game_button.pressed.connect(request_new_game)
	if not load_game_button.pressed.is_connected(load_game):
		load_game_button.pressed.connect(load_game)

	if not exit_button.pressed.is_connected(request_exit_to_menu):
		exit_button.pressed.connect(request_exit_to_menu)

	if not explore_dungeon_button.pressed.is_connected(start_explore):
		explore_dungeon_button.pressed.connect(start_explore)

	if not manage_equipment_button.pressed.is_connected(show_allocation):
		manage_equipment_button.pressed.connect(show_allocation)
	if not settings_button.pressed.is_connected(show_settings):
		settings_button.pressed.connect(show_settings)

	if not move_left_button.pressed.is_connected(move_left):
		move_left_button.pressed.connect(move_left)
	if not move_up_button.pressed.is_connected(move_up):
		move_up_button.pressed.connect(move_up)
	if not move_down_button.pressed.is_connected(move_down):
		move_down_button.pressed.connect(move_down)
	if not move_right_button.pressed.is_connected(move_right):
		move_right_button.pressed.connect(move_right)
	if not retreat_button.pressed.is_connected(retreat):
		retreat_button.pressed.connect(retreat)
	if not rest_button.pressed.is_connected(rest):
		rest_button.pressed.connect(rest)
	if not collect_treasure_button.pressed.is_connected(collect_treasure):
		collect_treasure_button.pressed.connect(collect_treasure)
	var fight := Callable(self, "_fight")
	if not attack_buttons.attack_pressed.is_connected(fight):
		attack_buttons.attack_pressed.connect(fight)
	if not flee_button.pressed.is_connected(flee):
		flee_button.pressed.connect(flee)

func _start_new_game() -> void:
	player_state = CombatRules.create_default_player()
	dungeon = {}
	session_active = true
	_persist_player_state()
	_apply_player_stats()
	_show_new_game_view()

func _request_new_game() -> void:
	# Any existing file, even one that cannot be loaded, needs confirmation before it is replaced.
	if SaveGame.has_save(save_path):
		_show_confirmation(CONFIRM_NEW_GAME_TITLE_KEY, CONFIRM_NEW_GAME_MESSAGE_KEY, Callable(self, "_start_new_game"))
		return
	_start_new_game()

## Hub Exit button and system back on the hub: asks "Back to the main menu?" (DNG-52) and, if
## confirmed, leaves the current game for the main menu. Progress is already saved, so nothing
## is lost.
func _request_exit_to_menu() -> void:
	_show_confirmation(CONFIRM_EXIT_TITLE_KEY, CONFIRM_EXIT_MESSAGE_KEY, Callable(self, "_show_main_menu_view"), CONFIRM_EXIT_ACCEPT_KEY)

## Opens the shared confirmation dialog. Takes translation keys, not texts: the title, message
## and both button labels are all set on every call (the accept label defaults to "Confirm"),
## so nothing from the previously shown confirmation can leak into this one (DNG-12).
## `action` runs only if the player accepts.
## `options` (all optional): "text_args" (Dictionary) fills {named} placeholders of the title
## and the message (e.g. {"class": "Mage"} for "Choose {class}?", DNG-51); "message_args"
## (Dictionary) fills placeholders of the message only (DNG-54); "cancel_key" relabels the
## Cancel button (default "Cancel"); "cancel_action" (Callable) runs when that button is
## pressed, but never on system back, which only closes.
func _show_confirmation(title_key: String, message_key: String, action: Callable, accept_key: String = CONFIRM_ACCEPT_KEY, options: Dictionary = {}) -> void:
	pending_confirmation_action = action
	pending_cancel_action = options.get("cancel_action", Callable()) as Callable
	confirmation_text_keys = {
		"title": title_key,
		"message": message_key,
		"accept": accept_key,
		"cancel": String(options.get("cancel_key", CONFIRM_CANCEL_KEY)),
		"args": options.get("text_args", {}) as Dictionary,
		"message_args": options.get("message_args", {}) as Dictionary,
	}
	_refresh_confirmation_text()
	action_confirmation.visible = true
	confirmation_cancel_button.grab_focus.call_deferred()

## Translates the open confirmation's texts from confirmation_text_keys. With no confirmation
## open, the labels are cleared and the buttons get their default labels. The title and message
## get the dialog's "text_args", the message also its "message_args" (see _show_confirmation()).
## The message never leaves a single word alone on its last line (TextWrap, DNG-57).
func _refresh_confirmation_text() -> void:
	var args: Dictionary = confirmation_text_keys.get("args", {})
	confirmation_title.text = tr(String(confirmation_text_keys["title"])) if confirmation_text_keys.has("title") else ""
	var message := tr(String(confirmation_text_keys["message"])) if confirmation_text_keys.has("message") else ""
	var message_args: Dictionary = args.merged(confirmation_text_keys.get("message_args", {}) as Dictionary)
	TextWrap.set_label_text(confirmation_message, message.format(message_args) if not message_args.is_empty() else message)
	if not args.is_empty():
		confirmation_title.text = confirmation_title.text.format(args)
	confirmation_accept_button.text = tr(String(confirmation_text_keys.get("accept", CONFIRM_ACCEPT_KEY)))
	confirmation_cancel_button.text = tr(String(confirmation_text_keys.get("cancel", CONFIRM_CANCEL_KEY)))

## Hides the confirmation and forgets its action and texts, so a later dialog starts clean.
func _close_confirmation() -> void:
	action_confirmation.visible = false
	pending_confirmation_action = Callable()
	pending_cancel_action = Callable()
	confirmation_text_keys = {}
	_refresh_confirmation_text()

## Accept: closes the dialog first (the action may open a screen or another dialog), then runs it.
func _confirm_pending_action() -> void:
	var action := pending_confirmation_action
	_close_confirmation()
	if action.is_valid():
		action.call()

## Cancel (button or system back): closes the dialog without running its action.
func _cancel_pending_action() -> void:
	_close_confirmation()

## Cancel button: closes the dialog, then runs its cancel action when the dialog has one
## ("Explore anyway", DNG-53 b); otherwise it is a plain cancel.
func _press_confirmation_cancel() -> void:
	var cancel_action := pending_cancel_action
	_close_confirmation()
	if cancel_action.is_valid():
		cancel_action.call()

func _load_game() -> void:
	var result := SaveGame.load_player(CombatRules.create_default_player(), save_path)
	if not bool(result.get("success", false)):
		_update_load_game_button()
		return
	player_state = (result["player"] as Dictionary).duplicate(true)
	CombatRules.refresh_player_attacks(player_state)
	# Saves keep the threshold they were written with; use the current rule (DNG-26).
	CombatRules.sync_experience_threshold(player_state)
	session_active = true
	_apply_player_stats()
	var run := result.get("run", {}) as Dictionary
	if not run.is_empty() and _resume_run(run):
		return
	if bool(player_state.get("in_dungeon", false)):
		# The run could not be restored: settle it like an alive exit without its experience.
		CombatRules.discard_dungeon_experience(player_state)
		CombatRules.restore_status_after_alive_exit(player_state)
		_persist_player_state()
		_apply_player_stats()
	_show_new_game_view()

func _persist_player_state() -> bool:
	if bool(player_state.get("save_deleted", false)):
		var deleted := SaveGame.delete_save(save_path)
		_update_load_game_button()
		return deleted
	var run := _build_run_snapshot()
	var saved := SaveGame.save_player(player_state, save_path, run)
	if not saved and not save_failure_reported:
		save_failure_reported = true
		push_warning("Saving the game failed (storage full or not writable): %s" % save_path)
	# Refreshing the Load button re-reads and parses the whole save, so skip it for in-dungeon
	# checkpoints (every action); the main menu refreshes it when shown.
	if run.is_empty():
		_update_load_game_button()
	return saved

## Active dungeon run for the save, or {} outside a run. Locations are stored as coordinates
## because current/previous/active locations are references into dungeon["locations"].
func _build_run_snapshot() -> Dictionary:
	if dungeon.is_empty() or dungeon_exit_pending or not bool(player_state.get("in_dungeon", false)):
		return {}
	return {
		"dungeon": dungeon,
		"current": _location_coordinates(current_location),
		"previous": _location_coordinates(previous_location),
		"monster": _location_coordinates(active_monster_location),
	}

func _location_coordinates(location: Dictionary) -> Array:
	if location.is_empty():
		return []
	return [int(location["column"]), int(location["row"])]

func _location_from_coordinates(coordinates: Variant) -> Dictionary:
	if not coordinates is Array or (coordinates as Array).size() != 2:
		return {}
	return DungeonGenerator.get_location(dungeon, int(coordinates[0]), int(coordinates[1]))

## Restores a saved run. Returns false (leaving no run active) if the snapshot is unusable.
func _resume_run(run: Dictionary) -> bool:
	if not run.get("dungeon") is Dictionary or not (run["dungeon"] as Dictionary).get("locations") is Array:
		return false
	dungeon = run["dungeon"] as Dictionary
	current_location = _location_from_coordinates(run.get("current"))
	if current_location.is_empty():
		dungeon = {}
		return false
	previous_location = _location_from_coordinates(run.get("previous"))
	var monster_location := _location_from_coordinates(run.get("monster"))
	active_monster_location = monster_location if not monster_location.is_empty() and DungeonGenerator.is_monster_alive(monster_location) else {}
	player_state["in_dungeon"] = true
	dungeon_exit_pending = false
	_clear_feedback()
	_mark_visible_locations()
	_render_map()
	_update_direction_buttons()
	_update_exploration_actions()
	_apply_player_stats()
	_show_dungeon_explore_view()
	if not active_monster_location.is_empty():
		_show_monster_encounter(active_monster_location)
	return true

## Saves the player and the active run after a dungeon action.
func _persist_run_checkpoint() -> void:
	if not dungeon.is_empty() and not dungeon_exit_pending:
		_persist_player_state()

# --- Android lifecycle and back navigation ------------------------------------------------

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST:
			if session_active:
				_persist_player_state()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_handle_back()

## System back as in-game navigation: close the top modal, otherwise step back one screen.
func handle_back() -> void:
	_handle_back()

func _handle_back() -> void:
	if not is_node_ready():
		return
	if is_instance_valid(stat_help_popup) and stat_help_popup.is_open():
		stat_help_popup.close()
		return
	if is_instance_valid(tutorial_overlay) and tutorial_overlay.is_open():
		tutorial_overlay.skip()
		return
	if is_instance_valid(action_confirmation) and action_confirmation.visible:
		_cancel_pending_action()
		return
	if is_instance_valid(damage_overlay) and damage_overlay.visible:
		return
	if dungeon_exit_pending:
		return
	if is_instance_valid(game_result_modal) and game_result_modal.visible:
		_hide_game_result()
		return
	if is_instance_valid(fight_victory_modal) and fight_victory_modal.visible:
		_hide_fight_victory()  # Back acts like Continue: the victory is only a summary.
		return
	if is_instance_valid(monster_info_modal) and monster_info_modal.visible:
		_hide_monster_info()
		return
	match current_screen:
		AdSlotConfig.SCREEN_SETTINGS:
			_show_main_menu_view()
		AdSlotConfig.SCREEN_LEVEL_UP:
			_request_leave_level_allocation()  # same as the on-screen Back button
		AdSlotConfig.SCREEN_HUB:
			_request_exit_to_menu()
		AdSlotConfig.SCREEN_MENU:
			_show_confirmation(CONFIRM_QUIT_TITLE_KEY, CONFIRM_QUIT_MESSAGE_KEY, Callable(get_tree(), "quit"))
		AdSlotConfig.SCREEN_EXPLORE:
			_request_abandon_expedition()
		AdSlotConfig.SCREEN_ENCOUNTER:
			pass  # Fight or flee; leaving an encounter must not dodge its outcome.

## System back on the dungeon map: asks before abandoning (not during a fight, nor while the
## run is already ending). Abandoning counts as a death (DNG-54), so the dialog states the run XP
## and the maximum life it costs, or that the hero would be lost when this is the last life.
## With a penalty already active it also states the total after this death (DNG-55).
func _request_abandon_expedition() -> void:
	if dungeon.is_empty() or dungeon_exit_pending or not active_monster_location.is_empty():
		return
	var added_penalty := CombatRules.get_death_life_penalty(player_state)
	var current_penalty := CombatRules.get_life_penalty(player_state)
	var message_args := {
		"experience": int(player_state.get("dungeon_experience", 0)),
		"penalty": added_penalty,
		"total": current_penalty + added_penalty,
	}
	_show_confirmation(CONFIRM_ABANDON_TITLE_KEY, _abandon_message_key(current_penalty), Callable(self, "_abandon_expedition"),
		CONFIRM_ABANDON_ACCEPT_KEY, {"message_args": message_args})

## Message key of the abandon dialog: the last-life message when this death would delete the
## save (DNG-38), the message with the resulting total when a death penalty is already active
## (`current_penalty` > 0, DNG-55), otherwise the plain message with the penalty it adds.
func _abandon_message_key(current_penalty: int) -> String:
	if next_death_deletes_save():
		return CONFIRM_ABANDON_MESSAGE_LAST_LIFE_KEY
	if current_penalty > 0:
		return CONFIRM_ABANDON_MESSAGE_WITH_TOTAL_KEY
	return CONFIRM_ABANDON_MESSAGE_KEY

## Leaves the dungeon from any cell as a death (DNG-54): the same exit as life reaching 0 (run
## XP lost, death penalty on maximum life, save deleted when maximum life reaches 0), only the
## first line says the expedition was abandoned. A closed or killed app is not an abandon: the
## run is saved and resumed (see _notification and _resume_run).
func _abandon_expedition() -> void:
	if dungeon.is_empty() or dungeon_exit_pending:
		return
	_cancel_map_walk()
	_begin_death_exit(tr(RESULT_ABANDONED_MESSAGE_KEY))

func _update_load_game_button() -> void:
	if is_instance_valid(load_game_button):
		var result := SaveGame.load_player(CombatRules.create_default_player(), save_path)
		load_game_button.disabled = not bool(result.get("success", false))

## Shows exactly one screen: hides every other view and modal screen, then updates the
## ad slot and safe-area insets for the new screen.
func _activate_screen(view: Control, screen: String) -> void:
	for other: Control in [main_menu_view, new_game_view, dungeon_explore_view, monster_encounter_view, settings_view, level_allocation_view, monster_info_modal]:
		if is_instance_valid(other):
			other.visible = false
	# A confirmation belongs to the screen it was opened on: close it with its action, so a
	# hidden dialog can never be accepted later.
	if is_instance_valid(action_confirmation):
		_close_confirmation()
	# Overlays that belong to the previous screen close with it.
	if is_instance_valid(stat_help_popup):
		stat_help_popup.close()
	if is_instance_valid(tutorial_overlay):
		tutorial_overlay.dismiss_silently()
	view.visible = true
	current_screen = screen
	if is_instance_valid(ad_banner):
		ad_banner.set_screen(screen)
	_apply_layout_insets()

func _show_new_game_view() -> void:
	dungeon_exit_pending = false
	_activate_screen(new_game_view, AdSlotConfig.SCREEN_HUB)
	_update_progression_indicator()
	_update_hub_header()

func _show_main_menu_view() -> void:
	dungeon_exit_pending = false
	session_active = false
	_activate_screen(main_menu_view, AdSlotConfig.SCREEN_MENU)
	_update_load_game_button()

func _show_settings_view() -> void:
	_activate_screen(settings_view, AdSlotConfig.SCREEN_SETTINGS)
	_update_settings_view()

func _select_locale(locale: String) -> void:
	if not SettingsStore.save_locale(locale, settings_path):
		return
	TranslationServer.set_locale(locale)
	_apply_menu_text()
	# Stat bars carry translated labels ("Level XP", "Reputation"); rebuild them in the new language too.
	_apply_player_stats()
	_update_settings_view()

func _update_settings_view() -> void:
	if not is_instance_valid(settings_english_button) or not is_instance_valid(settings_spanish_button):
		return
	var locale := TranslationServer.get_locale()
	settings_english_button.disabled = locale == LOCALE_ENGLISH
	# Both use the SelectedButton variation: the active (disabled) language is highlighted, not dimmed.
	settings_spanish_button.disabled = locale == LOCALE_SPANISH

## Hub Explore button. With level points still unspent it first asks "Spend them first?"
## (DNG-53 b): Spend opens Progression, Explore anyway starts the run, back closes the dialog.
## Without unspent points the run starts at once.
func _request_explore() -> void:
	var points := get_unspent_level_points()
	if points <= 0:
		start_dungeon_exploration()
		return
	var message_key := CONFIRM_UNSPENT_POINTS_MESSAGE_ONE_KEY if points == 1 else CONFIRM_UNSPENT_POINTS_MESSAGE_KEY
	_show_confirmation(CONFIRM_UNSPENT_POINTS_TITLE_KEY, message_key, Callable(self, "_show_level_allocation_view"),
		CONFIRM_UNSPENT_POINTS_SPEND_KEY, {
			"message_args": {"points": points},
			"cancel_key": CONFIRM_UNSPENT_POINTS_EXPLORE_KEY,
			"cancel_action": Callable(self, "start_dungeon_exploration"),
		})

## Level points the player could spend in Progression now: the reserve plus the points of levels
## already earned but not converted yet. Converts on a copy, so the player is not changed.
func get_unspent_level_points() -> int:
	var simulated_player: Dictionary = player_state.duplicate(true)
	CombatRules.convert_available_level_ups(simulated_player)
	return int(simulated_player.get("reserved_progression_points", 0))

func start_dungeon_exploration(dungeon_type: int = 1) -> void:
	_cancel_map_walk()
	dungeon_exit_pending = false
	CombatRules.begin_dungeon_experience(player_state)
	dungeon = DungeonGenerator.create_dungeon(dungeon_type, dungeon_rng, int(player_state.get("level", 1)))
	current_location = DungeonGenerator.get_entrance(dungeon)
	previous_location = {}
	active_monster_location = {}
	_clear_feedback()
	_mark_visible_locations()
	_render_map()
	_update_direction_buttons()
	_update_exploration_actions()
	_show_dungeon_explore_view()
	_persist_run_checkpoint()
	_show_first_run_tutorial_if_needed()

func get_valid_directions() -> Dictionary:
	if current_location.is_empty():
		return {}

	var valid: Dictionary = {}

	for direction: String in DIRECTION_OFFSETS:
		var offset: Vector2i = DIRECTION_OFFSETS[direction]
		var target: Dictionary = DungeonGenerator.get_location(
			dungeon,
			int(current_location["column"]) + offset.x,
			int(current_location["row"]) + offset.y
		)

		if _can_move_to(target):
			valid[direction] = target

	return valid

## Moves the hero one cell in `direction` ("left", "right", "up", "down") when that cell can be
## entered: spends the move energy, reveals the neighbours, applies the cell's effect (a
## sanctuary on every entry, anything else only the first time), then checks for depletion, a
## monster encounter and the run-safety warning, and saves the run checkpoint.
func move_player(direction: String) -> void:
	# A move that does not come from the walk to a tapped cell (D-pad, neighbour tap) ends it.
	if not map_walk_stepping:
		_cancel_map_walk()
	if dungeon_exit_pending:
		return
	var valid_directions := get_valid_directions()
	if not valid_directions.has(direction):
		return

	previous_location = current_location
	# A message belongs to the action that produced it: moving on clears it (DNG-16).
	explore_message = ""
	CombatRules.consume_movement_energy(player_state)
	current_location = valid_directions[direction]
	var was_visited := bool(current_location.get("visited", false))
	current_location["visible"] = true
	current_location["show"] = true
	_mark_visible_locations()

	# Sanctuaries apply on every entry (they are never marked visited; older saves may still
	# have a visited one, so the type is checked too). Other cells apply their effect once.
	if not was_visited or _is_sanctuary(current_location):
		_apply_current_location_effect()

	_render_map()
	_update_direction_buttons()
	_update_exploration_actions()
	_apply_player_stats()

	if _exit_dungeon_if_player_depleted():
		return

	if DungeonGenerator.is_monster_alive(current_location):
		# A new fight: its armor block refunds start again (DNG-37). Resuming a saved fight does not.
		CombatRules.start_fight(current_location)
		_show_monster_encounter(current_location)
	_warn_about_run_safety()
	_persist_run_checkpoint()

func _show_dungeon_explore_view() -> void:
	_activate_screen(dungeon_explore_view, AdSlotConfig.SCREEN_EXPLORE)
	_update_exploration_actions()
	if not dungeon.is_empty():
		_render_map()
	_update_monsters_left()

func _show_monster_encounter(location: Dictionary) -> void:
	active_monster_location = location
	_ensure_active_monster_max_stats()
	_update_monster_encounter()
	_show_explore_message("")
	_set_encounter_hint("")
	# Each encounter starts with an empty fight log and no numbers left from the previous one.
	fight_log.clear_entries()
	damage_numbers.clear()
	_clear_roll_displays()
	_update_monster_info_button()
	_activate_screen(monster_encounter_view, AdSlotConfig.SCREEN_ENCOUNTER)
	_update_fight_availability()

func _can_move_to(location: Dictionary) -> bool:
	if location.is_empty() or location.get("type") == DungeonGenerator.LOCATION_BLOCK:
		return false
	return true

func _mark_visible_locations() -> void:
	for location: Dictionary in dungeon.get("locations", []):
		location["canVisit"] = false
		var column_distance: int = abs(int(current_location["column"]) - int(location["column"]))
		var row_distance: int = abs(int(current_location["row"]) - int(location["row"]))

		if column_distance <= 1 and row_distance <= 1:
			location["visible"] = true

		if (column_distance == 1 and row_distance == 0) or (column_distance == 0 and row_distance == 1):
			location["show"] = true
			location["canVisit"] = _can_move_to(location)

	current_location["visible"] = true
	if current_location.get("type") != DungeonGenerator.LOCATION_MONSTER and current_location.get("type") != DungeonGenerator.LOCATION_QUEST and current_location.get("type") != DungeonGenerator.LOCATION_SANCTUARY:
		current_location["visited"] = true

func _render_map() -> void:
	for child: Node in map_grid.get_children():
		map_grid.remove_child(child)
		child.free()
	map_cells.clear()

	var window := _get_map_window()
	map_grid.columns = int(window["columns"])
	var cell_size := _get_map_cell_size()
	map_rendered_cell_size = cell_size
	map_player_marker = null
	var entrance_arrow := _get_entrance_arrow(window)

	for row in range(int(window["start_row"]), int(window["end_row"]) + 1):
		for column in range(int(window["start_column"]), int(window["end_column"]) + 1):
			var location: Dictionary = DungeonGenerator.get_location(dungeon, column, row)
			var cell := Control.new()
			cell.custom_minimum_size = Vector2(cell_size, cell_size)
			# Cells and everything drawn on them ignore the mouse: the map frame resolves taps.
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.set_meta(MAP_CELL_COORDINATES_META, Vector2i(column, row))
			var background := ColorRect.new()
			background.color = _get_location_color(location)
			background.set_anchors_preset(Control.PRESET_FULL_RECT)
			background.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_child(background)
			if _is_seen_wall(location):
				cell.add_child(_create_wall_pattern(cell_size))
			var icon_path := _get_location_icon_path(location)
			if icon_path != "":
				var icon := TextureRect.new()
				icon.name = "LocationIcon"
				icon.texture = load(icon_path)
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.set_anchors_preset(Control.PRESET_FULL_RECT)
				var inset := maxi(4, int(cell_size * 0.16))
				icon.offset_left = inset
				icon.offset_top = inset
				icon.offset_right = -inset
				icon.offset_bottom = -inset
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell.add_child(icon)
			if _is_visible_entrance(location):
				cell.add_child(_create_entrance_marker(cell_size))
			if not entrance_arrow.is_empty() and int(entrance_arrow["column"]) == column and int(entrance_arrow["row"]) == row:
				cell.add_child(_create_entrance_arrow(cell_size, float(entrance_arrow["angle"])))
			if _is_current_location(location):
				map_player_marker = _create_player_marker()
				cell.add_child(map_player_marker)
			map_grid.add_child(cell)
			map_cells.append(cell)
	# The map is redrawn after every move, kill and load, so the counter follows the dungeon.
	_update_monsters_left()
	# Callers update the HUD and the actions after drawing the map, so the sizes it measured may
	# be stale: check them again at the end of the frame (DNG-55).
	_queue_map_refit()

## True for the entrance cell once the player has seen it (always, since every run starts there).
func _is_visible_entrance(location: Dictionary) -> bool:
	return not location.is_empty() and location.get("type") == DungeonGenerator.LOCATION_ENTRANCE and bool(location.get("visible", false))

## A light-green ring inset inside the entrance cell (DNG-17), so the way out stands out from the
## other tiles. It is inset so the gold player ring, drawn at the cell edge, stays visible on top.
func _create_entrance_marker(cell_size: int) -> Panel:
	var marker := Panel.new()
	marker.name = "EntranceMarker"
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset := maxi(5, int(cell_size * 0.14))
	marker.offset_left = inset
	marker.offset_top = inset
	marker.offset_right = -inset
	marker.offset_bottom = -inset
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color.TRANSPARENT
	ring.border_color = ENTRANCE_HIGHLIGHT_COLOR
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(4)
	marker.add_theme_stylebox_override("panel", ring)
	return marker

## Where to point at the entrance when it is outside the visible map window (DNG-17).
## Returns {} when the entrance is inside the window (or the map has none). Otherwise returns the
## window cell nearest to the entrance ("column", "row": the entrance clamped into the window) and
## "angle", the rotation in radians from that cell toward the entrance (0 = right, y grows down).
func _get_entrance_arrow(window: Dictionary) -> Dictionary:
	if dungeon.is_empty():
		return {}
	var entrance := DungeonGenerator.get_entrance(dungeon)
	if entrance.is_empty():
		return {}
	var entrance_column := int(entrance["column"])
	var entrance_row := int(entrance["row"])
	var column := clampi(entrance_column, int(window["start_column"]), int(window["end_column"]))
	var row := clampi(entrance_row, int(window["start_row"]), int(window["end_row"]))
	if column == entrance_column and row == entrance_row:
		return {}
	return {
		"column": column,
		"row": row,
		"angle": atan2(float(entrance_row - row), float(entrance_column - column)),
	}

## A light-green arrow over an edge cell of the map window, rotated by `angle` so it points to the
## entrance hidden outside the window.
func _create_entrance_arrow(cell_size: int, angle: float) -> TextureRect:
	var arrow := TextureRect.new()
	arrow.name = "EntranceArrow"
	arrow.texture = load(ENTRANCE_ARROW_ICON)
	arrow.modulate = ENTRANCE_HIGHLIGHT_COLOR
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Explicit size (no anchors) so the rotation pivot is known before the first layout.
	var inset := maxi(3, int(cell_size * 0.18))
	arrow.position = Vector2(inset, inset)
	arrow.size = Vector2(cell_size - inset * 2, cell_size - inset * 2)
	arrow.pivot_offset = arrow.size / 2.0
	arrow.rotation = angle
	return arrow

func _is_current_location(location: Dictionary) -> bool:
	if location.is_empty() or current_location.is_empty():
		return false
	return int(location["column"]) == int(current_location["column"]) and int(location["row"]) == int(current_location["row"])

## A gold ring drawn over the player's cell; visible on every tile colour, including the entrance.
func _create_player_marker() -> Panel:
	var marker := Panel.new()
	marker.name = "PlayerMarker"
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color.TRANSPARENT
	ring.border_color = UiTheme.ACCENT_BRIGHT
	ring.set_border_width_all(4)
	ring.set_corner_radius_all(6)
	marker.add_theme_stylebox_override("panel", ring)
	return marker

## Cell size from the space left after the HUD and action area, so the map never clips and
## does not resize when transient content (feedback text, Collect Treasure) appears.
func _get_map_cell_size() -> int:
	var columns: int = mini(int(dungeon["number_of_columns"]), MAP_VIEW_COLUMNS)
	var rows: int = mini(int(dungeon["number_of_rows"]), MAP_VIEW_ROWS)
	var content := _get_content_size(false)
	var map_area := $DungeonExploreView/MapArea as MarginContainer
	var margin_h := map_area.get_theme_constant("margin_left") + map_area.get_theme_constant("margin_right")
	var margin_v := map_area.get_theme_constant("margin_top") + map_area.get_theme_constant("margin_bottom")
	var hud_height := explore_hud.get_combined_minimum_size().y if is_instance_valid(explore_hud) else 0.0
	var actions_height := ($DungeonExploreView/ExploreActions as Control).get_combined_minimum_size().y
	var separation := float(map_grid.get_theme_constant("h_separation"))
	var frame := float(MAP_FRAME_PADDING * 2)
	var available_width: float = content.x - margin_h - frame - separation * (columns - 1)
	var available_height: float = content.y - hud_height - actions_height - margin_v - frame - separation * (rows - 1)
	var width_cell_size: int = floori(available_width / float(columns))
	var height_cell_size: int = floori(available_height / float(rows))
	return clampi(mini(width_cell_size, height_cell_size), MAP_CELL_MIN, MAP_CELL_MAX)

## Tile colour of a map cell: unseen, entrance, wall, sanctuary (always, as it never gets used
## up), visited, monster, treasure or plain floor, in that order of priority.
func _get_location_color(location: Dictionary) -> Color:
	if location.is_empty() or not bool(location.get("visible", false)):
		return LOCATION_COLOR_UNSEEN
	if location["type"] == DungeonGenerator.LOCATION_ENTRANCE:
		return LOCATION_COLOR_ENTRANCE
	if location["type"] == DungeonGenerator.LOCATION_BLOCK:
		return LOCATION_COLOR_BLOCK
	# A sanctuary stays blue for the whole run because it can be used again any number of times.
	if location["type"] == DungeonGenerator.LOCATION_SANCTUARY:
		return LOCATION_COLOR_SANCTUARY
	if bool(location.get("visited", false)):
		return LOCATION_COLOR_VISITED
	if location["type"] == DungeonGenerator.LOCATION_MONSTER:
		return LOCATION_COLOR_MONSTER
	if location["type"] == DungeonGenerator.LOCATION_QUEST:
		return LOCATION_COLOR_QUEST
	return LOCATION_COLOR_FLOOR

## True for a wall cell (BLOCK) the player has already seen; unseen walls look like any other
## unexplored cell until they are discovered.
func _is_seen_wall(location: Dictionary) -> bool:
	return not location.is_empty() and bool(location.get("visible", false)) and location.get("type") == DungeonGenerator.LOCATION_BLOCK

## Brick pattern drawn over a seen wall cell (DNG-33), so a wall never reads as unexplored
## darkness: a light stone edge and dark mortar joints that split the cell into three courses of
## bricks with staggered vertical joints. Drawn in code, scaled to `cell_size`, ignores taps.
func _create_wall_pattern(cell_size: int) -> Panel:
	var wall := Panel.new()
	wall.name = WALL_PATTERN_NODE_NAME
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall.set_anchors_preset(Control.PRESET_FULL_RECT)
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color.TRANSPARENT
	edge.border_color = WALL_EDGE_COLOR
	edge.set_border_width_all(maxi(2, int(cell_size * 0.06)))
	wall.add_theme_stylebox_override("panel", edge)
	var size := float(cell_size)
	var course := size / 3.0
	var joint := float(maxi(2, int(cell_size * 0.06)))
	# Horizontal mortar between the three courses.
	for course_index: int in [1, 2]:
		_add_wall_joint(wall, Rect2(0.0, course * course_index - joint / 2.0, size, joint))
	# Vertical joints: in the middle of the top and bottom courses, at the quarters of the middle one.
	for course_index: int in [0, 2]:
		_add_wall_joint(wall, Rect2(size / 2.0 - joint / 2.0, course * course_index, joint, course))
	for fraction: float in [0.25, 0.75]:
		_add_wall_joint(wall, Rect2(size * fraction - joint / 2.0, course, joint, course))
	return wall

## Adds one dark mortar line covering `rect` (in cell coordinates) to the wall pattern `wall`.
func _add_wall_joint(wall: Control, rect: Rect2) -> void:
	var line := ColorRect.new()
	line.color = WALL_MORTAR_COLOR
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = rect.position
	line.size = rect.size
	wall.add_child(line)

# --- Map cell taps (DNG-20) ----------------------------------------------------------------

## Lets the player tap a map cell to move there (DNG-20) or walk there step by step (DNG-33).
## The map frame takes every tap on the map (the cells and their markers ignore the mouse), so the
## entrance ring, the arrow to the entrance and the player ring never swallow a tap. Taps go
## through _input first, so the screen-change input cooldown applies to them like to any button.
## Also creates the timer that paces the steps of a walk.
func _enable_map_cell_taps() -> void:
	var map_frame := map_grid.get_parent() as Control
	map_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	var on_map_input := Callable(self, "_on_map_frame_gui_input")
	if not map_frame.gui_input.is_connected(on_map_input):
		map_frame.gui_input.connect(on_map_input)
	if not is_instance_valid(map_walk_timer):
		map_walk_timer = Timer.new()
		map_walk_timer.name = "MapWalkTimer"
		map_walk_timer.one_shot = true
		map_walk_timer.timeout.connect(_continue_map_walk)
		add_child(map_walk_timer)

## Handles a press or release on the map frame. On Android a touch arrives as an emulated left
## mouse button, the same events the D-pad buttons use. The press remembers the tapped cell; the
## release on that same cell acts on it through _on_map_cell_tapped().
func _on_map_frame_gui_input(event: InputEvent) -> void:
	var mouse_button := event as InputEventMouseButton
	if mouse_button == null or mouse_button.button_index != MOUSE_BUTTON_LEFT:
		return
	var map_frame := map_grid.get_parent() as Control
	var cell := _get_tapped_map_cell(mouse_button.position - map_grid.position)
	if mouse_button.pressed:
		map_tap_pressed_cell = cell
	else:
		var released_on_pressed_cell := cell != NO_MAP_CELL and cell == map_tap_pressed_cell
		map_tap_pressed_cell = NO_MAP_CELL
		if released_on_pressed_cell:
			_on_map_cell_tapped(cell)
	map_frame.accept_event()

## Coordinates of the map cell that contains `grid_position` (in MapGrid coordinates), or
## NO_MAP_CELL when the point is on no cell. The four neighbours of the player come first and
## keep their enlarged DNG-20 tap targets (_get_tapped_neighbour_cell); any other cell reacts on
## its drawn rect plus half the gap to the next cell.
func _get_tapped_map_cell(grid_position: Vector2) -> Vector2i:
	var neighbour := _get_tapped_neighbour_cell(grid_position)
	if neighbour != NO_MAP_CELL:
		return neighbour
	var half_gap := float(map_grid.get_theme_constant("h_separation")) / 2.0
	for cell: Control in map_cells:
		if cell.get_rect().grow(half_gap).has_point(grid_position):
			return cell.get_meta(MAP_CELL_COORDINATES_META, NO_MAP_CELL)
	return NO_MAP_CELL

## Coordinates of the map cell next to the player (up, down, left or right) that contains
## `grid_position` (in MapGrid coordinates), or NO_MAP_CELL when the point is on no such cell.
## Each neighbour reacts in at least MAP_CELL_TAP_TARGET_MIN around its centre, even when the
## cells are drawn smaller; where two targets overlap, the cell whose centre is nearer wins.
func _get_tapped_neighbour_cell(grid_position: Vector2) -> Vector2i:
	if current_location.is_empty():
		return NO_MAP_CELL
	var player := _location_cell(current_location)
	var best_cell := NO_MAP_CELL
	var best_distance := INF
	for cell: Control in map_cells:
		var coordinates: Vector2i = cell.get_meta(MAP_CELL_COORDINATES_META, NO_MAP_CELL)
		if _get_direction_to(player, coordinates) == "":
			continue
		var target := _get_map_cell_tap_target(cell.get_rect())
		var distance := grid_position.distance_to(target.get_center())
		if target.has_point(grid_position) and distance < best_distance:
			best_cell = coordinates
			best_distance = distance
	return best_cell

## Grid coordinates Vector2i(column, row) of a dungeon `location`.
func _location_cell(location: Dictionary) -> Vector2i:
	return Vector2i(int(location["column"]), int(location["row"]))

# --- Walk to a tapped map cell (DNG-33) ----------------------------------------------------
#
# A tap on any map cell other than the player's own walks there along the shortest known path
# (DungeonPaths.find_walk_path). Each step is a normal move_player() call, so energy, location
# effects, encounters, warnings and saves are exactly those of the D-pad. The walk stops after a
# step that raised anything worth the player's attention (see _map_walk_step_raised_event) and
# is cancelled by any other move or action. It walks over the green entrance like any other
# cell and only ends there when the entrance is the tapped cell (DNG-53 a). A seen wall or a
# cell with no known path only shows a short message on the exploration feedback line. A tap on
# the player's own cell, after fleeing its monster, starts that fight again (DNG-53 c).

## Acts on a tap on the map cell `cell`: stops a running walk, then shows the wall or
## unreachable message, or starts walking to the cell. A tap on the player's own cell stops the
## walk, and re-engages a monster the player fled from on that cell (DNG-53 c).
func _on_map_cell_tapped(cell: Vector2i) -> void:
	_cancel_map_walk()
	if dungeon.is_empty() or current_location.is_empty() or dungeon_exit_pending:
		return
	var target := DungeonGenerator.get_location(dungeon, cell.x, cell.y)
	if target.is_empty():
		return
	if _is_current_location(target):
		_reengage_fled_monster()
		return
	if _is_seen_wall(target):
		_show_explore_message(tr(MAP_TAP_WALL_KEY))
		return
	var path := DungeonPaths.find_walk_path(dungeon, current_location, target)
	if path.is_empty():
		_show_explore_message(tr(MAP_TAP_UNREACHABLE_KEY))
		return
	map_walk_path = path
	_continue_map_walk()

## Takes the next steps of the walk: all of them at once when map_walk_step_seconds is 0 or
## less, otherwise one step and then waits for map_walk_timer. Ends the walk when a step cannot
## be taken or raised an event.
func _continue_map_walk() -> void:
	while not map_walk_path.is_empty():
		if not _take_map_walk_step():
			_cancel_map_walk()
			return
		if not map_walk_path.is_empty() and map_walk_step_seconds > 0.0:
			map_walk_timer.start(map_walk_step_seconds)
			return

## Takes one step of the walk with move_player(). Returns true when the walk may go on: the
## step was taken and raised nothing. The destination of a walk may be a cell not seen before;
## when the step next to it reveals a wall, the walk stops there with the wall message.
func _take_map_walk_step() -> bool:
	if not _is_map_walk_unobstructed():
		return false
	var next_cell: Vector2i = map_walk_path.pop_front()
	var next_location := DungeonGenerator.get_location(dungeon, next_cell.x, next_cell.y)
	if _is_seen_wall(next_location):
		_show_explore_message(tr(MAP_TAP_WALL_KEY))
		return false
	var direction := _get_direction_to(_location_cell(current_location), next_cell)
	if direction == "" or not get_valid_directions().has(direction):
		return false
	map_walk_stepping = true
	move_player(direction)
	map_walk_stepping = false
	if current_location.is_empty() or _location_cell(current_location) != next_cell:
		return false
	return not _map_walk_step_raised_event()

## True when the exploration screen is in charge: a run is going on, the exploration view is
## shown and no dialog, result, overlay or popup is open over it.
func _is_map_walk_unobstructed() -> bool:
	if dungeon.is_empty() or current_location.is_empty() or dungeon_exit_pending:
		return false
	if not dungeon_explore_view.visible:
		return false
	for overlay: Control in [game_result_modal, fight_victory_modal, action_confirmation, damage_overlay,
			monster_info_modal, tutorial_overlay, stat_help_popup, level_allocation_view, settings_view]:
		if is_instance_valid(overlay) and overlay.visible:
			return false
	return true

## True when the step just taken needs the player's attention, so the walk stops there: a fight
## started, the run ended or a warning, result or overlay opened, the cell showed a message
## (e.g. a sanctuary) or it holds a treasure to collect. The green entrance is not an event: a
## walk to a cell beyond it passes through (DNG-53 a); a walk to the entrance ends there anyway.
func _map_walk_step_raised_event() -> bool:
	if not _is_map_walk_unobstructed() or not active_monster_location.is_empty():
		return true
	return explore_message != "" or collect_treasure_button.visible

## Starts the fight again with the living monster on the player's own cell, which is only
## possible after fleeing from it (stepping on a monster always starts its fight).
## Does nothing on a cell without a living monster (DNG-53 c).
func _reengage_fled_monster() -> void:
	if not active_monster_location.is_empty() or not DungeonGenerator.is_monster_alive(current_location):
		return
	CombatRules.start_fight(current_location)  # A new fight: armor block refunds start again (DNG-37).
	_show_monster_encounter(current_location)
	_persist_run_checkpoint()

## Stops the walk to a tapped map cell, if any: drops the remaining steps and the pending timer.
func _cancel_map_walk() -> void:
	map_walk_path.clear()
	if is_instance_valid(map_walk_timer):
		map_walk_timer.stop()

## True while a walk to a tapped map cell still has steps to take (read by the tests).
func is_map_walk_active() -> bool:
	return not map_walk_path.is_empty()

## The direction that leads from `from` to `to` when they are orthogonal neighbours, else "".
func _get_direction_to(from: Vector2i, to: Vector2i) -> String:
	for direction: String in DIRECTION_OFFSETS:
		if from + (DIRECTION_OFFSETS[direction] as Vector2i) == to:
			return direction
	return ""

## The tap area of a map cell: its rect, grown around its centre to at least
## MAP_CELL_TAP_TARGET_MIN wide and tall.
func _get_map_cell_tap_target(cell_rect: Rect2) -> Rect2:
	var grow_x := maxf(0.0, (MAP_CELL_TAP_TARGET_MIN - cell_rect.size.x) / 2.0)
	var grow_y := maxf(0.0, (MAP_CELL_TAP_TARGET_MIN - cell_rect.size.y) / 2.0)
	return cell_rect.grow_individual(grow_x, grow_y, grow_x, grow_y)

func _update_direction_buttons() -> void:
	var valid := get_valid_directions()
	move_up_button.visible = true
	move_down_button.visible = true
	move_left_button.visible = true
	move_right_button.visible = true
	move_left_button.disabled = not valid.has("left")
	move_right_button.disabled = not valid.has("right")
	move_up_button.disabled = not valid.has("up")
	move_down_button.disabled = not valid.has("down")

func _apply_direction_icons() -> void:
	var buttons := {"left": move_left_button, "right": move_right_button, "up": move_up_button, "down": move_down_button}
	for direction: String in buttons:
		var button := buttons[direction] as Button
		button.text = ""
		button.icon = load(String(DIRECTION_ICON_PATHS[direction]))
	_apply_direction_tooltips()

## Translated tooltips for the D-pad arrows (they have icons, not text).
func _apply_direction_tooltips() -> void:
	var buttons := {"left": move_left_button, "right": move_right_button, "up": move_up_button, "down": move_down_button}
	for direction: String in buttons:
		(buttons[direction] as Button).tooltip_text = tr(String(DIRECTION_TOOLTIP_KEYS[direction]))

func _update_monster_encounter() -> void:
	var monster := active_monster_location.get("content", {}) as Dictionary
	monster_image.visible = false
	encounter_player_image.visible = false
	monster_image_asset.texture = load(_get_monster_asset_path(monster))
	var display_name := _get_monster_display_name(monster)
	monster_image.text = display_name
	monster_name.text = _get_monster_name_with_level(display_name, int(monster.get("level", 1)))
	_fit_monster_name_font()
	monster_stats.visible = false
	encounter_player_stats.visible = false
	# The monster's bars leave the player-only help sentences out (DNG-58 c).
	_populate_stat_bars(monster_stat_bars, MONSTER_STATS, _normalize_monster_stat_source(monster), true,
		{StatHelp.HELP_CONTEXT_MONSTER: true})
	# The player's bars show the armour the fight rolls use, Shield Wall included (DNG-58 a).
	_populate_stat_bars(encounter_player_stat_bars, ENCOUNTER_PLAYER_STATS, get_fight_player_stat_source(), true,
		_get_fight_player_help_context())
	_update_monster_info_button()
	_update_fight_availability()

## Player stats as the fight panel shows them (DNG-58 a): a copy of player_state whose armour
## (current and maximum) includes the armour a class passive adds in fights (Shield Wall: a
## level-10+ Knight with 16 armor reads "18/18"), the same value CombatRules._get_armor() uses in
## the fight rolls. Only the fight panel reads it; the hub and Level Up keep the base stat.
func get_fight_player_stat_source() -> Dictionary:
	var fight_armor_bonus := CombatRules.get_passive_amount(player_state, CombatRules.PASSIVE_EFFECT_ARMOR_BOOST)
	if fight_armor_bonus <= 0:
		return player_state
	var source := player_state.duplicate()
	source["armor"] = int(player_state.get("armor", 0)) + fight_armor_bonus
	source["current_armor"] = int(player_state.get("current_armor", player_state.get("armor", 0))) + fight_armor_bonus
	return source

## Stat help context of the player's bars on the fight panel (DNG-58 a): with a fight armour
## bonus, the Armor help names it ("Shield Wall adds +2 armor in fights; this bar already counts
## it."), so the higher number than on the hub is explained. {} without a bonus.
func _get_fight_player_help_context() -> Dictionary:
	var fight_armor_bonus := CombatRules.get_passive_amount(player_state, CombatRules.PASSIVE_EFFECT_ARMOR_BOOST)
	if fight_armor_bonus <= 0:
		return {}
	return {
		StatHelp.HELP_CONTEXT_FIGHT_ARMOR_BONUS: fight_armor_bonus,
		StatHelp.HELP_CONTEXT_FIGHT_ARMOR_BONUS_NAME: CombatRules.get_passive_name(player_state, CombatRules.PASSIVE_EFFECT_ARMOR_BOOST),
	}

## Encounter header "<name> Lv. <level>" whose level never wraps apart from its "Lv." / "Nv."
## prefix: the space before the number becomes a non-breaking space (DNG-48).
func _get_monster_name_with_level(display_name: String, level: int) -> String:
	var level_text := str(level)
	var text: String = tr(MONSTER_NAME_LEVEL_KEY) % [display_name, level_text]
	var space_index := text.rfind(" " + level_text)
	if space_index < 0:
		return text
	return text.substr(0, space_index) + NO_BREAK_SPACE + text.substr(space_index + 1)

## Shrinks the encounter monster name font (from the HeaderLabel size down to
## MONSTER_NAME_MIN_FONT_SIZE) until the name fits on one line of its column, so a long name such
## as "Murciélago Nv. 25" does not take two lines and push the fight screen off the top (DNG-48).
## Longer names still wrap at the smallest size. Runs again whenever the label is resized.
func _fit_monster_name_font() -> void:
	var available_width := monster_name.size.x
	if available_width <= 0.0:
		return  # Not laid out yet; the resized signal calls this again.
	var font := monster_name.get_theme_font("font")
	var font_size := UiTheme.FONT_HEADER
	while font_size > MONSTER_NAME_MIN_FONT_SIZE and font.get_string_size(monster_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available_width:
		font_size -= 1
	monster_name.add_theme_font_size_override("font_size", font_size)

## Translated monster name for the UI; the data keeps the English name (used for its art).
func _get_monster_display_name(monster: Dictionary) -> String:
	var english_name := String(monster.get("name", ""))
	if english_name.is_empty():
		return tr(FALLBACK_MONSTER_NAME_KEY)
	return LocalizedNames.monster(english_name)

## Refreshes the attack buttons; each attack that cannot be paid is disabled with its reason
## inside the button (DNG-25). Only when no attack at all can be paid does the hint line also
## say so (Flee stays available). That cannot start in the middle of a fight: every attack
## costs energy and a run ends as soon as energy reaches 0.
func _update_fight_availability() -> void:
	_refresh_attack_buttons()
	if dungeon_exit_pending or CombatRules.can_afford_any_attack(player_state):
		return
	var hint := tr(CANNOT_AFFORD_ATTACK_KEY)
	if not encounter_feedback.text.contains(hint):
		_set_encounter_hint(("%s %s" % [encounter_feedback.text, hint]).strip_edges())

## One fight round with the attack `attack_id` (DNG-25), as chosen with an attack button;
## "" uses the player's first attack (Strike). Does nothing while the run is ending.
func _fight(attack_id: String = "") -> void:
	if active_monster_location.is_empty() or dungeon_exit_pending:
		return
	var previous_life := int(player_state.get("current_life", 0))
	var result: Dictionary = CombatRules.attack_monster(player_state, active_monster_location, next_attack_roll, next_dodge_roll, next_counter_roll, next_player_dodge_roll, -1, attack_id)
	next_attack_roll = -1.0
	next_counter_roll = -1.0
	next_dodge_roll = -1.0
	next_player_dodge_roll = -1.0
	# The fight log and floating numbers explain the round; the hint line only says why an
	# attack could not be made.
	_set_encounter_hint(tr(String(result["message_key"])) if bool(result.get("insufficient_resources", false)) else "")
	var round_entries := _show_combat_entries(CombatFeedback.entries_for_attack(result, _active_monster_data_name(), String(result.get("attack_name", ""))))
	_update_roll_displays(result)
	_apply_player_stats()

	# Victory is resolved first: a winning blow that spends the last energy still completes the
	# dungeon (and keeps the defeated monster defeated) before depletion is checked.
	if bool(result.get("monster_defeated", false)):
		var experience_gained := int(result.get("experience_gained", 0))
		var defeated_monster := active_monster_location.get("content", {}) as Dictionary
		active_monster_location = {}
		_render_map()
		_update_direction_buttons()
		# The last kill completes the dungeon: its result modal also names the defeated monster,
		# so the player sees one result instead of a victory screen stacked on the completion.
		if _complete_dungeon_if_ready(experience_gained, _format_victory_lines(defeated_monster, experience_gained, false)):
			return
		# A kill that spent the last energy ends the run; the depletion result explains it.
		if _exit_dungeon_if_player_depleted():
			return
		_show_dungeon_explore_view()
		_show_explore_message("")
		_show_fight_victory(defeated_monster, experience_gained, int(result.get("passive_energy_restored", 0)))
		_warn_about_run_safety()  # Waits for the victory screen to be dismissed.
		_persist_run_checkpoint()
		return

	if _exit_dungeon_if_player_depleted():
		return

	if int(player_state.get("current_life", 0)) < previous_life:
		_show_damage_overlay(_damage_overlay_message(round_entries, result))
	_update_monster_encounter()
	_warn_about_run_safety()
	_persist_run_checkpoint()

## Applies the effect of the cell the player just entered. Today only a sanctuary has one: it
## fully restores life, energy and mana on every entry and shows its message, which also stops a
## tap-to-walk there (see _map_walk_step_raised_event).
func _apply_current_location_effect() -> void:
	if _is_sanctuary(current_location):
		var result: Dictionary = CombatRules.apply_sanctuary(player_state)
		_show_explore_message(tr(String(result.get("message_key", "COMBAT_SANCTUARY"))))

## True when `location` is a sanctuary cell.
func _is_sanctuary(location: Dictionary) -> bool:
	return location.get("type") == DungeonGenerator.LOCATION_SANCTUARY

## Rest action of the exploration view. Does nothing while the run is ending, during a monster
## encounter, or when CombatRules blocks it (no mana, or life and energy already full: the
## button is then disabled and the reason is shown). Otherwise shows the exact result,
## e.g. "+3 life, +5 energy, −5 mana", until the next move.
func _rest() -> void:
	_cancel_map_walk()
	if dungeon_exit_pending or not active_monster_location.is_empty():
		return
	var result: Dictionary = CombatRules.rest(player_state)
	if not bool(result.get("rested", false)):
		_update_exploration_actions()  # Keeps the button disabled and its reason visible.
		return
	_show_explore_message(_format_rest_result(result))
	_apply_player_stats()
	_update_exploration_actions()
	# Rest only adds life and energy, so it can never deplete the player: just save the run.
	_persist_run_checkpoint()

## Localized rest result line from a successful CombatRules.rest() result. Parts whose amount is
## 0 are left out (DNG-52): resting with full life says "+2 energy, −5 mana", not "+0 life".
func _format_rest_result(result: Dictionary) -> String:
	var parts: Array[String] = []
	var life_restored := int(result.get("life_restored", 0))
	var energy_restored := int(result.get("energy_restored", 0))
	var mana_spent := int(result.get("mana_spent", 0))
	if life_restored != 0:
		parts.append(tr(REST_RESULT_LIFE_KEY).format({"life": life_restored}))
	if energy_restored != 0:
		parts.append(tr(REST_RESULT_ENERGY_KEY).format({"energy": energy_restored}))
	if mana_spent != 0:
		parts.append(tr(REST_RESULT_MANA_KEY).format({"mana": mana_spent}))
	return REST_RESULT_SEPARATOR.join(parts)

## Localized reason why Rest is disabled right now, or "" when it can be used (or the run is
## ending, when every action is disabled anyway).
func _get_rest_block_hint() -> String:
	if dungeon_exit_pending:
		return ""
	var reason := CombatRules.get_rest_block_reason(player_state)
	if reason == "":
		return ""
	var hint := tr(String(REST_BLOCKED_KEYS[reason]))
	if reason == CombatRules.REST_BLOCKED_NO_MANA:
		return hint % str(CombatRules.REST_MANA_COST)  # "Needs 5 mana"
	return hint

## Sets the message of the last exploration action and refreshes the feedback label.
func _show_explore_message(message: String) -> void:
	explore_message = message
	_refresh_explore_feedback()

## Feedback label under the map: only the message of the last action. Why Rest is disabled is
## shown inside the Rest button (DNG-36), so it does not read like a stale message. A message
## that would wrap only its last word ("…restaurados al / máximo.") breaks before its last two
## words instead (DNG-55); the label calls this again when its width changes.
func _refresh_explore_feedback() -> void:
	if not is_instance_valid(explore_feedback):
		return
	var margins := explore_feedback.get_theme_stylebox("normal").get_minimum_size().x
	explore_feedback.text = TextWrap.avoid_orphan_word(explore_message, explore_feedback.get_theme_font("font"),
		explore_feedback.get_theme_font_size("font_size"), explore_feedback.size.x - margins)

## Shows the Rest reason inside the disabled Rest button and moves the button label up to make
## room for it; with no reason the button looks as before (DNG-36).
func _update_rest_hint() -> void:
	if not is_instance_valid(rest_hint_label):
		return
	var hint := _get_rest_block_hint()
	rest_hint_label.text = hint
	rest_hint_label.visible = hint != ""
	if hint != "":
		rest_button.add_theme_stylebox_override("disabled", rest_disabled_with_reason_style)
	else:
		rest_button.remove_theme_stylebox_override("disabled")

## Localized reason why Retreat is disabled, or "" when the player stands on the entrance, is not
## in a dungeon, or the run is ending. Away from the entrance it also says how far the entrance
## is (DNG-29): "Retreat at the green entrance: 6 steps · 7 energy". Without a known walkable path
## (never expected: the player always came from the entrance) it falls back to "Return to the
## green entrance to retreat" (DNG-17).
func _get_retreat_block_hint() -> String:
	if dungeon_exit_pending or dungeon.is_empty() or current_location.is_empty():
		return ""
	if current_location.get("type") == DungeonGenerator.LOCATION_ENTRANCE:
		return ""
	var steps := get_steps_to_entrance()
	if steps == DungeonPaths.NO_PATH:
		return tr(RETREAT_BLOCKED_KEY)
	var key := RETURN_COST_ONE_STEP_KEY if steps == 1 else RETURN_COST_KEY
	return tr(key).format({"steps": steps, "energy": DungeonPaths.return_energy_cost(steps)})

## Moves on the shortest known walkable path from the player to the entrance (0 on the
## entrance), or DungeonPaths.NO_PATH when there is no run or no such path.
func get_steps_to_entrance() -> int:
	if dungeon.is_empty() or current_location.is_empty():
		return DungeonPaths.NO_PATH
	return DungeonPaths.steps_to_entrance(dungeon, current_location)

## True when the player is away from the entrance and the energy left is at most the energy
## needed to walk back and Retreat plus RETURN_COST_MARGIN_STEPS steps (or already below it).
func is_return_energy_tight() -> bool:
	var steps := get_steps_to_entrance()
	if steps <= 0:
		return false  # On the entrance, or no known path.
	var margin := RETURN_COST_MARGIN_STEPS * CombatRules.ENERGY_MOVE_COST
	return int(player_state.get("current_energy", 0)) <= DungeonPaths.return_energy_cost(steps) + margin

## Shows the Retreat reason and the way back in its caption (empty when Retreat can be used),
## in the warning colour while the energy left is tight for the way back.
func _update_retreat_hint() -> void:
	if not is_instance_valid(retreat_hint_label):
		return
	retreat_hint_label.text = _get_retreat_block_hint()
	if retreat_hint_label.text != "" and is_return_energy_tight():
		retreat_hint_label.add_theme_color_override("font_color", RETURN_COST_WARNING_COLOR)
	else:
		retreat_hint_label.remove_theme_color_override("font_color")

## Caption under the Rest/Retreat row for the Retreat reason (DNG-17) and the way back to the
## entrance (DNG-29). It has its own line, apart from the feedback label, so the reason is always
## visible next to the button. It never wraps and keeps its height when empty, so the map cell
## size does not change when it appears: the return cost reuses this reserved line instead of
## adding a row, which would shrink the height-limited map cells.
func _add_retreat_hint() -> void:
	retreat_hint_label = _create_label("RetreatHint", &"CaptionLabel", false)
	retreat_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	retreat_hint_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	retreat_hint_label.clip_text = true
	retreat_hint_label.custom_minimum_size = Vector2(0, RETREAT_HINT_HEIGHT)
	retreat_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stack := $DungeonExploreView/ExploreActions/ExploreActionStack as VBoxContainer
	var secondary_actions := stack.get_node("ExploreSecondaryActions")
	stack.add_child(retreat_hint_label)
	stack.move_child(retreat_hint_label, secondary_actions.get_index() + 1)

## Caption with the Rest reason drawn inside the Rest button, under its label (DNG-36). The
## Retreat caption under the Rest/Retreat row is taken by the Retreat reason and its distance to
## the entrance, so the Rest reason uses the bottom of its own button: no new line, the map keeps
## its size. While a reason is shown, the disabled style gets a larger bottom margin so the
## button label moves up and the two never overlap; the button keeps its size.
func _add_rest_hint() -> void:
	rest_hint_label = _create_label("RestHint", &"CaptionLabel", false)
	rest_hint_label.add_theme_font_size_override("font_size", ACTION_HINT_FONT_SIZE)
	rest_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rest_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rest_hint_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rest_hint_label.clip_text = true
	rest_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Anchored along the bottom edge of the button, inside its border.
	rest_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	rest_hint_label.offset_left = 4
	rest_hint_label.offset_right = -4
	rest_hint_label.offset_top = -(REST_HINT_HEIGHT + REST_HINT_BOTTOM_GAP)
	rest_hint_label.offset_bottom = -REST_HINT_BOTTOM_GAP
	rest_hint_label.visible = false
	rest_button.add_child(rest_hint_label)
	rest_disabled_with_reason_style = (rest_button.get_theme_stylebox("disabled") as StyleBoxFlat).duplicate()
	rest_disabled_with_reason_style.content_margin_top = 2
	rest_disabled_with_reason_style.content_margin_bottom = REST_HINT_HEIGHT + REST_HINT_BOTTOM_GAP

## Collect Treasure sits on top of the exploration feedback line (DNG-20). The feedback line
## always keeps at least one button height, so showing or hiding the button never moves or
## resizes the map, the D-pad, Rest or Retreat. Sharing the line (instead of a separate
## always-reserved row) keeps the map as large as before; while the button is visible it covers
## the feedback text, which is fine because the treasure is then the only thing to act on.
## The button is anchored to fill the line, so a long label is trimmed instead of wrapping.
func _add_collect_treasure_button() -> void:
	explore_feedback.custom_minimum_size.y = maxf(explore_feedback.custom_minimum_size.y, UiTheme.BUTTON_HEIGHT)
	collect_treasure_button = Button.new()
	collect_treasure_button.name = "CollectTreasureButton"
	collect_treasure_button.theme_type_variation = &"CompactPrimaryButton"
	collect_treasure_button.custom_minimum_size = Vector2(0, UiTheme.BUTTON_HEIGHT)
	collect_treasure_button.set_anchors_preset(Control.PRESET_FULL_RECT)
	collect_treasure_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	collect_treasure_button.clip_text = true
	collect_treasure_button.visible = false
	explore_feedback.add_child(collect_treasure_button)

func _collect_treasure() -> void:
	_cancel_map_walk()
	if dungeon_exit_pending or current_location.is_empty() or current_location.get("type") != DungeonGenerator.LOCATION_QUEST or bool(current_location.get("visited", false)):
		return
	var previous_life := int(player_state.get("current_life", 0))
	var result: Dictionary = CombatRules.resolve_quest(player_state, current_location, next_quest_roll)
	next_quest_roll = -1.0
	var treasure_message := format_treasure_result(result)
	_show_explore_message(treasure_message)
	_render_map()
	_update_direction_buttons()
	_update_exploration_actions()
	_apply_player_stats()

	if _exit_dungeon_if_player_depleted():
		return
	if int(player_state.get("current_life", 0)) < previous_life:
		_show_damage_overlay(treasure_message)
	_warn_about_run_safety()
	_persist_run_checkpoint()

## Treasure result line with the real amounts from resolve_quest() (DNG-32):
## "Treasure! +12 run XP, +3 energy" on success, "It was a trap: −2 life" on a trap.
func format_treasure_result(result: Dictionary) -> String:
	if bool(result.get("success", false)):
		return tr(TREASURE_SUCCESS_KEY).format({
			"xp": int(result.get("experience_gained", 0)),
			"energy": int(result.get("energy_restored", 0)),
		})
	return tr(TREASURE_TRAP_KEY).format({"life": int(result.get("life_lost", CombatRules.QUEST_FAILURE_DAMAGE))})

func _exit_dungeon_if_player_depleted() -> bool:
	if int(player_state.get("current_life", 0)) > 0 and int(player_state.get("current_energy", 0)) > 0:
		return false
	if dungeon_exit_pending:
		return true

	if int(player_state.get("current_life", 0)) <= 0:
		_begin_death_exit(tr(DUNGEON_LIFE_DEPLETED_KEY))
	else:
		# Captured before the depletion rules reset it, so the result can say what the run cost.
		var lost_line := _format_experience_lost(int(player_state.get("dungeon_experience", 0)))
		CombatRules.discard_dungeon_experience(player_state)
		CombatRules.restore_status_after_alive_exit(player_state)
		_persist_player_state()
		pending_game_result_title = tr(RESULT_ENDED_TITLE_KEY)
		pending_game_result_message = _join_lines([tr(DUNGEON_ENERGY_DEPLETED_KEY), lost_line])
		_begin_depleted_dungeon_exit(tr(DUNGEON_ENERGY_DEPLETED_KEY), lost_line)
	return true

## Ends the run as a death, the one path shared by life reaching 0 and abandoning (DNG-54):
## applies CombatRules.apply_death_sequel() (run XP lost, maximum life penalty, save deleted when
## maximum life reaches 0), saves (or deletes the save), then shows `cause` with what the death
## cost, first over the map and then as the Defeat / Game over result.
func _begin_death_exit(cause: String) -> void:
	# Captured before the death rule resets it, so the result can say what the run cost.
	var lost_line := _format_experience_lost(int(player_state.get("dungeon_experience", 0)))
	var death_result := CombatRules.apply_death_sequel(player_state)
	_persist_player_state()
	# {penalty} in the death message is the maximum life just lost (DNG-35).
	var death_message := tr(String(death_result.get("message_key", "COMBAT_DEATH_SEQUEL"))).format({"penalty": int(death_result.get("sequel_amount", 0))})
	var death_details := _join_lines([lost_line, death_message])
	pending_game_result_title = tr(RESULT_GAME_OVER_TITLE_KEY) if bool(death_result.get("save_deleted", false)) else tr(RESULT_DEFEAT_TITLE_KEY)
	pending_game_result_message = _join_lines([cause, death_details])
	_begin_depleted_dungeon_exit(cause, death_details)

## Localized "You lost N dungeon experience" line, or "" when the run had earned nothing.
func _format_experience_lost(experience_lost: int) -> String:
	if experience_lost <= 0:
		return ""
	return tr(DUNGEON_EXPERIENCE_LOST_KEY) % str(experience_lost)

## Joins the non-empty lines with newlines (keeps result messages free of blank lines).
func _join_lines(lines: Array) -> String:
	var kept: Array[String] = []
	for line: Variant in lines:
		if String(line) != "":
			kept.append(String(line))
	return "\n".join(kept)

# --- Run-safety warnings (DNG-4, DNG-29, DNG-31) -----------------------------------------
#
# Three one-time-per-run warnings, each with a flag stored in the dungeon dictionary (saved with
# the run, read with a false default so older saves without the flag still load):
#   1. "Turn back now" (DNG-29): energy is just enough to walk back to the entrance and Retreat.
#   2. Low life (DNG-31): life at LOW_LIFE_WARNING_PERCENT of maximum or below.
#   3. Low energy (DNG-4): energy at LOW_ENERGY_WARNING_PERCENT of maximum or below.
# One action shows at most one of them, in that priority order: turn back is the most urgent and
# actionable, life can end the run in a single hit, and low energy is the earliest, broadest hint.
# A warning that loses the tie is not marked as shown, so it appears after the next action that
# still meets its condition. "Turn back now" also covers low energy (its message states the
# energy left and the run XP at risk), so it marks the low-energy warning as shown too.
# Run results always win: a dungeon completion, a death or an energy depletion returns before
# these checks, and a fight victory result is shown first with the warning after its Continue.

## Checks the run-safety warnings after an in-dungeon action that may spend life or energy (call
## it once depletion has been handled) and shows the most urgent one not shown yet in this run.
func _warn_about_run_safety() -> void:
	if dungeon.is_empty() or dungeon_exit_pending:
		return
	for build_warning: Callable in [_build_turn_back_warning, _build_low_life_warning, _build_low_energy_warning]:
		var warning: Dictionary = build_warning.call()
		if warning.is_empty():
			continue
		for flag: String in warning["flags"]:
			dungeon[flag] = true
		_deliver_run_warning(String(warning["title"]), String(warning["message"]))
		return

## The "turn back now" warning ({"title", "message", "flags"}) when the player is away from the
## entrance and the energy left is within RETURN_COST_MARGIN_STEPS steps of the energy needed to
## walk back and Retreat (or below it); {} otherwise or when already shown in this run.
func _build_turn_back_warning() -> Dictionary:
	if bool(dungeon.get(TURN_BACK_WARNED_FLAG, false)) or not is_return_energy_tight():
		return {}
	var current_energy := int(player_state.get("current_energy", 0))
	if current_energy <= 0:
		return {}
	var dungeon_experience := int(player_state.get("dungeon_experience", 0))
	var key := TURN_BACK_MESSAGE_KEY if dungeon_experience > 0 else TURN_BACK_MESSAGE_NO_EXPERIENCE_KEY
	var message := tr(key).format({
		"cost": DungeonPaths.return_energy_cost(get_steps_to_entrance()),
		"energy": current_energy,
		"experience": dungeon_experience,
	})
	return {"title": tr(TURN_BACK_TITLE_KEY), "message": message, "flags": [TURN_BACK_WARNED_FLAG, LOW_ENERGY_WARNED_FLAG]}

## The low-life warning ({"title", "message", "flags"}) when life is above zero and at or below
## LOW_LIFE_WARNING_PERCENT of maximum life; {} otherwise or when already shown in this run.
## It states the life left and the run XP at risk (or, when the next death deletes the save, that
## the hero would be lost), and suggests Rest (only when it can be used now), a sanctuary or going
## back to Retreat.
func _build_low_life_warning() -> Dictionary:
	if bool(dungeon.get(LOW_LIFE_WARNED_FLAG, false)):
		return {}
	var current_life := int(player_state.get("current_life", 0))
	# DNG-46: measured against the maximum life after any death penalty, as the life bar shows it.
	if not _is_at_or_below_percent(current_life, CombatRules.get_effective_max_life(player_state), LOW_LIFE_WARNING_PERCENT):
		return {}
	var dungeon_experience := int(player_state.get("dungeon_experience", 0))
	var current_penalty := CombatRules.get_life_penalty(player_state)
	# {penalty}: the maximum life a death would cost now (DNG-35), from the rule, not a fixed number;
	# {total}: the whole penalty after that death, stated when one is already active (DNG-55).
	var added_penalty := CombatRules.get_death_life_penalty(player_state)
	var consequences := tr(_low_life_message_key(dungeon_experience, current_penalty)).format({
		"experience": dungeon_experience,
		"penalty": added_penalty,
		"total": current_penalty + added_penalty,
	})
	var risk := "%s %s" % [_amount_left_sentence(LOW_LIFE_LEFT_KEY, LOW_LIFE_LEFT_ONE_KEY, current_life), consequences]
	var can_rest := CombatRules.get_rest_block_reason(player_state) == ""
	var advice := tr(LOW_LIFE_ADVICE_REST_KEY if can_rest else LOW_LIFE_ADVICE_NO_REST_KEY)
	return {"title": tr(LOW_LIFE_TITLE_KEY), "message": _join_lines([risk, advice]), "flags": [LOW_LIFE_WARNED_FLAG]}

## Message key of the low-life warning: the last-life message when the next death would delete
## the save (DNG-38); otherwise the run XP variant (or the one for no run XP yet), in its form
## with the resulting total when a death penalty is already active (`current_penalty` > 0, DNG-55).
func _low_life_message_key(dungeon_experience: int, current_penalty: int) -> String:
	if next_death_deletes_save():
		return LOW_LIFE_MESSAGE_LAST_LIFE_KEY
	if dungeon_experience > 0:
		return LOW_LIFE_MESSAGE_WITH_TOTAL_KEY if current_penalty > 0 else LOW_LIFE_MESSAGE_KEY
	return LOW_LIFE_MESSAGE_NO_EXPERIENCE_WITH_TOTAL_KEY if current_penalty > 0 else LOW_LIFE_MESSAGE_NO_EXPERIENCE_KEY

## True when dying now would take maximum life to 0, so the save would be deleted (DNG-38).
## Asks CombatRules.apply_death_sequel() itself on a copy of the player, so this check can never
## drift from the real death rule (DEATH_MAX_LIFE_PENALTY_PERCENT, rounding, stacked penalties).
func next_death_deletes_save() -> bool:
	var simulated_player: Dictionary = player_state.duplicate(true)
	return bool(CombatRules.apply_death_sequel(simulated_player).get("save_deleted", false))

## The low-energy warning ({"title", "message", "flags"}) when energy is above zero and at or
## below LOW_ENERGY_WARNING_PERCENT of maximum energy; {} otherwise or when already shown.
## It says that running out ends the run and loses all the run XP (DNG-30).
func _build_low_energy_warning() -> Dictionary:
	if bool(dungeon.get(LOW_ENERGY_WARNED_FLAG, false)):
		return {}
	var current_energy := int(player_state.get("current_energy", 0))
	if not _is_at_or_below_percent(current_energy, int(player_state.get("energy", 0)), LOW_ENERGY_WARNING_PERCENT):
		return {}
	var dungeon_experience := int(player_state.get("dungeon_experience", 0))
	var consequences := tr(LOW_ENERGY_MESSAGE_KEY) % str(dungeon_experience)
	if dungeon_experience <= 0:
		consequences = tr(LOW_ENERGY_MESSAGE_NO_EXPERIENCE_KEY)
	var message := "%s %s" % [_amount_left_sentence(LOW_ENERGY_LEFT_KEY, LOW_ENERGY_LEFT_ONE_KEY, current_energy), consequences]
	return {"title": tr(LOW_ENERGY_TITLE_KEY), "message": message, "flags": [LOW_ENERGY_WARNED_FLAG]}

## "You have 3 life left." style sentence that opens a run-safety warning (DNG-52). Uses
## `one_key` when `amount` is exactly 1, so Spanish says "Te queda 1 de vida." instead of the
## plural "Te quedan 1 de vida."; both keys fill the {amount} placeholder.
func _amount_left_sentence(key: String, one_key: String, amount: int) -> String:
	return tr(one_key if amount == 1 else key).format({"amount": amount})

## True when `current` is above zero and at or below `percent` of `maximum`, rounded up and never
## under 1 (so a small maximum still has a threshold).
func _is_at_or_below_percent(current: int, maximum: int, percent: int) -> bool:
	if maximum <= 0 or current <= 0:
		return false
	return current <= maxi(1, ceili(maximum * percent / 100.0))

## Shows a run-safety warning without covering the feedback of the same action: after the fight
## victory result's Continue when that result is open, or once a short feedback overlay (XP
## gained, damage taken) has closed.
func _deliver_run_warning(title: String, message: String) -> void:
	if is_instance_valid(fight_victory_modal) and fight_victory_modal.visible:
		run_warning_after_victory = {"title": title, "message": message}
		return
	if is_instance_valid(damage_overlay) and damage_overlay.visible:
		get_tree().create_timer(LOW_ENERGY_WARNING_DELAY_SECONDS).timeout.connect(
			Callable(self, "_show_run_warning").bind(title, message))
		return
	_show_run_warning(title, message)

## Displays a run-safety warning unless the run ended while it was waiting.
func _show_run_warning(title: String, message: String) -> void:
	if dungeon.is_empty() or dungeon_exit_pending:
		return
	# A delayed warning (after a feedback overlay) may come due while a victory result is open;
	# keep it for that result's Continue instead of covering it.
	if is_instance_valid(fight_victory_modal) and fight_victory_modal.visible:
		run_warning_after_victory = {"title": title, "message": message}
		return
	# The run goes on after a warning, so the map stays visible, dimmed (DNG-55).
	_show_game_result(title, message, RUN_WARNING_SCRIM_COLOR)

## True while one of the in-run safety warnings (turn back, low life, low energy) is open. They
## use the result modal but are not run results: tools/playtest_bot.gd dismisses them and plays on.
func is_run_warning_visible() -> bool:
	if not game_result_modal.visible:
		return false
	return game_result_title.text in [tr(TURN_BACK_TITLE_KEY), tr(LOW_LIFE_TITLE_KEY), tr(LOW_ENERGY_TITLE_KEY)]

func _begin_depleted_dungeon_exit(message: String, secondary_message: String) -> void:
	dungeon_exit_pending = true
	move_left_button.disabled = true
	move_right_button.disabled = true
	move_up_button.disabled = true
	move_down_button.disabled = true
	rest_button.disabled = true
	retreat_button.disabled = true
	collect_treasure_button.disabled = true
	_refresh_attack_buttons()  # Every attack button is disabled while the run is ending.
	flee_button.disabled = true
	var full_message := message
	if secondary_message != "":
		full_message = "%s\n%s" % [message, secondary_message]
	_show_feedback_overlay(full_message, DAMAGE_FEEDBACK_ASSET, Callable(self, "_finish_depleted_dungeon_exit"))

## Ends a depleted run after its notification. Runs once per exit: a second call (e.g. the
## overlay timer firing after the exit was already settled) would wipe a newer run.
func _finish_depleted_dungeon_exit() -> void:
	if not dungeon_exit_pending:
		return
	dungeon = {}
	current_location = {}
	previous_location = {}
	active_monster_location = {}
	_clear_feedback()
	if bool(player_state.get("save_deleted", false)):
		player_state = CombatRules.create_default_player()
		_apply_player_stats()
		_show_main_menu_view()
		_show_game_result(pending_game_result_title, pending_game_result_message)
		flee_button.disabled = false
		return
	_apply_player_stats()
	_show_new_game_view()
	_show_game_result(pending_game_result_title, pending_game_result_message)
	flee_button.disabled = false

func _clear_feedback() -> void:
	explore_message = ""
	if is_instance_valid(explore_feedback):
		explore_feedback.text = ""
	if is_instance_valid(encounter_feedback):
		_set_encounter_hint("")

func _get_player_current_stat(stat_name: String) -> int:
	if stat_name == "experience":
		return int(player_state.get("current_experience", 0))
	if stat_name == "dungeon_experience":
		return int(player_state.get("dungeon_experience", 0))
	return int(player_state.get("current_%s" % stat_name, player_state.get(stat_name, 0)))

## Player maximum of a stat, as the stat rows show it (life after any death penalty, DNG-46).
func _get_player_max_stat(stat_name: String) -> int:
	return _get_max_stat(player_state, stat_name)

func _build_runtime_ui() -> void:
	_add_character_portrait()
	_add_hub_header()
	_add_progression_indicator()
	_add_explore_hud()
	_apply_direction_icons()
	var map_frame_style := UiTheme.box(UiTheme.SURFACE_SUNKEN, UiTheme.BORDER, 1, 10, MAP_FRAME_PADDING, MAP_FRAME_PADDING)
	($DungeonExploreView/MapArea/MapFrame as PanelContainer).add_theme_stylebox_override("panel", map_frame_style)

	_add_collect_treasure_button()
	_add_retreat_hint()
	_add_rest_hint()
	_enable_map_cell_taps()

	monster_image_asset = _add_texture_child(monster_image.get_parent(), "MonsterImageAsset", FALLBACK_MONSTER_ASSET)
	encounter_player_asset = _add_texture_child(encounter_player_image.get_parent(), "EncounterPlayerAsset", CHARACTER_ASSET)
	monster_image.get_parent().move_child(monster_image_asset, monster_image.get_parent().get_child_count() - 1)
	encounter_player_image.get_parent().move_child(encounter_player_asset, 0)
	_add_monster_info_button()
	monster_name.resized.connect(_fit_monster_name_font)
	monster_stat_bars = VBoxContainer.new()
	monster_stat_bars.name = "MonsterStatBars"
	monster_stat_bars.add_theme_constant_override("separation", ENCOUNTER_STAT_SEPARATION)
	monster_stats.get_parent().add_child(monster_stat_bars)
	monster_roll_display = _create_roll_display("MonsterRollDisplay")
	monster_stats.get_parent().add_child(monster_roll_display)
	encounter_player_stat_bars = VBoxContainer.new()
	encounter_player_stat_bars.name = "EncounterPlayerStatBars"
	encounter_player_stat_bars.add_theme_constant_override("separation", ENCOUNTER_STAT_SEPARATION)
	encounter_player_stats.get_parent().add_child(encounter_player_stat_bars)
	player_roll_display = _create_roll_display("PlayerRollDisplay")
	encounter_player_stats.get_parent().add_child(player_roll_display)
	_add_damage_overlay()
	_add_combat_feedback_ui()  # Right after the damage overlay: numbers float above it.
	_add_attack_buttons()
	_add_monster_info_modal()
	_add_level_allocation_view()
	_add_settings_view()
	_add_action_confirmation()
	_add_game_result_modal()
	_add_tutorial_overlay()
	_add_stat_help_popup()
	_add_fight_victory_modal()
	_add_ad_slot()
	_watch_screen_rects()
	# The map message is laid out for the label width (no orphan word, DNG-55).
	explore_feedback.resized.connect(_refresh_explore_feedback)

# --- App shell: safe area + reserved ad slot -------------------------------------------------

func _on_viewport_size_changed() -> void:
	_apply_layout_insets()
	if dungeon_explore_view.visible and not dungeon.is_empty():
		_render_map()

## Safe-area insets in viewport (logical) pixels. Only meaningful on mobile; desktop
## `get_display_safe_area()` returns the usable desktop rect, not notch insets.
func _compute_safe_insets() -> Dictionary:
	var insets := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	if not OS.has_feature("mobile"):
		return insets
	var window_size := Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return insets
	var safe := DisplayServer.get_display_safe_area()
	var scale := get_viewport().get_visible_rect().size / window_size
	insets["left"] = maxf(0.0, safe.position.x * scale.x)
	insets["top"] = maxf(0.0, safe.position.y * scale.y)
	insets["right"] = maxf(0.0, (window_size.x - safe.end.x) * scale.x)
	insets["bottom"] = maxf(0.0, (window_size.y - safe.end.y) * scale.y)
	return insets

## Creates the banner controller (DNG-22) and starts consent + ads. On desktop, in the editor and
## in tests there is no AdMob plugin: the controller collapses the slot and does nothing else.
func _start_ads() -> void:
	ad_banner = AdBanner.new()
	ad_banner.name = "AdBanner"
	add_child(ad_banner)
	ad_banner.slot_changed.connect(_apply_layout_insets)
	ad_banner.privacy_options_changed.connect(_on_privacy_options_changed)
	ad_banner.set_screen(current_screen)
	ad_banner.start()

## Shows the Settings "Privacy options" button only while UMP requires it.
func _on_privacy_options_changed(required: bool) -> void:
	if is_instance_valid(settings_privacy_button):
		settings_privacy_button.visible = required

## Settings → Privacy options: Google's form to review or change the ad consent.
func _open_privacy_options() -> void:
	if is_instance_valid(ad_banner):
		ad_banner.open_privacy_options()

func is_ad_slot_visible() -> bool:
	return is_instance_valid(ad_slot) and ad_slot.visible

## Height reserved at the bottom for the ad slot on the current screen (0 when hidden).
func get_ad_reserved_height() -> float:
	return float(AdSlotConfig.reserved_height()) if AdSlotConfig.allows(current_screen) else 0.0

## Size of the area views may draw into (safe area minus the ad reservation).
func _get_content_size(include_ad: bool = true) -> Vector2:
	var size := get_viewport().get_visible_rect().size
	var insets := _compute_safe_insets()
	var ad_height := get_ad_reserved_height() if include_ad else 0.0
	return Vector2(size.x - insets["left"] - insets["right"], size.y - insets["top"] - insets["bottom"] - ad_height)

## Every screen checks its rect again when it is resized (DNG-55); the exploration screen also
## when its HUD, action area or map area are resized (_on_explore_layout_resized). A screen whose
## content is briefly taller than the window (a freshly built wrapping label) grows past the
## window; if the insets are applied at that moment (any dialog calls _apply_layout_insets()),
## the screen kept the grown rect after its content shrank: the HUD sat above the top edge and
## the arrows, Rest and Retreat below the bottom one. Its own minimum_size_changed signal does
## not fire in that case, so the children's resizes are what reveal it.
func _watch_screen_rects() -> void:
	for view: Control in [main_menu_view, new_game_view, dungeon_explore_view, monster_encounter_view, settings_view, level_allocation_view]:
		if is_instance_valid(view):
			view.resized.connect(_queue_screen_rect_restore)

## Schedules one _restore_screen_rects() at the end of the frame; further requests share it.
func _queue_screen_rect_restore() -> void:
	if screen_rect_restore_queued:
		return
	screen_rect_restore_queued = true
	call_deferred("_restore_screen_rects")

## Puts every screen back inside the safe area when its rect no longer matches it (a screen that
## grew while its content was too tall and kept that size after the content shrank).
func _restore_screen_rects() -> void:
	screen_rect_restore_queued = false
	var expected := _get_content_size()
	for view: Control in [main_menu_view, new_game_view, dungeon_explore_view, monster_encounter_view, settings_view, level_allocation_view]:
		if is_instance_valid(view) and view.visible and not view.size.is_equal_approx(expected) and view.get_combined_minimum_size().y <= expected.y:
			_apply_layout_insets()
			return

func _apply_layout_insets() -> void:
	safe_insets = _compute_safe_insets()
	var ad_height := get_ad_reserved_height()
	var left: float = safe_insets["left"]
	var top: float = safe_insets["top"]
	var right: float = safe_insets["right"]
	var bottom: float = safe_insets["bottom"]
	# Screens: content stays inside the safe area and above the ad slot.
	for view: Control in [main_menu_view, new_game_view, dungeon_explore_view, monster_encounter_view, settings_view, level_allocation_view]:
		if is_instance_valid(view):
			_set_inset_offsets(view, left, top, right, bottom + ad_height)
	# Overlays: dim the whole screen except the banner, so the banner is never covered.
	for overlay: Control in [monster_info_modal, damage_overlay, action_confirmation, game_result_modal, fight_victory_modal, tutorial_overlay, stat_help_popup]:
		if is_instance_valid(overlay):
			_set_inset_offsets(overlay, 0.0, 0.0, 0.0, bottom + ad_height)
	if is_instance_valid(ad_slot):
		ad_slot.visible = ad_height > 0.0
		ad_slot.offset_left = left
		ad_slot.offset_right = -right
		ad_slot.offset_top = -(bottom + AdSlotConfig.height)
		ad_slot.offset_bottom = -bottom

func _set_inset_offsets(control: Control, left: float, top: float, right: float, bottom: float) -> void:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.offset_left = left
	control.offset_top = top
	control.offset_right = -right
	control.offset_bottom = -bottom

## Bottom banner reservation the native AdMob banner is drawn over (DNG-22). It is visible only
## while a banner is loaded; debug builds label it, in case the banner is ever smaller.
func _add_ad_slot() -> void:
	ad_slot = Panel.new()
	ad_slot.name = "AdSlot"
	ad_slot.theme_type_variation = &"AdSlotPanel"
	ad_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ad_slot.anchor_left = 0.0
	ad_slot.anchor_right = 1.0
	ad_slot.anchor_top = 1.0
	ad_slot.anchor_bottom = 1.0
	add_child(ad_slot)
	ad_slot_label = Label.new()
	ad_slot_label.name = "Placeholder"
	ad_slot_label.theme_type_variation = &"CaptionLabel"
	ad_slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ad_slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ad_slot_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	ad_slot_label.text = tr(AD_PLACEHOLDER_KEY)
	ad_slot_label.visible = OS.is_debug_build()
	ad_slot_label.add_theme_color_override("font_color", Color(UiTheme.TEXT_DISABLED, 0.8))
	ad_slot.add_child(ad_slot_label)

# --- Modals -------------------------------------------------------------------------------

## Full-screen scrim with a centred dialog card. Returns the card's content VBox.
func _create_modal(node_name: String, scrim_color: Color = UiTheme.SCRIM) -> Dictionary:
	var scrim := ColorRect.new()
	scrim.name = node_name
	scrim.color = scrim_color
	scrim.visible = false
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scrim)
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_%s" % side, UiTheme.SCREEN_GUTTER)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_%s" % side, 24)
	scrim.add_child(margin)
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"DialogPanel"
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	margin.add_child(card)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 14)
	card.add_child(content)
	return {"root": scrim, "card": card, "content": content}

func _create_label(node_name: String, variation: StringName = &"", wrap: bool = true) -> Label:
	var label := Label.new()
	label.name = node_name
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _create_button(node_name: String, variation: StringName = &"", height: int = UiTheme.BUTTON_HEIGHT) -> Button:
	var button := Button.new()
	button.name = node_name
	button.theme_type_variation = variation
	button.custom_minimum_size = Vector2(0, height)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button

func _add_action_confirmation() -> void:
	var modal := _create_modal("ActionConfirmation")
	action_confirmation = modal["root"]
	var content: VBoxContainer = modal["content"]
	confirmation_title = _create_label("Title", &"HeaderLabel")
	content.add_child(confirmation_title)
	confirmation_message = _create_label("Message")
	content.add_child(confirmation_message)
	var actions := HBoxContainer.new()
	actions.name = "Actions"
	actions.add_theme_constant_override("separation", 10)
	content.add_child(actions)
	# Cancel first and neutral; the accepting action is the emphasised one on the right.
	confirmation_cancel_button = _create_button("CancelButton")
	confirmation_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirmation_cancel_button.pressed.connect(Callable(self, "_press_confirmation_cancel"))
	actions.add_child(confirmation_cancel_button)
	confirmation_accept_button = _create_button("AcceptButton", &"PrimaryButton")
	confirmation_accept_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirmation_accept_button.pressed.connect(Callable(self, "_confirm_pending_action"))
	actions.add_child(confirmation_accept_button)

## Builds the result modal. It serves two kinds of dialog: run results (dungeon completed,
## expedition ended, defeat) with the almost opaque RESULT_SCRIM_COLOR, and the in-run safety
## warnings (low life, low energy, turn back) that dim the map like every other dialog
## (RUN_WARNING_SCRIM_COLOR, DNG-55); _show_game_result() picks the backdrop.
func _add_game_result_modal() -> void:
	var modal := _create_modal("GameResultModal", RESULT_SCRIM_COLOR)
	game_result_modal = modal["root"]
	var content: VBoxContainer = modal["content"]
	content.name = "ResultPanel"
	content.add_theme_constant_override("separation", 18)
	game_result_title = _create_label("Title", &"TitleLabel")
	content.add_child(game_result_title)
	game_result_message = _create_label("Message")
	game_result_message.add_theme_font_size_override("font_size", 18)
	content.add_child(game_result_message)
	game_result_continue_button = _create_button("ContinueButton", &"PrimaryButton", UiTheme.PRIMARY_HEIGHT)
	game_result_continue_button.pressed.connect(Callable(self, "_hide_game_result"))
	content.add_child(game_result_continue_button)

## Shows the result modal with `title` and `message` over `scrim_color`: by default the almost
## opaque backdrop of a run result; run-safety warnings pass RUN_WARNING_SCRIM_COLOR. The message
## never leaves a single word alone on the last line of a paragraph (TextWrap, DNG-57).
func _show_game_result(title: String, message: String, scrim_color: Color = RESULT_SCRIM_COLOR) -> void:
	game_result_title.text = title
	TextWrap.set_label_text(game_result_message, message)
	game_result_modal.color = scrim_color
	game_result_modal.visible = true
	_apply_layout_insets()

func _hide_game_result() -> void:
	game_result_modal.visible = false

# --- Fight victory result (DNG-10) -------------------------------------------------------

## Builds the "Victory" modal shown after a won fight that does not end the run: the experience
## icon, the defeated monster, the experience gained and a Continue button back to the map.
func _add_fight_victory_modal() -> void:
	var modal := _create_modal("FightVictoryModal", Color(UiTheme.BACKGROUND, 0.96))
	fight_victory_modal = modal["root"]
	var content: VBoxContainer = modal["content"]
	content.name = "VictoryPanel"
	content.add_theme_constant_override("separation", 18)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(EXPERIENCE_FEEDBACK_ASSET)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(96, 96)
	content.add_child(icon)
	fight_victory_title = _create_label("Title", &"TitleLabel")
	content.add_child(fight_victory_title)
	fight_victory_message = _create_label("Message")
	fight_victory_message.add_theme_font_size_override("font_size", 18)
	content.add_child(fight_victory_message)
	fight_victory_continue_button = _create_button("ContinueButton", &"PrimaryButton", UiTheme.PRIMARY_HEIGHT)
	fight_victory_continue_button.pressed.connect(Callable(self, "_hide_fight_victory"))
	content.add_child(fight_victory_continue_button)

## Shows the victory result for `monster` over the exploration map (message laid out without a
## single last word on a line of its own, TextWrap, DNG-57).
func _show_fight_victory(monster: Dictionary, experience_gained: int, passive_energy_restored: int = 0) -> void:
	run_warning_after_victory = {}
	fight_victory_title.text = tr(FIGHT_VICTORY_TITLE_KEY)
	TextWrap.set_label_text(fight_victory_message, _format_victory_lines(monster, experience_gained, true, passive_energy_restored))
	fight_victory_continue_button.text = tr(RESULT_CONTINUE_KEY)
	fight_victory_modal.visible = true
	_apply_layout_insets()

## Closes the victory result (back to the map) and then shows a run-safety warning raised by
## the same fight, so the two never stack.
func _hide_fight_victory() -> void:
	fight_victory_modal.visible = false
	var warning := run_warning_after_victory
	run_warning_after_victory = {}
	if not warning.is_empty():
		_show_run_warning(String(warning["title"]), String(warning["message"]))

## Victory text: the defeated monster and the experience gained (omitted when zero). With
## `include_run_total`, adds the provisional dungeon experience and how to keep it, which only
## matters while the run continues (the completion result already reports what was kept).
## `passive_energy_restored` > 0 adds the Quick Hands line (DNG-56), e.g. "Quick Hands: +1 energy.":
## the fight screen closes on a win, so its log could not show it.
func _format_victory_lines(monster: Dictionary, experience_gained: int, include_run_total: bool, passive_energy_restored: int = 0) -> String:
	var lines: Array = [tr(FIGHT_VICTORY_DEFEATED_KEY) % _translated_monster_name(monster)]
	if experience_gained > 0:
		lines.append(tr(FIGHT_VICTORY_EXPERIENCE_KEY) % str(experience_gained))
	if passive_energy_restored > 0:
		var passive_name := CombatRules.get_passive_name(player_state, CombatRules.PASSIVE_EFFECT_ENERGY_RECOVERY)
		lines.append(tr(FIGHT_VICTORY_PASSIVE_ENERGY_KEY).format({"ability": LocalizedNames.ability(passive_name), "amount": passive_energy_restored}))
	if include_run_total:
		lines.append(tr(FIGHT_VICTORY_RUN_TOTAL_KEY) % str(int(player_state.get("dungeon_experience", 0))))
	return _join_lines(lines)

## Localized monster name, delegated to LocalizedNames so every screen uses the same keys.
func _translated_monster_name(monster: Dictionary) -> String:
	return LocalizedNames.monster(String(monster.get("name", "Monster")))

## Full-rect screen with the theme background and a centred, width-limited column.
func _create_screen(node_name: String) -> Dictionary:
	var screen := Control.new()
	screen.name = node_name
	screen.visible = false
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screen)
	var background := ColorRect.new()
	background.name = "Background"
	background.color = UiTheme.BACKGROUND
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(background)
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_%s" % side, UiTheme.SCREEN_GUTTER)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 16)
	screen.add_child(margin)
	return {"root": screen, "margin": margin}

func _add_settings_view() -> void:
	var screen := _create_screen("SettingsView")
	settings_view = screen["root"]
	var panel := VBoxContainer.new()
	panel.name = "SettingsPanel"
	panel.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_theme_constant_override("separation", 14)
	(screen["margin"] as MarginContainer).add_child(panel)

	settings_title = _create_label("Title", &"TitleLabel", false)
	panel.add_child(settings_title)

	var card := PanelContainer.new()
	card.name = "LanguageCard"
	card.theme_type_variation = &"CardPanel"
	panel.add_child(card)
	var card_content := VBoxContainer.new()
	card_content.add_theme_constant_override("separation", 10)
	card.add_child(card_content)

	settings_language_label = _create_label("LanguageLabel", &"CaptionLabel", false)
	settings_language_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	card_content.add_child(settings_language_label)

	settings_english_button = _create_button("EnglishButton", &"SelectedButton")
	settings_english_button.pressed.connect(Callable(self, "_select_locale").bind(LOCALE_ENGLISH))
	card_content.add_child(settings_english_button)

	settings_spanish_button = _create_button("SpanishButton", &"SelectedButton")
	settings_spanish_button.pressed.connect(Callable(self, "_select_locale").bind(LOCALE_SPANISH))
	card_content.add_child(settings_spanish_button)

	settings_tutorial_button = _create_button("HowToPlayButton")
	settings_tutorial_button.pressed.connect(Callable(self, "_open_tutorial"))
	panel.add_child(settings_tutorial_button)

	settings_privacy_button = _create_button("PrivacyOptionsButton")
	settings_privacy_button.pressed.connect(Callable(self, "_open_privacy_options"))
	settings_privacy_button.visible = false
	panel.add_child(settings_privacy_button)

	settings_back_button = _create_button("BackButton")
	settings_back_button.pressed.connect(Callable(self, "_show_main_menu_view"))
	panel.add_child(settings_back_button)
	_update_settings_view()

func _add_hub_header() -> void:
	var header := MarginContainer.new()
	header.name = "HubHeader"
	header.add_theme_constant_override("margin_left", 16)
	header.add_theme_constant_override("margin_right", 16)
	header.add_theme_constant_override("margin_top", 12)
	header.add_theme_constant_override("margin_bottom", 0)
	new_game_view.add_child(header)
	new_game_view.move_child(header, 0)
	# The level and its progression hint stack in one column (DNG-15).
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	rows.add_theme_constant_override("separation", 2)
	header.add_child(rows)
	hub_level_label = _create_label("LevelLabel", &"TitleLabel", false)
	hub_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	rows.add_child(hub_level_label)
	hub_progression_hint_label = _create_label("ProgressionHint", &"CaptionLabel")
	hub_progression_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hub_progression_hint_label.visible = false
	rows.add_child(hub_progression_hint_label)
	# Last-life warning (DNG-53 e): danger colour, hidden unless the next death deletes the save.
	hub_last_life_warning_label = _create_label("LastLifeWarning", &"CaptionLabel")
	hub_last_life_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hub_last_life_warning_label.add_theme_color_override("font_color", UiTheme.DANGER.lightened(0.25))
	hub_last_life_warning_label.visible = false
	rows.add_child(hub_last_life_warning_label)

## Survival stats as a compact HUD above the map, so the bottom third holds only controls.
func _add_explore_hud() -> void:
	explore_hud = MarginContainer.new()
	explore_hud.name = "ExploreHud"
	explore_hud.add_theme_constant_override("margin_left", 16)
	explore_hud.add_theme_constant_override("margin_right", 16)
	explore_hud.add_theme_constant_override("margin_top", 12)
	explore_hud.add_theme_constant_override("margin_bottom", 0)
	dungeon_explore_view.add_child(explore_hud)
	dungeon_explore_view.move_child(explore_hud, 0)
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"CardPanel"
	explore_hud.add_child(card)
	exploration_stats_container = VBoxContainer.new()
	exploration_stats_container.name = "ExplorationStats"
	exploration_stats_container.add_theme_constant_override("separation", 4)
	card.add_child(exploration_stats_container)
	explore_hud.resized.connect(_on_explore_layout_resized)
	# The action area and the map area settle too (DNG-55): a map drawn while either measured a
	# stale size stayed small, with empty space around it, because only the HUD triggered a refit.
	($DungeonExploreView/ExploreActions as Control).resized.connect(_on_explore_layout_resized)
	($DungeonExploreView/MapArea as Control).resized.connect(_on_explore_layout_resized)

## The map cell size depends on the HUD and action area heights, which are only right once the
## layout has settled: a freshly built penalty hint (DNG-46) wraps word by word until it gets its
## width, so a map drawn on entry measured a far too tall HUD and came out at about half size
## (DNG-47). When the HUD, the action area or the map area itself changes size (DNG-55), the map
## is redrawn (deferred, outside the container sort) if the cell size it allows changed.
func _on_explore_layout_resized() -> void:
	_queue_map_refit()
	_queue_screen_rect_restore()

## Schedules one _refit_map_to_layout() at the end of the frame (deferred, outside the container
## sort); further requests in the same frame share it.
func _queue_map_refit() -> void:
	if map_refit_queued:
		return
	map_refit_queued = true
	call_deferred("_refit_map_to_layout")

## Redraws the visible map when the cell size the current layout allows differs from the drawn one.
func _refit_map_to_layout() -> void:
	map_refit_queued = false
	if not is_instance_valid(dungeon_explore_view) or not dungeon_explore_view.visible or dungeon.is_empty():
		return
	if _get_map_cell_size() != map_rendered_cell_size:
		_render_map()

func _add_character_portrait() -> void:
	character_placeholder.visible = false
	character_portrait = _add_texture_child(character_placeholder.get_parent(), "CharacterPortrait", CHARACTER_ASSET)
	# The art scales to fit, so the hub portrait may give up width to the stat numbers, which
	# now take their own column beside the bars (DNG-18).
	character_portrait.custom_minimum_size.x = HUB_PORTRAIT_MIN_WIDTH

func _add_progression_indicator() -> void:
	progression_indicator = Panel.new()
	progression_indicator.name = "ProgressionPendingIndicator"
	progression_indicator.custom_minimum_size = Vector2(12, 12)
	progression_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progression_indicator.anchor_left = 1.0
	progression_indicator.anchor_right = 1.0
	progression_indicator.anchor_top = 0.0
	progression_indicator.anchor_bottom = 0.0
	progression_indicator.offset_left = -14
	progression_indicator.offset_right = -2
	progression_indicator.offset_top = 2
	progression_indicator.offset_bottom = 14
	var indicator_style := StyleBoxFlat.new()
	indicator_style.bg_color = Color(0.9, 0.05, 0.05, 1.0)
	indicator_style.corner_radius_top_left = 6
	indicator_style.corner_radius_top_right = 6
	indicator_style.corner_radius_bottom_left = 6
	indicator_style.corner_radius_bottom_right = 6
	progression_indicator.add_theme_stylebox_override("panel", indicator_style)
	progression_indicator.visible = false
	manage_equipment_button.tooltip_text = tr(PROGRESSION_PENDING_KEY)
	manage_equipment_button.add_child(progression_indicator)

func _update_progression_indicator() -> void:
	if not is_instance_valid(progression_indicator):
		return
	var reserved := int(player_state.get("reserved_progression_points", player_state.get("pending_level_points", 0)))
	progression_indicator.visible = reserved > 0 or CombatRules.get_convertible_level_count(player_state) > 0

func _add_texture_child(parent: Node, node_name: String, texture_path: String) -> TextureRect:
	var texture_rect := TextureRect.new()
	texture_rect.name = node_name
	texture_rect.texture = load(texture_path)
	# IGNORE_SIZE: the layout decides the width and the art scales to fit. FIT_WIDTH_PROPORTIONAL
	# derived the minimum width from the slot height, pushing the stats column off narrow screens.
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2(132, 180)
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(texture_rect)
	return texture_rect

func _add_monster_info_button() -> void:
	monster_info_button = Button.new()
	monster_info_button.name = "MonsterInfoButton"
	monster_info_button.text = tr(MONSTER_INFO_KEY)
	monster_info_button.theme_type_variation = &"IconButton"
	var size := UiTheme.ICON_BUTTON_SIZE
	monster_info_button.custom_minimum_size = Vector2(size, size)
	monster_info_button.anchor_left = 1.0
	monster_info_button.anchor_right = 1.0
	monster_info_button.anchor_top = 0.0
	monster_info_button.anchor_bottom = 0.0
	monster_info_button.offset_left = -size
	monster_info_button.offset_right = 0
	monster_info_button.offset_top = 0
	monster_info_button.offset_bottom = size
	monster_info_button.visible = false
	monster_info_button.pressed.connect(Callable(self, "_show_monster_info"))
	monster_image_asset.add_child(monster_info_button)

func _add_monster_info_modal() -> void:
	# Opaque scrim: the monster info screen fully replaces the encounter visually.
	var modal := _create_modal("MonsterInfoModal", UiTheme.BACKGROUND)
	monster_info_modal = modal["root"]
	var panel: VBoxContainer = modal["content"]
	panel.name = "Panel"

	monster_info_title = _create_label("Title", &"HeaderLabel")
	monster_info_title.text = tr(MONSTER_ATTACKS_TITLE_KEY)
	panel.add_child(monster_info_title)

	monster_info_text = _create_label("AttackList")
	monster_info_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	panel.add_child(monster_info_text)

	monster_info_close_button = _create_button("CloseButton", &"PrimaryButton")
	monster_info_close_button.text = tr(MONSTER_INFO_CLOSE_KEY)
	monster_info_close_button.pressed.connect(Callable(self, "_hide_monster_info"))
	panel.add_child(monster_info_close_button)

func _add_damage_overlay() -> void:
	damage_overlay = ColorRect.new()
	damage_overlay.name = "DamageOverlay"
	damage_overlay.color = Color(0, 0, 0, 0.72)
	# Blocks taps so a feedback flash cannot trigger the action buttons underneath.
	damage_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	damage_overlay.visible = false
	damage_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(damage_overlay)

	damage_overlay_icon = TextureRect.new()
	damage_overlay_icon.name = "DamageOverlayIcon"
	damage_overlay_icon.texture = load(DAMAGE_FEEDBACK_ASSET)
	damage_overlay_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	damage_overlay_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	damage_overlay_icon.custom_minimum_size = Vector2(176, 176)
	damage_overlay_icon.anchor_left = 0.5
	damage_overlay_icon.anchor_top = 0.5
	damage_overlay_icon.anchor_right = 0.5
	damage_overlay_icon.anchor_bottom = 0.5
	damage_overlay_icon.offset_left = -88
	damage_overlay_icon.offset_top = -112
	damage_overlay_icon.offset_right = 88
	damage_overlay_icon.offset_bottom = 64
	damage_overlay.add_child(damage_overlay_icon)

	damage_overlay_text = Label.new()
	damage_overlay_text.name = "DamageOverlayText"
	damage_overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	damage_overlay_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	damage_overlay_text.add_theme_font_size_override("font_size", 24)
	damage_overlay_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	damage_overlay_text.add_theme_constant_override("outline_size", 6)
	damage_overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	damage_overlay_text.anchor_left = 0.0
	damage_overlay_text.anchor_top = 0.66
	damage_overlay_text.anchor_right = 1.0
	damage_overlay_text.anchor_bottom = 0.8
	damage_overlay_text.offset_left = 24
	damage_overlay_text.offset_right = -24
	damage_overlay.add_child(damage_overlay_text)

func _add_level_allocation_view() -> void:
	var screen := _create_screen("LevelAllocationView")
	level_allocation_view = screen["root"]
	var layout := VBoxContainer.new()
	layout.name = "Layout"
	layout.add_theme_constant_override("separation", 12)
	(screen["margin"] as MarginContainer).add_child(layout)

	allocation_title_label = _create_label("Title", &"TitleLabel", false)
	allocation_title_label.text = tr(ALLOCATION_TITLE_KEY)
	layout.add_child(allocation_title_label)

	allocation_remaining_label = _create_label("RemainingPoints", &"HeaderLabel")
	allocation_remaining_label.add_theme_color_override("font_color", UiTheme.ACCENT_BRIGHT)
	layout.add_child(allocation_remaining_label)

	# Progression hints sit right under the remaining points, where the player first sees them.
	var hints := VBoxContainer.new()
	hints.name = "ProgressionHints"
	hints.add_theme_constant_override("separation", 2)
	layout.add_child(hints)
	allocation_points_hint_label = _create_label("PointsHint", &"CaptionLabel")
	hints.add_child(allocation_points_hint_label)
	allocation_class_hint_label = _create_label("ClassUnlockHint", &"CaptionLabel")
	hints.add_child(allocation_class_hint_label)

	# Rows and class choices scroll, so the actions stay reachable on short screens.
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	allocation_scroll = scroll
	# Right gutter between the list and the vertical scrollbar (DNG-55): without it the + buttons
	# and the right-aligned life penalty hint touched the bar. Rows and hint share the same edge.
	var gutter := MarginContainer.new()
	gutter.name = "ScrollbarGutter"
	gutter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gutter.add_theme_constant_override("margin_right", ALLOCATION_SCROLLBAR_GAP)
	scroll.add_child(gutter)
	var panel := VBoxContainer.new()
	panel.name = "AllocationPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation", 10)
	gutter.add_child(panel)

	# The class section comes first (DNG-50): at the bottom, under every stat description, the
	# class choice was effectively hidden.
	class_choice_container = VBoxContainer.new()
	class_choice_container.name = "ClassChoices"
	class_choice_container.add_theme_constant_override("separation", 8)
	panel.add_child(class_choice_container)

	allocation_buttons_container = VBoxContainer.new()
	allocation_buttons_container.name = "StatButtons"
	allocation_buttons_container.add_theme_constant_override("separation", 8)
	panel.add_child(allocation_buttons_container)

	allocation_stat_guide = _create_allocation_stat_guide(panel)

	var actions := HBoxContainer.new()
	actions.name = "Actions"
	actions.add_theme_constant_override("separation", 10)
	layout.add_child(actions)

	allocation_back_button = _create_button("BackButton")
	allocation_back_button.text = tr(ALLOCATION_BACK_KEY)
	allocation_back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	allocation_back_button.pressed.connect(Callable(self, "_request_leave_level_allocation"))
	actions.add_child(allocation_back_button)

	allocation_confirm_button = _create_button("ConfirmAllocationButton", &"PrimaryButton", UiTheme.PRIMARY_HEIGHT)
	allocation_confirm_button.text = tr(ALLOCATION_CONFIRM_KEY)
	allocation_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	allocation_confirm_button.pressed.connect(Callable(self, "_confirm_level_allocation"))
	actions.add_child(allocation_confirm_button)

# --- First-run tutorial and stat help (DNG-6, DNG-7) ---------------------------------------

## Creates the "how to play" overlay; closing it (Skip, Done or back) marks the tutorial as seen.
func _add_tutorial_overlay() -> void:
	tutorial_overlay = Tutorial.new()
	tutorial_overlay.closed.connect(Callable(self, "_on_tutorial_closed"))
	add_child(tutorial_overlay)

## Creates the single stat help popup that every stat bar is wired to.
func _add_stat_help_popup() -> void:
	stat_help_popup = StatHelp.new()
	add_child(stat_help_popup)
	_add_monsters_left_counter()  # The counter's tap help needs the popup.

# --- Monsters left counter (DNG-34) ----------------------------------------------------------

## Chip "Monsters left: N" on the top edge of the exploration HUD card, right-aligned, like the
## legend of a fieldset. It is drawn in a layer that adds no minimum size to the HUD, half over
## the card border and half over the card's top margin, so the map cells keep their size.
## Tapping it opens the shared help popup, which explains that the dungeon is complete when
## every monster is defeated.
func _add_monsters_left_counter() -> void:
	# A plain Control has no minimum size of its own: the HUD margin container stretches it over
	# the card without growing, and the chip is positioned inside it with anchors.
	var layer := Control.new()
	layer.name = "MonstersLeftLayer"
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore_hud.add_child(layer)
	monsters_left_chip = PanelContainer.new()
	monsters_left_chip.name = "MonstersLeftChip"
	var chip_style := UiTheme.box(UiTheme.SURFACE_RAISED, UiTheme.BORDER, 1, int(MONSTERS_LEFT_CHIP_HEIGHT / 2.0), 8, 0)
	monsters_left_chip.add_theme_stylebox_override("panel", chip_style)
	# Anchored to the card's top-right corner, centred on the top border, growing to the left.
	monsters_left_chip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	monsters_left_chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	monsters_left_chip.offset_left = -MONSTERS_LEFT_CHIP_INSET
	monsters_left_chip.offset_right = -MONSTERS_LEFT_CHIP_INSET
	monsters_left_chip.offset_top = -MONSTERS_LEFT_CHIP_HEIGHT / 2.0
	monsters_left_chip.offset_bottom = MONSTERS_LEFT_CHIP_HEIGHT / 2.0
	monsters_left_chip.custom_minimum_size = Vector2(0, MONSTERS_LEFT_CHIP_HEIGHT)
	layer.add_child(monsters_left_chip)
	monsters_left_label = _create_label("MonstersLeftLabel", &"CaptionLabel", false)
	monsters_left_label.add_theme_font_size_override("font_size", ACTION_HINT_FONT_SIZE)
	monsters_left_label.add_theme_color_override("font_color", UiTheme.TEXT)
	monsters_left_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	monsters_left_chip.add_child(monsters_left_label)
	stat_help_popup.attach(monsters_left_chip, MONSTERS_LEFT_HELP_TOPIC, LOCATION_COLOR_MONSTER.lightened(0.35))
	_update_monsters_left()

## Monsters still alive in the current dungeon, counted exactly like the completion rule in
## _complete_dungeon_if_ready(): every MONSTER location minus the defeated ones. It is derived
## from the dungeon itself, so it is right after a kill and after loading a saved run.
func get_monsters_left() -> int:
	if dungeon.is_empty():
		return 0
	return DungeonGenerator.count_total_monsters(dungeon) - DungeonGenerator.count_defeated_monsters(dungeon)

## Refreshes the counter text ("Monsters left: N"); hidden when no dungeon is active.
func _update_monsters_left() -> void:
	if not is_instance_valid(monsters_left_label):
		return
	monsters_left_chip.visible = not dungeon.is_empty()
	monsters_left_label.text = tr(MONSTERS_LEFT_KEY) % str(get_monsters_left())

## Shows the tutorial over the current screen (first dungeon entry or the Settings button).
func _open_tutorial() -> void:
	if not is_instance_valid(tutorial_overlay):
		return
	tutorial_overlay.open()
	_apply_layout_insets()

## First run only: opens the tutorial the first time the player enters a dungeon, while the
## settings file has no "tutorial seen" flag. Called at the end of start_dungeon_exploration.
func _show_first_run_tutorial_if_needed() -> void:
	if SettingsStore.load_tutorial_seen(settings_path):
		return
	_open_tutorial()

## Skipping and finishing both count as "seen": the tutorial is not shown automatically again.
func _on_tutorial_closed(_completed: bool) -> void:
	SettingsStore.save_tutorial_seen(true, settings_path)

## Builds the Level Up "what each stat does" card inside `parent` and returns its row container.
func _create_allocation_stat_guide(parent: Container) -> VBoxContainer:
	var card := PanelContainer.new()
	card.name = "StatGuideCard"
	card.theme_type_variation = &"CardPanel"
	parent.add_child(card)
	var guide := VBoxContainer.new()
	guide.name = "StatGuide"
	guide.add_theme_constant_override("separation", 10)
	card.add_child(guide)
	return guide

## Fills the stat guide: per allocatable stat, its name, the gain of one point for this
## player's class, and the shared stat description.
func _rebuild_allocation_stat_guide() -> void:
	if not is_instance_valid(allocation_stat_guide):
		return
	for child: Node in allocation_stat_guide.get_children():
		allocation_stat_guide.remove_child(child)
		child.free()
	var title := _create_label("Title", &"HeaderLabel")
	title.text = tr(ALLOCATION_GUIDE_TITLE_KEY)
	allocation_stat_guide.add_child(title)
	for stat_key: String in StatOrder.select(ALLOCATABLE_STATS):
		allocation_stat_guide.add_child(_create_stat_guide_entry(stat_key))

## One stat guide entry: tinted icon, "Name: +N per point" heading and the description below.
func _create_stat_guide_entry(stat_key: String) -> VBoxContainer:
	var entry := VBoxContainer.new()
	entry.name = "%sGuide" % stat_key.capitalize().replace(" ", "")
	entry.set_meta(STAT_KEY_META, stat_key)
	entry.add_theme_constant_override("separation", 2)
	var heading_row := HBoxContainer.new()
	heading_row.name = "Heading"
	heading_row.add_theme_constant_override("separation", 6)
	entry.add_child(heading_row)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(String(STAT_ICON_PATHS[stat_key]))
	icon.modulate = _get_stat_color(stat_key)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(20, 20)
	heading_row.add_child(icon)
	var heading := _create_label("Name", &"", false)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var growth := CombatRules.get_stat_growth_for_player(player_state, stat_key)
	heading.text = "%s: %s" % [StatHelp.get_stat_name(stat_key), tr(ALLOCATION_GUIDE_GROWTH_KEY) % str(growth)]
	heading.add_theme_color_override("font_color", _get_stat_color(stat_key))
	heading_row.add_child(heading)
	var description := _create_label("Description", &"CaptionLabel")
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	TextWrap.set_label_text(description, StatHelp.get_stat_description(stat_key))
	entry.add_child(description)
	return entry

## Rebuilds `container` with one stat bar per stat of `stat_keys`, in the canonical stat order
## (DNG-19), reading the values from `source` (player state or a normalized monster).
## While a death penalty is active, the life row is followed by the penalty hint (DNG-46).
## `help_context` goes to every bar's stat help (whose bars they are, DNG-58; see StatHelp).
func _populate_stat_bars(container: Control, stat_keys: Array, source: Dictionary, compact: bool, help_context: Dictionary = {}) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.free()
	for stat_key: String in StatOrder.select(stat_keys):
		container.add_child(_create_stat_bar(stat_key, source, compact, help_context))
		if stat_key == "life" and CombatRules.get_life_penalty(source) > 0:
			container.add_child(_create_life_penalty_hint(source, container.size.x))

## Small caption under the life bar while deaths lower maximum life (DNG-46):
## "(max −4 until level up)" / "(máx. −4 hasta subir de nivel)". The bar already shows the reduced
## maximum ("6/6"); this says how much is missing and when it comes back. Named "LifePenaltyHint".
## `width` is the width of the column it goes into: the label starts with it (DNG-55), because a
## wrapping label measures its height at its current width and a fresh one has width 0, so it
## first reported one word per line (a HUD 500 px too tall for a frame).
func _create_life_penalty_hint(source: Dictionary, width: float) -> Label:
	var hint := Label.new()
	hint.name = "LifePenaltyHint"
	hint.size = Vector2(width, 0.0)
	hint.text = get_life_penalty_hint_text(source)
	hint.add_theme_font_size_override("font_size", UiTheme.FONT_STAT)
	hint.add_theme_color_override("font_color", UiTheme.DANGER.lightened(0.25))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Wraps instead of being cut on the narrow hub and fight columns.
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return hint

## Text of the life penalty hint for `source`, or "" when no death penalty is active (DNG-46).
func get_life_penalty_hint_text(source: Dictionary) -> String:
	var penalty := CombatRules.get_life_penalty(source)
	if penalty <= 0:
		return ""
	return tr(LIFE_PENALTY_HINT_KEY) % str(penalty)

## One stat row: tinted icon, optional text label, the bar and the "current/max" value.
## The value sits outside the bar, right-aligned in a fixed-width column (DNG-18), so it is
## always drawn on the plain row background and reads the same at any fill level.
## The row is named "<Stat>StatBar" and remembers its stat key in the STAT_KEY_META meta.
## `help_context` is passed to the stat help popup (whose bar it is, DNG-58; see StatHelp).
func _create_stat_bar(stat_key: String, source: Dictionary, compact: bool, help_context: Dictionary = {}) -> HBoxContainer:
	var current: int = _get_current_stat(source, stat_key)
	var maximum: int = max(1, _get_max_stat(source, stat_key))
	var clamped_current: int = clampi(current, 0, maximum)
	var stat_color := _get_stat_color(stat_key)
	var row := HBoxContainer.new()
	row.name = "%sStatBar" % stat_key.capitalize().replace(" ", "")
	row.set_meta(STAT_KEY_META, stat_key)
	row.custom_minimum_size = Vector2(0, 24)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 4 if compact else 6)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(String(STAT_ICON_PATHS.get(stat_key, STAT_ICON_PATHS["life"])))
	icon.modulate = stat_color
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(20, 20)
	row.add_child(icon)
	if STAT_BAR_LABEL_KEYS.has(stat_key):
		var stat_label := Label.new()
		stat_label.name = "Label"
		stat_label.text = tr(String(STAT_BAR_LABEL_KEYS[stat_key]))
		# A fixed column, so the bars of labelled rows start on one edge; see STAT_LABEL_WIDTH_COMPACT.
		stat_label.custom_minimum_size = Vector2(STAT_LABEL_WIDTH_COMPACT if compact else STAT_LABEL_WIDTH, 0)
		stat_label.add_theme_font_size_override("font_size", UiTheme.FONT_STAT)
		stat_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
		stat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stat_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.add_child(stat_label)
	var bar := ProgressBar.new()
	bar.name = "Bar"
	bar.show_percentage = false
	bar.max_value = maximum
	bar.value = clamped_current
	# A slim track, centred in the row: it no longer has to hold the number.
	# The number takes its own column now, so the track may shrink further on narrow panels.
	bar.custom_minimum_size = Vector2(32 if compact else 80, STAT_BAR_TRACK_HEIGHT)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("fill", _create_stat_stylebox(stat_color))
	bar.add_theme_stylebox_override("background", _create_stat_stylebox(UiTheme.SURFACE_SUNKEN))
	row.add_child(bar)
	row.add_child(_create_stat_value_label(current, maximum))
	# Tapping the bar (icon, label, bar or value) explains the stat in the shared popup.
	if is_instance_valid(stat_help_popup):
		stat_help_popup.attach(row, stat_key, stat_color, help_context)
	return row

## The "current/max" number of a stat row (DNG-18). Light text on the row background, right
## aligned in a column at least STAT_VALUE_MIN_WIDTH wide, so the numbers of stacked rows line
## up. A wide value ("5000/5328") shrinks its font to stay inside that width, so it does not
## squeeze the hub portrait or move the buttons (DNG-53 f); only a value too wide even at
## STAT_VALUE_MIN_FONT_SIZE widens its column, so it is never clipped.
func _create_stat_value_label(current: int, maximum: int) -> Label:
	var value := Label.new()
	value.name = "Value"
	value.text = "%s/%s" % [str(maxi(0, current)), str(maximum)]
	value.add_theme_font_size_override("font_size", get_stat_value_font_size(value.text))
	value.add_theme_color_override("font_color", UiTheme.TEXT)
	value.custom_minimum_size = Vector2(STAT_VALUE_MIN_WIDTH, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return value

## Largest font size, from UiTheme.FONT_STAT_VALUE down to STAT_VALUE_MIN_FONT_SIZE, at which
## the stat value `text` fits STAT_VALUE_MIN_WIDTH with the game's Label font (DNG-53 f).
func get_stat_value_font_size(text: String) -> int:
	var font := get_theme_font("font", "Label")
	for font_size in range(UiTheme.FONT_STAT_VALUE, STAT_VALUE_MIN_FONT_SIZE, -1):
		if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= STAT_VALUE_MIN_WIDTH:
			return font_size
	return STAT_VALUE_MIN_FONT_SIZE

func _create_stat_stylebox(color: Color) -> StyleBoxFlat:
	var stylebox := StyleBoxFlat.new()
	stylebox.bg_color = color
	stylebox.corner_radius_top_left = 3
	stylebox.corner_radius_top_right = 3
	stylebox.corner_radius_bottom_left = 3
	stylebox.corner_radius_bottom_right = 3
	return stylebox

func _get_stat_color(stat_key: String) -> Color:
	return Color.html(String(STAT_COLORS.get(stat_key, "#e5e7eb")))

func _get_current_stat(source: Dictionary, stat_name: String) -> int:
	if stat_name == "experience":
		return int(source.get("current_experience", 0))
	if stat_name == "dungeon_experience":
		return int(source.get("dungeon_experience", 0))
	return int(source.get("current_%s" % stat_name, source.get(stat_name, 0)))

## Maximum of a stat row. Life uses the maximum after any death penalty (DNG-46), so a fully
## healed hero reads "6/6", not "6/10" (on every screen, Level Up included: DNG-50).
## Monsters carry no penalty, so their maximum life is unchanged.
func _get_max_stat(source: Dictionary, stat_name: String) -> int:
	if stat_name == "experience" or stat_name == "dungeon_experience":
		return int(source.get("experience_next_level", 1))
	if stat_name == "life":
		return CombatRules.get_effective_max_life(source)
	return int(source.get(stat_name, 1))

## Opens the Level Up (Progression) screen: converts any reached levels into points, clears the
## staged points and shows the screen scrolled to the top.
func _show_level_allocation_view() -> void:
	CombatRules.convert_available_level_ups(player_state)
	staged_allocation = {}
	for stat_variant: Variant in CombatRules.STAT_GROWTH.keys():
		staged_allocation[String(stat_variant)] = 0
	class_just_chosen = false
	_activate_screen(level_allocation_view, AdSlotConfig.SCREEN_LEVEL_UP)
	_update_progression_indicator()
	_update_level_allocation_view()
	# Always open at the top, where the class section is (DNG-50).
	allocation_scroll.scroll_vertical = 0

func _get_staged_points() -> int:
	var total: int = 0
	for stat_variant: Variant in CombatRules.STAT_GROWTH.keys():
		total += int(staged_allocation.get(String(stat_variant), 0))
	return total

## True when the Level Up screen holds staged points that have not been confirmed yet.
func _has_unconfirmed_allocation() -> bool:
	return _get_staged_points() > 0

## Level Up Back button and system back (DNG-11). Without staged points it returns to the hub at
## once; with staged points it asks "Discard changes?" first, and cancelling keeps them as staged.
func _request_leave_level_allocation() -> void:
	if not _has_unconfirmed_allocation():
		_show_new_game_view()
		return
	_show_confirmation(CONFIRM_DISCARD_TITLE_KEY, CONFIRM_DISCARD_MESSAGE_KEY, Callable(self, "_discard_level_allocation"), CONFIRM_DISCARD_ACCEPT_KEY)

## Confirmed discard: drops the staged points (they stay in the reserve) and returns to the hub.
func _discard_level_allocation() -> void:
	staged_allocation = {}
	_show_new_game_view()

func _stage_level_point(stat_key: String) -> void:
	_stage_level_point_delta(stat_key, 1)

func _stage_level_point_delta(stat_key: String, delta: int) -> void:
	var reserved_points: int = int(player_state.get("reserved_progression_points", player_state.get("pending_level_points", 0)))
	if reserved_points <= 0:
		return
	var current_staged: int = int(staged_allocation.get(stat_key, 0))
	if delta > 0 and _get_staged_points() >= reserved_points:
		return
	if delta < 0 and current_staged <= 0:
		return
	staged_allocation[stat_key] = maxi(0, current_staged + delta)
	_update_level_allocation_view()

func _confirm_level_allocation() -> void:
	var result: Dictionary = CombatRules.confirm_level_allocation(player_state, staged_allocation, not dungeon.is_empty())
	if not bool(result.get("confirmed", false)):
		return
	staged_allocation = {}
	_persist_player_state()
	_apply_player_stats()
	_show_new_game_view()

## Refreshes every part of the Level Up screen (points, rows, guide, hints, class section) and
## lets touch drags anywhere on the list scroll it (DNG-50).
func _update_level_allocation_view() -> void:
	var reserved_points: int = int(player_state.get("reserved_progression_points", player_state.get("pending_level_points", 0)))
	var remaining: int = maxi(0, reserved_points - _get_staged_points())
	if reserved_points <= 0:
		allocation_remaining_label.text = tr(ALLOCATION_NO_POINTS_KEY)
	else:
		allocation_remaining_label.text = tr(ALLOCATION_REMAINING_KEY) % str(remaining)
	_rebuild_allocation_rows(reserved_points, remaining)
	_rebuild_allocation_stat_guide()
	_update_allocation_hints()
	_rebuild_class_choices()
	_let_drags_scroll(allocation_scroll)
	allocation_confirm_button.disabled = reserved_points <= 0 or _get_staged_points() <= 0

## Rebuilds one +/− row per allocatable stat, plus the life penalty hint under the life row.
func _rebuild_allocation_rows(reserved_points: int, remaining: int) -> void:
	for child: Node in allocation_buttons_container.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = false
		child.queue_free()
	for stat_key: String in StatOrder.select(ALLOCATABLE_STATS):
		allocation_buttons_container.add_child(_create_allocation_row(stat_key, reserved_points, remaining))
		# Same life reading as the hub (DNG-50): the maximum after the death penalty plus the hint
		# saying how much is missing until the next level up.
		if stat_key == "life" and CombatRules.get_life_penalty(player_state) > 0:
			allocation_buttons_container.add_child(_create_life_penalty_hint(player_state, allocation_buttons_container.size.x))

## One Level Up row: preview stat bar (with the staged points applied), "+N" staged label and
## the − / + buttons.
func _create_allocation_row(stat_key: String, reserved_points: int, remaining: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "%sAllocationRow" % stat_key.capitalize()
	row.custom_minimum_size = Vector2(0, UiTheme.TOUCH_MIN)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)

	var preview_source := _get_allocation_preview_source(stat_key)
	# Life reads like on the hub (DNG-50): "18/18" after a death, with the penalty hint under the
	# row, so the value seen here is the one the hub shows after confirming.
	var stat_bar := _create_stat_bar(stat_key, preview_source, true)
	stat_bar.name = "StatPreview"
	stat_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(stat_bar)

	var points_label := Label.new()
	points_label.name = "PointsLabel"
	points_label.text = "+%s" % str(int(staged_allocation.get(stat_key, 0)))
	points_label.custom_minimum_size = Vector2(34, 24)
	points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	points_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	points_label.add_theme_color_override("font_color", UiTheme.ACCENT_BRIGHT if int(staged_allocation.get(stat_key, 0)) > 0 else UiTheme.TEXT_MUTED)
	row.add_child(points_label)

	var minus_button := Button.new()
	minus_button.name = "MinusButton"
	minus_button.text = "−"
	minus_button.theme_type_variation = &"IconButton"
	minus_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	minus_button.custom_minimum_size = Vector2(UiTheme.ICON_BUTTON_SIZE, UiTheme.ICON_BUTTON_SIZE)
	minus_button.disabled = reserved_points <= 0 or int(staged_allocation.get(stat_key, 0)) <= 0
	minus_button.pressed.connect(Callable(self, "_stage_level_point_delta").bind(stat_key, -1), CONNECT_DEFERRED)
	row.add_child(minus_button)

	var plus_button := Button.new()
	plus_button.name = "PlusButton"
	plus_button.text = "+"
	plus_button.theme_type_variation = &"IconButton"
	plus_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plus_button.custom_minimum_size = Vector2(UiTheme.ICON_BUTTON_SIZE, UiTheme.ICON_BUTTON_SIZE)
	plus_button.disabled = reserved_points <= 0 or remaining <= 0
	plus_button.pressed.connect(Callable(self, "_stage_level_point_delta").bind(stat_key, 1), CONNECT_DEFERRED)
	row.add_child(plus_button)
	return row

func _get_allocation_preview_source(stat_key: String) -> Dictionary:
	var source := player_state.duplicate(true)
	var staged_points: int = int(staged_allocation.get(stat_key, 0))
	if staged_points <= 0:
		return source
	var increase: int = CombatRules.get_stat_growth_for_player(player_state, stat_key) * staged_points
	source[stat_key] = int(source.get(stat_key, 0)) + increase
	source["current_%s" % stat_key] = int(source.get("current_%s" % stat_key, player_state.get(stat_key, 0))) + increase
	return source

## Level Up hint about points (DNG-15). At level 1 it explains the starting points and the
## points per level; from level 2 on only the points per level. Hidden once a class is chosen,
## because the class then owns the progression.
func _get_allocation_points_hint_text() -> String:
	if _has_selected_class():
		return ""
	if int(player_state.get("level", 1)) <= 1:
		return tr(LEVEL_HINT_START_POINTS_KEY) % [str(CombatRules.INITIAL_PROGRESSION_POINTS), str(CombatRules.LEVEL_UP_POINTS)]
	return tr(LEVEL_HINT_LEVEL_POINTS_KEY) % str(CombatRules.LEVEL_UP_POINTS)

## Level Up hint about the class unlock (DNG-15): only before the class level. From that level
## the class choice itself is shown, and after choosing there is nothing left to unlock.
func _get_allocation_class_hint_text() -> String:
	if _has_selected_class() or int(player_state.get("level", 1)) >= CombatRules.CLASS_CHOICE_LEVEL:
		return ""
	return tr(LEVEL_HINT_CLASS_UNLOCK_KEY) % str(CombatRules.CLASS_CHOICE_LEVEL)

## Sets both Level Up hint captions and hides the empty ones.
func _update_allocation_hints() -> void:
	if not is_instance_valid(allocation_points_hint_label):
		return
	TextWrap.set_label_text(allocation_points_hint_label, _get_allocation_points_hint_text())
	allocation_points_hint_label.visible = allocation_points_hint_label.text != ""
	TextWrap.set_label_text(allocation_class_hint_label, _get_allocation_class_hint_text())
	allocation_class_hint_label.visible = allocation_class_hint_label.text != ""

# --- Class choice (DNG-50, DNG-51) -----------------------------------------------------------

## Caption under the class choice title: when it unlocked, what it changes and that it is final.
const CLASS_CHOICE_HINT_KEY := "LEVEL_CLASS_CHOICE_HINT"
## Prefix of the one-line role of each class: CLASS_ROLE_<ID> ("Tank: the most life and armor.").
const CLASS_ROLE_PREFIX := "CLASS_ROLE_"
## "Per point: Life +7 · Energy +4 · …", the class's growth per allocated point.
const CLASS_GROWTH_LINE_KEY := "CLASS_GROWTH_LINE"
## "Every {every} levels, free (next at level {next}): {stats}", the class's automatic level-up
## bonus and the next level that gives it.
const CLASS_AUTO_LINE_KEY := "CLASS_AUTO_LINE"
## Prefix of the class passive line, one key per effect (DNG-56): CLASS_PASSIVE_<EFFECT>, e.g.
## CLASS_PASSIVE_MANA_RECOVERY "Passive from level {level}: {ability}, +{amount} mana …".
const CLASS_PASSIVE_PREFIX := "CLASS_PASSIVE_"
## "New attack: {attack} ({damage} damage, ignores {piercing} armor, {mana} mana)".
const CLASS_ATTACK_LINE_KEY := "CLASS_ATTACK_LINE"
## Button under each class option: "Choose %s".
const CLASS_CHOOSE_BUTTON_KEY := "CLASS_CHOOSE_BUTTON"
## Confirmation dialog: "Choose {class}?", the "can't be changed" message and the accept label.
const CLASS_CONFIRM_TITLE_KEY := "CLASS_CONFIRM_TITLE"
const CLASS_CONFIRM_MESSAGE_KEY := "CLASS_CONFIRM_MESSAGE"
const CLASS_CONFIRM_ACCEPT_KEY := "CLASS_CONFIRM_ACCEPT"
## Title of the chosen class card on Level Up: "Your class: %s".
const CLASS_CURRENT_TITLE_KEY := "CLASS_CURRENT_TITLE"
## Feedback shown on the chosen class card right after choosing: "Class chosen! …".
const CLASS_CHOSEN_FEEDBACK_KEY := "CLASS_CHOSEN_FEEDBACK"
## Hub header once a class is chosen: "Level {level} · {class}".
const HUB_LEVEL_WITH_CLASS_KEY := "HUB_LEVEL_WITH_CLASS"
## Separator between the stat gains of a class description line.
const CLASS_STAT_SEPARATOR := " · "

## Rebuilds the class section at the top of the Level Up list. From the class level and without
## a class it lists every class with its description and a "Choose" button; once a class is
## chosen it shows that class (and, right after choosing, the feedback line). Before the class
## level the section is hidden (the class unlock hint covers it).
func _rebuild_class_choices() -> void:
	# Detached at once (freed later, as a button signal may still be running), so the new cards
	# keep their names ("MageClassOption", "ChosenClassCard").
	for child: Node in class_choice_container.get_children():
		class_choice_container.remove_child(child)
		child.queue_free()
	if _has_selected_class():
		class_choice_container.visible = true
		class_choice_container.add_child(_create_chosen_class_card())
		return
	if int(player_state.get("level", 1)) < CombatRules.CLASS_CHOICE_LEVEL:
		class_choice_container.visible = false
		return
	class_choice_container.visible = true
	class_choice_container.add_child(_create_class_choice_header())
	for player_class: Dictionary in CombatRules.load_player_classes():
		class_choice_container.add_child(_create_class_option(player_class))

## Highlighted "Choose Class" banner with the unlock hint, so the choice stands out at the top.
func _create_class_choice_header() -> VBoxContainer:
	var header := VBoxContainer.new()
	header.name = "ClassChoiceHeader"
	header.add_theme_constant_override("separation", 2)
	var title := _create_label("ClassChoiceTitle", &"HeaderLabel")
	title.text = tr(CLASS_CHOICE_TITLE_KEY)
	title.add_theme_color_override("font_color", UiTheme.ACCENT_BRIGHT)
	header.add_child(title)
	var hint := _create_label("ClassChoiceHint", &"CaptionLabel")
	TextWrap.set_label_text(hint, tr(CLASS_CHOICE_HINT_KEY) % str(CombatRules.CLASS_CHOICE_LEVEL))
	header.add_child(hint)
	return header

## Card for one selectable class: name, description (see _get_class_description_lines()) and a
## "Choose <class>" button that opens the confirmation. Named "<Id>ClassOption"; the button
## keeps the old "<Id>ClassButton" name.
func _create_class_option(player_class: Dictionary) -> PanelContainer:
	var class_id := String(player_class.get("id", ""))
	var card := _create_class_card("%sClassOption" % class_id.capitalize(), UiTheme.BORDER)
	var content := card.get_child(0) as VBoxContainer
	var name_label := _create_label("ClassName", &"HeaderLabel")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.text = _get_class_display_name(class_id)
	content.add_child(name_label)
	content.add_child(_create_class_description(player_class))
	var button := _create_button("%sClassButton" % class_id.capitalize(), &"PrimaryButton")
	button.text = tr(CLASS_CHOOSE_BUTTON_KEY) % _get_class_display_name(class_id)
	button.pressed.connect(Callable(self, "_request_player_class").bind(class_id), CONNECT_DEFERRED)
	content.add_child(button)
	return card

## Card of the class already chosen ("Your class: Mage" plus its description), with the
## "Class chosen!" feedback line right after the choice (class_just_chosen).
func _create_chosen_class_card() -> PanelContainer:
	var class_id := String(player_state.get("selected_class", ""))
	var card := _create_class_card("ChosenClassCard", UiTheme.ACCENT)
	var content := card.get_child(0) as VBoxContainer
	var title := _create_label("ChosenClassTitle", &"HeaderLabel")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.text = tr(CLASS_CURRENT_TITLE_KEY) % _get_class_display_name(class_id)
	title.add_theme_color_override("font_color", UiTheme.ACCENT_BRIGHT)
	content.add_child(title)
	if class_just_chosen:
		var feedback := _create_label("ClassChosenFeedback", &"FeedbackLabel")
		feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		feedback.text = tr(CLASS_CHOSEN_FEEDBACK_KEY) % _get_class_display_name(class_id)
		content.add_child(feedback)
	content.add_child(_create_class_description(CombatRules.get_player_class(class_id)))
	return card

## Empty class card (rounded panel with a `border_color` border) holding one VBoxContainer
## named "Content" as its only child.
func _create_class_card(node_name: String, border_color: Color) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = node_name
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.SURFACE_RAISED, border_color, 2, 14, 12, 12))
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 6)
	card.add_child(content)
	return card

## Caption with the description lines of `player_class`, one per line; no line wraps a single
## word alone (TextWrap, DNG-57).
func _create_class_description(player_class: Dictionary) -> Label:
	var description := _create_label("ClassDescription", &"CaptionLabel")
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	TextWrap.set_label_text(description, "\n".join(_get_class_description_lines(player_class)))
	return description

## What a class really does, built from data/player_classes.json and player_abilities.json so
## the text cannot drift from the rules:
## - its role (CLASS_ROLE_<ID>);
## - the attacks it unlocks (abilities of type "attack" that require the class, e.g. Arcane
##   Spark for the Mage) with damage, armor ignored and mana cost;
## - its level-10 passive (Mana Shell, Shield Wall, Quick Hands, DNG-56) with its amount;
## - the stat gained per allocated point (CombatRules.get_stat_growth_for_player());
## - the free automatic bonus every N levels (each automatic point gives the base
##   CombatRules.STAT_GROWTH of its stat, as CombatRules._apply_stat_increments() does, e.g.
##   Mage "mana": 1 -> Mana +4) and the next level that gives it (see
##   _get_next_class_bonus_level()).
func _get_class_description_lines(player_class: Dictionary) -> Array[String]:
	var class_id := String(player_class.get("id", ""))
	var lines: Array[String] = []
	var role_key := CLASS_ROLE_PREFIX + class_id.to_upper()
	if tr(role_key) != role_key:
		lines.append(tr(role_key))
	for attack: Dictionary in _get_class_attacks(class_id):
		lines.append(tr(CLASS_ATTACK_LINE_KEY).format({
			"attack": LocalizedNames.ability(String(attack.get("name", ""))),
			"damage": int(attack.get("damage", 0)),
			"piercing": CombatRules.get_armor_piercing(attack),
			"mana": int(attack.get("mana_cost", 0)),
		}))
	lines.append_array(_get_class_passive_lines(class_id))
	var as_class := {"selected_class": class_id}
	var growth: Array[String] = []
	for stat_key: String in StatOrder.select(ALLOCATABLE_STATS):
		growth.append(_format_stat_gain(stat_key, CombatRules.get_stat_growth_for_player(as_class, stat_key)))
	lines.append(tr(CLASS_GROWTH_LINE_KEY) % CLASS_STAT_SEPARATOR.join(growth))
	var progression := player_class.get("progression", {}) as Dictionary
	var every := int(progression.get("automatic_increment_every", 0))
	var increments := progression.get("automatic_increments", {}) as Dictionary
	if every > 0 and not increments.is_empty():
		var bonuses: Array[String] = []
		for stat_key: String in StatOrder.select(increments.keys()):
			bonuses.append(_format_stat_gain(stat_key, int(CombatRules.STAT_GROWTH.get(stat_key, 0)) * int(increments[stat_key])))
		lines.append(tr(CLASS_AUTO_LINE_KEY).format({"every": every, "next": _get_next_class_bonus_level(every), "stats": CLASS_STAT_SEPARATOR.join(bonuses)}))
	return lines

## Next level at which a class with a free bonus every `every` levels gets it. The rule
## (CombatRules.convert_available_level_ups()) grants it on reaching a level that is a multiple
## of `every`, and only with a class chosen; the class is chosen at level 10 or later, so the
## first bonus is the next multiple above the current level (level 10 -> 12, 12 -> 14).
func _get_next_class_bonus_level(every: int) -> int:
	var level := int(player_state.get("level", 1))
	return (level / every + 1) * every

## Passive lines of `class_id` (DNG-56), one per passive ability that requires the class:
## "Passive from level 10: Mana Shell, +1 mana after each round you attack (up to your maximum)."
## The text comes from the passive's first effect (CLASS_PASSIVE_<EFFECT>), the amount from its
## CombatRules.PASSIVE_AMOUNT_FIELD and the level from its unlock_level. A passive with an
## effect that has no text is skipped.
func _get_class_passive_lines(class_id: String) -> Array[String]:
	var lines: Array[String] = []
	for ability: Dictionary in CombatRules.load_player_abilities():
		var requirements: Array = ability.get("class_requirements", [])
		var effects: Array = ability.get("effects", [])
		if String(ability.get("type", "")) != CombatRules.ABILITY_TYPE_PASSIVE or not requirements.has(class_id) or effects.is_empty():
			continue
		var key := CLASS_PASSIVE_PREFIX + String(effects[0]).to_upper()
		if tr(key) == key:
			continue
		lines.append(tr(key).format({
			"level": int(ability.get("unlock_level", CombatRules.CLASS_CHOICE_LEVEL)),
			"ability": LocalizedNames.ability(String(ability.get("name", ""))),
			"amount": int(ability.get(CombatRules.PASSIVE_AMOUNT_FIELD, 0)),
		}))
	return lines

## Active attacks reserved for `class_id` (their class_requirements name it), in data order.
func _get_class_attacks(class_id: String) -> Array[Dictionary]:
	var attacks: Array[Dictionary] = []
	for ability: Dictionary in CombatRules.load_player_abilities():
		var requirements: Array = ability.get("class_requirements", [])
		if String(ability.get("type", "")) == CombatRules.ABILITY_TYPE_ATTACK and bool(ability.get("active", true)) and requirements.has(class_id):
			attacks.append(ability)
	return attacks

## "Life +7": translated stat name and the gain.
func _format_stat_gain(stat_key: String, amount: int) -> String:
	return "%s +%s" % [StatHelp.get_stat_name(stat_key), str(amount)]

## Translated class name from its id ("mage" -> "Mage" / "Mago").
func _get_class_display_name(class_id: String) -> String:
	var player_class := CombatRules.get_player_class(class_id)
	return LocalizedNames.player_class(class_id, String(player_class.get("name", class_id)))

## Tap on "Choose <class>" (DNG-51): asks "Choose Mage?" first, because CombatRules refuses a
## second class choice (CLASS_ALREADY_SELECTED), so the choice is final for this hero.
func _request_player_class(class_id: String) -> void:
	var class_name_text := _get_class_display_name(class_id)
	_show_confirmation(CLASS_CONFIRM_TITLE_KEY, CLASS_CONFIRM_MESSAGE_KEY, Callable(self, "_select_player_class").bind(class_id), CLASS_CONFIRM_ACCEPT_KEY, {"text_args": {"class": class_name_text}})

## Confirmed class choice: stores it, saves, and refreshes Level Up (the class section turns into
## the chosen class card with the "Class chosen!" feedback, scrolled into view) and the hub.
func _select_player_class(class_id: String) -> void:
	var result: Dictionary = CombatRules.select_player_class(player_state, class_id)
	if bool(result.get("selected", false)):
		class_just_chosen = true
		_persist_player_state()
		_update_level_allocation_view()
		_update_hub_header()
		allocation_scroll.scroll_vertical = 0

## Lets a touch drag that starts on any control inside `scroll` scroll it (DNG-50). Godot passes
## a press to the parent ScrollContainer only through controls whose mouse_filter is PASS, and
## Buttons and PanelContainers default to STOP, so dragging on the − / + buttons, the stat guide
## card or the class cards did nothing (only the thin scrollbar worked). Switching STOP to PASS
## keeps taps working: a tap still presses the button, and a drag past the deadzone scrolls
## and cancels the press. IGNORE controls are left alone.
func _let_drags_scroll(scroll: ScrollContainer) -> void:
	for child: Node in scroll.get_children():
		if child is Control:
			_pass_mouse_recursive(child as Control)

## Sets every STOP control in the subtree of `control` (itself included) to PASS.
func _pass_mouse_recursive(control: Control) -> void:
	if control.mouse_filter == Control.MOUSE_FILTER_STOP:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Node in control.get_children():
		if child is Control:
			_pass_mouse_recursive(child as Control)

func _normalize_monster_stat_source(monster: Dictionary) -> Dictionary:
	return {
		"life": max(1, int(monster.get("max_life", monster.get("life", 1)))),
		"current_life": int(monster.get("current_life", monster.get("life", 0))),
		"armor": max(1, int(monster.get("armor", 1))),
		"current_armor": int(monster.get("armor", 0)),
		"mana": max(1, int(monster.get("max_mana", monster.get("mana", 1)))),
		"current_mana": int(monster.get("current_mana", monster.get("mana", 0))),
		"speed": max(1, int(monster.get("speed", 1))),
		"current_speed": int(monster.get("current_speed", monster.get("speed", 0))),
		"strength": max(1, int(monster.get("strength", 1))),
		"current_strength": int(monster.get("current_strength", monster.get("strength", 0))),
	}

func _ensure_active_monster_max_stats() -> void:
	if active_monster_location.is_empty() or not active_monster_location.get("content", {}) is Dictionary:
		return
	var monster := active_monster_location["content"] as Dictionary
	if not monster.has("max_life"):
		monster["max_life"] = int(monster.get("life", 0))
	if not monster.has("current_life"):
		monster["current_life"] = int(monster.get("life", monster.get("max_life", 0)))
	if not monster.has("max_mana"):
		monster["max_mana"] = int(monster.get("mana", 0))
	if not monster.has("current_mana"):
		monster["current_mana"] = int(monster.get("mana", monster.get("max_mana", 0)))
	if not monster.has("strength"):
		monster["strength"] = int(monster.get("damage", 1))
	if not monster.has("current_strength"):
		monster["current_strength"] = int(monster.get("strength", 1))
	if not monster.has("speed"):
		monster["speed"] = 3
	if not monster.has("current_speed"):
		monster["current_speed"] = int(monster.get("speed", 3))
	if not monster.has("level"):
		monster["level"] = 1
	active_monster_location["content"] = monster

func _get_location_icon_path(location: Dictionary) -> String:
	if location.is_empty() or not bool(location.get("visible", false)):
		return ""
	return String(LOCATION_ICON_PATHS.get(String(location.get("type", "")), ""))

func _get_monster_asset_path(monster: Dictionary) -> String:
	return String(MONSTER_ASSET_PATHS.get(String(monster.get("name", "")), FALLBACK_MONSTER_ASSET))

func _get_map_window() -> Dictionary:
	var total_columns := int(dungeon["number_of_columns"])
	var total_rows := int(dungeon["number_of_rows"])
	var visible_columns := mini(total_columns, MAP_VIEW_COLUMNS)
	var visible_rows := mini(total_rows, MAP_VIEW_ROWS)
	var half_columns := floori(float(visible_columns) / 2.0)
	var half_rows := floori(float(visible_rows) / 2.0)
	var start_column := clampi(int(current_location.get("column", 1)) - half_columns, 1, maxi(1, total_columns - visible_columns + 1))
	var start_row := clampi(int(current_location.get("row", 1)) - half_rows, 1, maxi(1, total_rows - visible_rows + 1))
	return {
		"start_column": start_column,
		"end_column": start_column + visible_columns - 1,
		"start_row": start_row,
		"end_row": start_row + visible_rows - 1,
		"columns": visible_columns,
		"rows": visible_rows,
	}

func _update_exploration_actions() -> void:
	collect_treasure_button.visible = current_location.get("type") == DungeonGenerator.LOCATION_QUEST and not bool(current_location.get("visited", false))
	collect_treasure_button.disabled = dungeon_exit_pending
	# Rest is disabled with a visible reason when it cannot be used (like Fight, DNG-16).
	rest_button.disabled = dungeon_exit_pending or CombatRules.get_rest_block_reason(player_state) != ""
	_update_rest_hint()
	_refresh_explore_feedback()
	# Retreat only works on the entrance; elsewhere it is disabled and its caption says why (DNG-17).
	retreat_button.disabled = current_location.get("type") != DungeonGenerator.LOCATION_ENTRANCE
	_update_retreat_hint()

## Retreat action: leaves the dungeon alive from the entrance, keeping the dungeon experience, and
## shows a result with the experience kept and the progress toward the next level (DNG-17).
## Away from the entrance it changes nothing: the button is disabled and its caption says why.
func _retreat() -> void:
	_cancel_map_walk()
	if dungeon_exit_pending:
		return
	if current_location.get("type") != DungeonGenerator.LOCATION_ENTRANCE:
		_update_exploration_actions()  # Keeps the button disabled and its reason visible.
		return
	var result := CombatRules.retreat_from_entrance(player_state)
	if bool(result.get("depleted", false)):
		_exit_dungeon_if_player_depleted()
		return
	# Read before committing: the commit moves it into the total and resets it to zero.
	var experience_banked := int(player_state.get("dungeon_experience", 0))
	CombatRules.commit_dungeon_experience(player_state)
	dungeon = {}
	current_location = {}
	previous_location = {}
	active_monster_location = {}
	_clear_feedback()
	_persist_player_state()
	_apply_player_stats()
	_show_new_game_view()
	_show_game_result(tr(RESULT_RETREATED_TITLE_KEY), _format_retreat_summary(experience_banked))

## Retreat result text: the safe-return line, the dungeon experience kept and, on its own line,
## the total experience against the next level threshold (or that a level up is ready).
## Call after commit_dungeon_experience(), so the total already includes the banked experience.
func _format_retreat_summary(experience_banked: int) -> String:
	var kept_line := tr(RESULT_RETREATED_NOTHING_KEPT_KEY)
	if experience_banked > 0:
		kept_line = tr(RESULT_RETREATED_KEPT_KEY) % str(experience_banked)
	var level := int(player_state.get("level", 1))
	var total := int(player_state.get("current_experience", 0))
	var next_threshold := CombatRules.get_experience_threshold(level)
	var progress_line: String
	if total >= next_threshold:
		progress_line = tr(RESULT_RETREATED_LEVEL_READY_KEY).format({"total": total})
	else:
		progress_line = tr(RESULT_RETREATED_PROGRESS_KEY).format({
			"total": total,
			"next": next_threshold,
			"missing": next_threshold - total,
			"level": level + 1,
		})
	return _join_lines([tr(RESULT_RETREATED_MESSAGE_KEY), kept_line, progress_line])

func _show_damage_overlay(message: String) -> void:
	_show_feedback_overlay(message, DAMAGE_FEEDBACK_ASSET)

func _show_experience_overlay(experience_gained: int) -> void:
	var message := tr("COMBAT_EXPERIENCE_GAINED_AMOUNT") % str(experience_gained)
	_show_feedback_overlay(message, EXPERIENCE_FEEDBACK_ASSET)

func _show_feedback_overlay(message: String, icon_path: String, after_hidden: Callable = Callable()) -> void:
	damage_overlay_text.text = message
	damage_overlay_icon.texture = load(icon_path)
	damage_overlay.visible = true
	var timer := get_tree().create_timer(0.8)
	timer.timeout.connect(Callable(self, "_hide_damage_overlay").bind(after_hidden))

func _hide_damage_overlay(after_hidden: Callable = Callable()) -> void:
	if is_instance_valid(damage_overlay):
		damage_overlay.visible = false
	if after_hidden.is_valid():
		after_hidden.call()

func _create_roll_display(node_name: String) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = ""
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	return label

func _update_roll_displays(_result: Dictionary) -> void:
	_clear_roll_displays()

func _clear_roll_displays() -> void:
	if is_instance_valid(player_roll_display):
		player_roll_display.text = ""
	if is_instance_valid(monster_roll_display):
		monster_roll_display.text = ""

## Completes the dungeon when every monster is defeated and shows its result. `victory_summary`
## (the last fight's victory lines) is placed above the rewards so one modal covers both.
func _complete_dungeon_if_ready(_experience_gained: int, victory_summary: String = "") -> bool:
	var total_monsters: int = DungeonGenerator.count_total_monsters(dungeon)
	var defeated_monsters: int = DungeonGenerator.count_defeated_monsters(dungeon)
	dungeon["total_monsters"] = total_monsters
	dungeon["defeated_monsters"] = defeated_monsters
	if total_monsters == 0 or defeated_monsters < total_monsters:
		return false
	dungeon["completed"] = true
	var reputation_gained: int = defeated_monsters
	# Level XP bonus for clearing the dungeon, on top of the run XP (DNG-52 explains it).
	var completion_bonus: int = defeated_monsters * CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER
	var run_experience: int
	var experience_gained: int
	if bool(player_state.get("in_dungeon", false)):
		run_experience = int(player_state.get("dungeon_experience", 0))
		experience_gained = CombatRules.commit_dungeon_experience(player_state, completion_bonus)
	else:
		run_experience = maxi(0, _experience_gained)
		experience_gained = run_experience + completion_bonus
		player_state["current_experience"] = int(player_state.get("current_experience", 0)) + completion_bonus
	player_state["current_reputation"] = int(player_state.get("current_reputation", 0)) + reputation_gained
	CombatRules.restore_status_after_alive_exit(player_state)
	_persist_player_state()
	dungeon = {}
	current_location = {}
	previous_location = {}
	active_monster_location = {}
	_clear_feedback()
	_apply_player_stats()
	_show_new_game_view()
	var rewards := _format_completion_rewards(experience_gained, run_experience, completion_bonus, reputation_gained)
	_show_game_result(tr(RESULT_COMPLETED_TITLE_KEY), _join_lines([victory_summary, rewards]))
	return true

## Reward lines of the dungeon-complete result (DNG-52): the level XP and reputation gained, then
## where the level XP comes from, so "+41 level XP" after a 36 run XP expedition is explained:
## "Level XP: 36 run XP + 5 completion bonus (1 per monster)."
func _format_completion_rewards(experience_gained: int, run_experience: int, completion_bonus: int, reputation_gained: int) -> String:
	var rewards := tr(DUNGEON_COMPLETED_REWARDS_KEY).format({"total": experience_gained, "reputation": reputation_gained})
	var breakdown := tr(DUNGEON_COMPLETED_XP_BREAKDOWN_KEY).format({
		"run": run_experience,
		"bonus": completion_bonus,
		"per_monster": CombatRules.DUNGEON_COMPLETION_XP_PER_MONSTER,
	})
	return _join_lines([rewards, breakdown])

func _move_left() -> void:
	move_player("left")

func _move_up() -> void:
	move_player("up")

func _move_down() -> void:
	move_player("down")

func _move_right() -> void:
	move_player("right")

func _flee_encounter() -> void:
	if active_monster_location.is_empty() or dungeon_exit_pending:
		return
	var previous_life: int = int(player_state.get("current_life", 0))
	var result: Dictionary = CombatRules.attempt_flee(player_state, active_monster_location, next_flee_roll, next_counter_roll, next_player_dodge_roll)
	next_flee_roll = -1.0
	next_counter_roll = -1.0
	next_player_dodge_roll = -1.0
	_set_encounter_hint("")
	var flee_entries := _show_combat_entries(CombatFeedback.entries_for_flee(result, _active_monster_data_name()))
	_update_roll_displays(result)
	_apply_player_stats()

	if _exit_dungeon_if_player_depleted():
		return

	if int(player_state.get("current_life", 0)) < previous_life:
		_show_damage_overlay(_damage_overlay_message(flee_entries, result))

	if bool(result.get("fled", false)):
		active_monster_location = {}
		_set_encounter_hint("")
		_show_dungeon_explore_view()
		# The hero is still on the monster's cell: say so and how to fight it again (DNG-53 c).
		_show_explore_message(tr(FLED_MESSAGE_KEY))
		_warn_about_run_safety()
		_persist_run_checkpoint()
		return

	_update_monster_encounter()
	_warn_about_run_safety()
	_persist_run_checkpoint()

# --- Fight feedback: log, floating numbers, hint (DNG-13) ----------------------------------

## Builds the fight log (above the Fight button) and the floating-number layer. The layer is
## added right after the damage overlay so numbers stay visible over it, under every modal.
func _add_combat_feedback_ui() -> void:
	fight_log = FightLog.new()
	var action_buttons := encounter_feedback.get_parent()
	action_buttons.add_child(fight_log)
	action_buttons.move_child(fight_log, encounter_feedback.get_index())
	damage_numbers = DamageNumbers.new()
	add_child(damage_numbers)
	# Numbers belong to the fight: they disappear as soon as the encounter view closes
	# (victory, escape, depletion) instead of floating over the next screen.
	monster_encounter_view.visibility_changed.connect(func() -> void:
		if not monster_encounter_view.visible:
			damage_numbers.clear())
	# The hint line is only shown when it has text, so it takes no room during a normal fight.
	encounter_feedback.custom_minimum_size = Vector2.ZERO
	_set_encounter_hint("")

## Adds one action's entries to the fight log and floats each attack's damage (or outcome
## word) over the portrait of whoever received it. Returns the entries for the caller.
func _show_combat_entries(entries: Array[Dictionary]) -> Array[Dictionary]:
	if entries.is_empty():
		return entries
	fight_log.add_entries(entries)
	for entry: Dictionary in entries:
		var text := CombatFeedback.float_text(entry)
		if text == "":
			continue
		var target_is_player := String(entry["target"]) == CombatFeedback.TARGET_PLAYER
		var is_damage := int(entry.get("damage", 0)) > 0
		var portrait: Control = encounter_player_asset if target_is_player else monster_image_asset
		damage_numbers.spawn(portrait, text, DamageNumbers.color_for(is_damage, target_is_player), is_damage)
	return entries

## Text of the damage overlay after the player was hurt: the log line of the attack that hurt
## them ("Bat's Bite: 2 damage to you"), or the rules message when there is no such line.
func _damage_overlay_message(entries: Array[Dictionary], result: Dictionary) -> String:
	for entry: Dictionary in entries:
		if String(entry["target"]) == CombatFeedback.TARGET_PLAYER and int(entry.get("damage", 0)) > 0:
			return String(entry["text"])
	return tr(String(result.get("message_key", "COMBAT_COUNTERATTACK_HIT")))

## Sets the encounter hint line (e.g. "Not enough energy or mana to attack") and hides the line
## when it is empty.
func _set_encounter_hint(text: String) -> void:
	encounter_feedback.text = text
	encounter_feedback.visible = text != ""

## English data name of the monster being fought ("" when there is none).
func _active_monster_data_name() -> String:
	return String((active_monster_location.get("content", {}) as Dictionary).get("name", ""))

## Builds the attack buttons above Flee, taking the scene's Fight button as the first one.
func _add_attack_buttons() -> void:
	attack_buttons = AttackButtons.new()
	var action_buttons := fight_button.get_parent()
	var index := fight_button.get_index()
	action_buttons.add_child(attack_buttons)
	action_buttons.move_child(attack_buttons, index)
	attack_buttons.adopt_first_button(fight_button)

## Shows one button per unlocked attack with its translated name, damage (Strength bonus
## included), costs, accuracy and armour-piercing notes and, while it cannot be paid, the
## reason. Every button is disabled while the run is ending.
func _refresh_attack_buttons() -> void:
	if not is_instance_valid(attack_buttons):
		return
	var options: Array[Dictionary] = []
	var strength := int(player_state.get("current_strength", player_state.get("strength", 0)))
	for attack: Dictionary in CombatRules.get_unlocked_attacks(player_state):
		var accuracy := CombatRules.get_accuracy_bonus(attack)
		var piercing := CombatRules.get_armor_piercing(attack)
		options.append({
			"id": String(attack.get("id", "")),
			"name": LocalizedNames.ability(String(attack.get("name", ""))),
			"damage": CombatRules.get_attack_damage(attack, false, strength),
			"energy_cost": int(attack.get("energy_cost", CombatRules.ENERGY_ATTACK_COST)),
			"mana_cost": int(attack.get("mana_cost", 0)),
			"accuracy_text": tr(ATTACK_ACCURACY_KEY) % str(accuracy * CombatRules.DODGE_PERCENT_PER_ROLL) if accuracy > 0 else "",
			"piercing_text": tr(ATTACK_PIERCING_KEY) % str(piercing) if piercing > 0 else "",
			"reason": "" if dungeon_exit_pending else _get_attack_block_hint(attack),
			"disabled": dungeon_exit_pending,
		})
	attack_buttons.set_options(options)

## Localized reason why `attack` cannot be used right now ("Needs 3 mana"), or "" when it can.
func _get_attack_block_hint(attack: Dictionary) -> String:
	var reason := CombatRules.get_attack_block_reason(player_state, attack)
	if reason == "":
		return ""
	var missing_cost := int(attack.get("energy_cost", CombatRules.ENERGY_ATTACK_COST)) if reason == CombatRules.ATTACK_BLOCKED_NO_ENERGY else int(attack.get("mana_cost", 0))
	return tr(String(ATTACK_BLOCKED_KEYS[reason])) % str(missing_cost)

func _update_monster_info_button() -> void:
	if not is_instance_valid(monster_info_button):
		return
	monster_info_button.visible = not active_monster_location.is_empty()

func _show_monster_info() -> void:
	if active_monster_location.is_empty() or not is_instance_valid(monster_info_modal):
		return
	var monster := active_monster_location.get("content", {}) as Dictionary
	var attacks: Array = monster.get("attacks", [])
	var lines: Array[String] = []
	for attack_variant: Variant in attacks:
		if not attack_variant is Dictionary:
			continue
		var attack := attack_variant as Dictionary
		var effects: Array = attack.get("effects", [])
		var effect_names := PackedStringArray()
		for effect_variant: Variant in effects:
			effect_names.append(LocalizedNames.effect(String(effect_variant)))
		var effect_text := tr("ENCOUNTER_MONSTER_NO_EFFECTS") if effect_names.is_empty() else ", ".join(effect_names)
		lines.append(tr(MONSTER_ATTACK_LINE_KEY) % [
			LocalizedNames.ability(String(attack.get("name", "Attack"))),
			# Show the damage the attack really deals, including the monster's Strength bonus.
			str(CombatRules.get_attack_damage(attack, false, int(monster.get("current_strength", monster.get("strength", 0))))),
			str(int(attack.get("mana_cost", attack.get("energy_cost", 0)))),
			str(int(attack.get("unlock_level", 1))),
			effect_text,
		])
	if lines.is_empty():
		lines.append(tr("ENCOUNTER_MONSTER_NO_ATTACKS"))
	TextWrap.set_label_text(monster_info_text, "\n".join(lines))
	monster_info_modal.visible = true

func _hide_monster_info() -> void:
	if is_instance_valid(monster_info_modal):
		monster_info_modal.visible = false
