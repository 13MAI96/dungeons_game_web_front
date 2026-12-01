extends SceneTree
## Verifies the clarify-reputation-and-penalty change (DNG-35):
##
## 1. The reputation help says how it is earned and, since it has no effect yet, that its use
##    is coming in a future update ("Coming soon" / "Próximamente"), in English and Spanish.
## 2. No translation still uses the old death wording: "secuela" in Spanish, "sequel" or
##    "permanent life" in English (the loss is not permanent: a level up recovers it).
## 3. The life help, the low-life warnings and the death message state the real loss, filled
##    from CombatRules (DEATH_MAX_LIFE_PENALTY_PERCENT / get_death_life_penalty), not a number
##    typed into the text, and say it lasts until the next level up.
## 4. The death penalty rule itself: rounded up, at least 1, exact for multiples of 10.
## 5. Both .po files have the same keys and no duplicate msgid.
## Run: godot --headless --path . -s res://tests/verify_help_wording.gd

const CombatRules := preload("res://scripts/combat_rules.gd")
const StatHelp := preload("res://scripts/stat_help.gd")
## Translation files checked, by locale.
const PO_FILES := {"en": "res://localization/menu.en.po", "es": "res://localization/menu.es.po"}
## Old death wording that must not appear in any translation, by locale (lower-case).
const RETIRED_PENALTY_PHRASES := {
	"en": ["sequel", "permanent life"],
	"es": ["secuela", "permanente de vida"],
}
## Phrases the reputation help must contain, by locale: how it is earned and "coming soon".
const REPUTATION_HELP_MUST_MENTION := {
	"en": ["completing a dungeon", "Coming soon", "future update"],
	"es": ["completar una mazmorra", "Próximamente", "futura actualización"],
}
## How each locale says "<N> maximum life until you level up" (N is filled in by the caller).
const PENALTY_PHRASE := {
	"en": "%d maximum life until you level up",
	"es": "%d de vida máxima hasta que subas de nivel",
}
## How the life help states the percentage lost on death (N is the rule constant).
const LIFE_HELP_PENALTY_PHRASE := {
	"en": "%d%% of your maximum life until you level up",
	"es": "%d%% de tu vida máxima hasta que subas de nivel",
}
## Keys whose text talks about the death penalty with a {penalty} placeholder.
const PENALTY_MESSAGE_KEYS := ["LOW_LIFE_MESSAGE", "LOW_LIFE_MESSAGE_NO_EXPERIENCE", "COMBAT_DEATH_SEQUEL"]

func _init() -> void:
	var checks: Array[Callable] = [
		_check_death_penalty_rule,
		_check_po_files,
		_check_reputation_help,
		_check_life_help_states_rule_value,
		_check_penalty_messages_state_real_value,
	]
	for check: Callable in checks:
		if not check.call():
			return
	TranslationServer.set_locale("en")
	quit(0)

## Reports a failed check and ends the run with exit code 1. Returns false for `return _fail()`.
func _fail(message: String) -> bool:
	push_error(message)
	TranslationServer.set_locale("en")
	quit(1)
	return false

## A player whose effective maximum life is `max_life` (no active death penalty).
func _player_with_max_life(max_life: int) -> Dictionary:
	var player := CombatRules.create_default_player()
	player["life"] = max_life
	player["current_life"] = max_life
	player["life_sequel_penalty"] = 0
	player["life_sequel_active"] = false
	return player

## Reads a .po file into {"entries": {msgid: msgstr}, "duplicates": [msgid, ...]}. Only the
## single-line entries this project uses; the empty header msgid is skipped.
func _read_po(path: String) -> Dictionary:
	var entries := {}
	var duplicates: Array[String] = []
	var current_id := ""
	for raw_line: String in FileAccess.get_file_as_string(path).split("\n"):
		var line := raw_line.strip_edges()
		if line.begins_with("msgid "):
			current_id = line.trim_prefix("msgid ").trim_prefix("\"").trim_suffix("\"").c_unescape()
			if current_id != "" and entries.has(current_id):
				duplicates.append(current_id)
		elif line.begins_with("msgstr ") and current_id != "":
			entries[current_id] = line.trim_prefix("msgstr ").trim_prefix("\"").trim_suffix("\"").c_unescape()
			current_id = ""
	return {"entries": entries, "duplicates": duplicates}

