extends SceneTree
## Command-line balance playtest. See tools/playtest_bot.gd for the player behaviour.
##
## Usage:
##   godot --headless --path . -s res://tools/playtest.gd -- [runs=200] [games=1] [seed=1] [dir=user://playtest] [allocation=default] [class=<id>]
## allocation: default | strength | balanced | tank | armored (see PlaytestBot.ALLOCATION_ORDERS).
## class=<id> (mage | knight | thief) makes the bot always pick that class at level 10 (default:
## a random class), to compare classes and their level-10 passives (DNG-56).
## Optional overrides to try alternatives: monster_points=<rate> (base monster points per level)
## mid_monster_points=<rate> (monster levels 5-9) and sanctuary_chance=<percent> (chance of a
## sanctuary in dungeons from player level 5), see DungeonGenerator.
## Prints one JSON summary line prefixed with "PLAYTEST " (rates, runs to each level, per-band
## results and blocked fight rounds).

const PlaytestBot := preload("res://tools/playtest_bot.gd")

func _init() -> void:
	var options := {"runs": 200, "games": 1, "seed": 1, "dir": "user://playtest", "allocation": "default"}
	for arg: String in OS.get_cmdline_user_args():
		var parts := arg.split("=", true, 1)
		options[parts[0]] = parts[1] if parts.size() > 1 else true
	if options.has("monster_points"):
		preload("res://scripts/dungeon_generator.gd").monster_points_per_level = float(options["monster_points"])
	if options.has("mid_monster_points"):
		preload("res://scripts/dungeon_generator.gd").mid_monster_points_per_level = float(options["mid_monster_points"])
	if options.has("sanctuary_chance"):
		preload("res://scripts/dungeon_generator.gd").sanctuary_chance_percent = int(options["sanctuary_chance"])
	await process_frame
	var bot := PlaytestBot.new(self, String(options["allocation"]))
	bot.forced_class = String(options.get("class", ""))
	var summary: Dictionary = await bot.run_playtest(int(options["runs"]), int(options["games"]), int(options["seed"]), String(options["dir"]))
	print("PLAYTEST ", JSON.stringify(summary))
	quit(0)