## The rule: DEATH_MAX_LIFE_PENALTY_PERCENT of the current maximum life, rounded up, at least 1;
## apply_death_sequel() takes exactly get_death_life_penalty() and reports it.
func _check_death_penalty_rule() -> bool:
	# {max life: expected loss} with the current 10 % rule.
	var expected_by_max_life := {1: 1, 5: 1, 10: 1, 11: 2, 20: 2, 30: 3, 70: 7}
	if CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT != 10:
		return _fail("This table assumes a 10 %% death penalty; update it with the rule.")
	for max_life: int in expected_by_max_life:
		var penalty: int = CombatRules.get_death_life_penalty(_player_with_max_life(max_life))
		if penalty != int(expected_by_max_life[max_life]):
			return _fail("Dying with %d maximum life should cost %d, got %d." % [max_life, expected_by_max_life[max_life], penalty])
	var player := _player_with_max_life(30)
	var announced: int = CombatRules.get_death_life_penalty(player)
	var result: Dictionary = CombatRules.apply_death_sequel(player)
	if int(result.get("sequel_amount", -1)) != announced or int(player["life_sequel_penalty"]) != announced:
		return _fail("apply_death_sequel should take the announced %d maximum life, got %s." % [announced, result])
	return true

## Same keys in both files, no duplicate msgid, and none of the old death wording.
func _check_po_files() -> bool:
	var keys_by_locale := {}
	for locale: String in PO_FILES:
		var parsed := _read_po(PO_FILES[locale])
		var duplicates: Array[String] = parsed["duplicates"]
		if not duplicates.is_empty():
			return _fail("%s has duplicate msgids: %s" % [PO_FILES[locale], duplicates])
		var entries: Dictionary = parsed["entries"]
		keys_by_locale[locale] = entries.keys()
		for key: String in entries:
			var text := String(entries[key]).to_lower()
			for phrase: String in RETIRED_PENALTY_PHRASES[locale]:
				if text.contains(phrase):
					return _fail("%s still says \"%s\" in %s: \"%s\"." % [PO_FILES[locale], phrase, key, entries[key]])
	var english_keys: Array = keys_by_locale["en"]
	var spanish_keys: Array = keys_by_locale["es"]
	english_keys.sort()
	spanish_keys.sort()
	if english_keys != spanish_keys:
		return _fail("menu.en.po and menu.es.po should have the same keys.")
	return true

## The reputation help explains how it is earned and that its use is coming in an update.
func _check_reputation_help() -> bool:
	for locale: String in REPUTATION_HELP_MUST_MENTION:
		TranslationServer.set_locale(locale)
		var help := StatHelp.get_stat_description("reputation")
		for phrase: String in REPUTATION_HELP_MUST_MENTION[locale]:
			if not help.contains(phrase):
				return _fail("The %s reputation help should mention \"%s\", got \"%s\"." % [locale, phrase, help])
	return true

## The life help shows DEATH_MAX_LIFE_PENALTY_PERCENT, through a placeholder (not typed in).
func _check_life_help_states_rule_value() -> bool:
	var percent: int = CombatRules.DEATH_MAX_LIFE_PENALTY_PERCENT
	for locale: String in LIFE_HELP_PENALTY_PHRASE:
		TranslationServer.set_locale(locale)
		var raw := TranslationServer.translate("STAT_LIFE_HELP")
		if not raw.contains("%s%%"):
			return _fail("The %s life help should take the percentage from the rule (%%s%%%%), got \"%s\"." % [locale, raw])
		var help := StatHelp.get_stat_description("life")
		var expected: String = LIFE_HELP_PENALTY_PHRASE[locale] % percent
		if not help.contains(expected):
			return _fail("The %s life help should say \"%s\", got \"%s\"." % [locale, expected, help])
	return true

## Low-life warnings and the death message fill {penalty} with the rule's value (formatted the
## way main.gd formats them) and say the loss lasts until the next level up.
func _check_penalty_messages_state_real_value() -> bool:
	var penalty: int = CombatRules.get_death_life_penalty(_player_with_max_life(30))
	for locale: String in PENALTY_PHRASE:
		TranslationServer.set_locale(locale)
		for key: String in PENALTY_MESSAGE_KEYS:
			var raw := TranslationServer.translate(key)
			if not raw.contains("{penalty}"):
				return _fail("%s (%s) should take the loss from the rule via {penalty}, got \"%s\"." % [key, locale, raw])
			var text := raw.format({"life": 3, "experience": 9, "penalty": penalty})
			var expected: String = PENALTY_PHRASE[locale] % penalty
			if not text.contains(expected) or text.contains("{"):
				return _fail("%s (%s) should say \"%s\", got \"%s\"." % [key, locale, expected, text])
	return true
