extends Node
## Daily missions, stars, collection, achievements and campaign progress.

signal mission_completed(mission: Dictionary)
signal collection_changed
signal stars_changed
signal achievement_unlocked(achievement: Dictionary)

const SAVE_PATH := "user://element_blast_progress.cfg"
const MISSION_POOL := [
	{"id": "lines8", "title": "ЛИНЕЙНЫЙ МАСТЕР", "desc": "Собери 8 линий.", "kind": "lines", "goal": 8},
	{"id": "combo2", "title": "КОМБО", "desc": "Собери 2 комбо за одну линию.", "kind": "combo", "goal": 2},
	{"id": "obsidian3", "title": "АЛХИМИК", "desc": "Создай 3 обсидиана.", "kind": "obsidian", "goal": 3},
	{"id": "glass2", "title": "СТЕКЛОДУВ", "desc": "Получи 2 стекла из лавы и песка.", "kind": "glass", "goal": 2},
	{"id": "events2", "title": "ВЫЖИТЬ В ШТОРМ", "desc": "Переживи 2 события.", "kind": "event_end", "goal": 2},
	{"id": "awaken4", "title": "РАЗБУДИ СТИХИИ", "desc": "Запусти 4 пробуждения.", "kind": "awakening", "goal": 4},
	{"id": "place30", "title": "СТРОИТЕЛЬ", "desc": "Поставь 30 блоков.", "kind": "place", "goal": 30},
	{"id": "discover3", "title": "ИССЛЕДОВАТЕЛЬ", "desc": "Открой 3 новые стихии.", "kind": "discover", "goal": 3},
	{"id": "level2", "title": "ПУТЕШЕСТВЕННИК", "desc": "Пройди 2 уровня кампании.", "kind": "level_complete", "goal": 2},
	{"id": "steam10", "title": "ПАРОВОЙ КОТЁЛ", "desc": "Вызови 10 паровых реакций.", "kind": "steam", "goal": 10},
	{"id": "freeze10", "title": "ЛЕДЯНОЙ МАСТЕР", "desc": "Заморозь 10 раз.", "kind": "freeze", "goal": 10},
	{"id": "ignite8", "title": "ПОДЖИГАТЕЛЬ", "desc": "Устрой 8 возгораний.", "kind": "ignite", "goal": 8},
	{"id": "boom3", "title": "ПИРОТЕХНИК", "desc": "Устрой 3 взрыва.", "kind": "explode", "goal": 3},
	{"id": "melt10", "title": "ПЛАВИЛЬЩИК", "desc": "Расплавь 10 блоков.", "kind": "melt", "goal": 10},
	{"id": "runscore500", "title": "РЕЗУЛЬТАТИВНЫЙ", "desc": "Набери 500 очков за партии.", "kind": "run_score", "goal": 500},
	{"id": "combo4", "title": "КОМБО-СЕРИЯ", "desc": "Собери 4 комбо.", "kind": "combo", "goal": 4},
]

const ACHIEVEMENTS := [
	{"id": "first_line", "title": "ПЕРВАЯ ЛИНИЯ", "desc": "Собери первую линию.", "kind": "lines", "goal": 1},
	{"id": "lines50", "title": "ЛИНЕЙНЫЙ МАСТЕР", "desc": "Собери 50 линий.", "kind": "lines", "goal": 50},
	{"id": "combo5", "title": "КОМБО-МАСТЕР", "desc": "Собери 5 комбо.", "kind": "combo", "goal": 5},
	{"id": "builder100", "title": "СТРОИТЕЛЬ", "desc": "Поставь 100 блоков.", "kind": "place", "goal": 100},
	{"id": "alchemist10", "title": "АЛХИМИК", "desc": "Создай 10 обсидианов.", "kind": "obsidian", "goal": 10},
	{"id": "glazier5", "title": "СТЕКЛОДУВ", "desc": "Получи 5 стёкол.", "kind": "glass", "goal": 5},
	{"id": "awakener10", "title": "ПРОБУЖДАЮЩИЙ", "desc": "Запусти 10 пробуждений.", "kind": "awakening", "goal": 10},
	{"id": "survivor5", "title": "ВЫЖИВШИЙ", "desc": "Переживи 5 событий.", "kind": "event_end", "goal": 5},
	{"id": "collector10", "title": "КОЛЛЕКЦИОНЕР", "desc": "Открой 10 стихий.", "kind": "discover", "goal": 10},
	{"id": "record1000", "title": "РЕКОРДСМЕН", "desc": "Набери 1000 очков за игру.", "kind": "score_max", "goal": 1000},
	{"id": "traveler5", "title": "ПУТЕШЕСТВЕННИК", "desc": "Пройди 5 уровней кампании.", "kind": "level_complete", "goal": 5},
	{"id": "legend_all", "title": "ЛЕГЕНДА", "desc": "Пройди все 16 уровней кампании.", "kind": "level_complete", "goal": 16},
]

const ID_TO_NAME := {
	"stone": "Камень", "sand": "Песок", "water": "Вода", "lava": "Лава",
	"acid": "Кислота", "ice": "Лёд", "fire": "Огонь", "oil": "Нефть",
	"plant": "Росток", "gunpowder": "Порох", "obsidian": "Обсидиан",
	"glass": "Стекло", "steam": "Пар", "smoke": "Дым",
	"seaweed": "Водоросли", "sponge": "Губка", "coal": "Уголь",
	"ash": "Пепел", "snow": "Снег", "crystal": "Кристалл",
	"spore": "Споры", "flower": "Цветок",
	"iron": "Железо", "copper": "Медь", "gold": "Золото", "silver": "Серебро",
	"lead": "Свинец", "tin": "Олово", "mercury": "Ртуть", "titanium": "Титан",
	"mushroom": "Гриб", "moss": "Мох", "vine": "Лоза", "pollen": "Пыльца",
	"slime": "Слизь", "bone": "Кость", "shell": "Ракушка", "fungus": "Плесень",
}

var stars := 0
var daily_date := ""
var missions: Array = []
var discovered: Array[String] = []
var totals := {}
var achievements: Array[String] = []
var level_stars := {}
var level_fails := {}
var runs: Array = []
var daily_claim_day := -1
var daily_streak := 0

const MAX_RUNS := 20
const DAILY_BONUSES := ["lines", "reactions", "start"]

var _last_save_ms := 0


func _ready() -> void:
	load_data()
	ensure_daily()
	_check_achievements()


# ---------------------------------------------------------------------------
# Daily missions
# ---------------------------------------------------------------------------

func ensure_daily() -> void:
	var today := Time.get_date_string_from_system()
	if daily_date == today and missions.size() > 0:
		return
	daily_date = today
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(today)
	var pool := MISSION_POOL.duplicate(true)
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	missions = []
	for i in mini(3, pool.size()):
		var mission: Dictionary = pool[i]
		mission["progress"] = 0
		mission["done"] = false
		missions.append(mission)
	save()


func record(kind: String, amount := 1) -> void:
	var changed := false
	totals[kind] = int(totals.get(kind, 0)) + amount
	for mission in missions:
		if str(mission["kind"]) != kind or bool(mission["done"]):
			continue
		mission["progress"] = mini(int(mission["goal"]),
			int(mission["progress"]) + amount)
		changed = true
		if int(mission["progress"]) >= int(mission["goal"]):
			mission["done"] = true
			stars += 1
			mission_completed.emit(mission)
			stars_changed.emit()
	if changed:
		_deferred_save()
	_check_achievements()


func record_max(kind: String, value: int) -> void:
	if value <= int(totals.get(kind, 0)):
		return
	totals[kind] = value
	_deferred_save()
	_check_achievements()


func discover(element_id: String) -> void:
	var name := str(ID_TO_NAME.get(element_id, ""))
	if name == "" or discovered.has(name):
		return
	discovered.append(name)
	record("discover", 1)
	save()
	collection_changed.emit()


func is_discovered_name(name: String) -> bool:
	return discovered.has(name)


func collection_count() -> int:
	return discovered.size()


# ---------------------------------------------------------------------------
# Daily reward
# ---------------------------------------------------------------------------

func _today_index() -> int:
	return int(floor(Time.get_unix_time_from_system() / 86400.0))


func can_claim_daily() -> bool:
	return _today_index() != daily_claim_day


func daily_reward_preview() -> int:
	if not can_claim_daily():
		return 0
	var today := _today_index()
	var streak := daily_streak + 1 if today == daily_claim_day + 1 else 1
	return mini(7, streak + 1)


func claim_daily() -> int:
	var today := _today_index()
	if today == daily_claim_day:
		return 0
	if today == daily_claim_day + 1:
		daily_streak += 1
	else:
		daily_streak = 1
	daily_claim_day = today
	var reward := mini(7, daily_streak + 1)
	stars += reward
	save()
	stars_changed.emit()
	return reward


func daily_bonus_today() -> String:
	return str(DAILY_BONUSES[_today_index() % DAILY_BONUSES.size()])


func daily_bonus_id() -> String:
	if _today_index() != daily_claim_day:
		return ""
	return daily_bonus_today()


func daily_bonus_text(id: String) -> String:
	match id:
		"lines":
			return "+50% очков за линии"
		"reactions":
			return "+50% очков за реакции"
		"start":
			return "+150 очков на старте"
	return ""


# ---------------------------------------------------------------------------
# Campaign progress
# ---------------------------------------------------------------------------

func level_star(level_id: int) -> int:
	return int(level_stars.get(str(level_id), 0))


func complete_campaign_level(level_id: int, stars_earned: int) -> void:
	var key := str(level_id)
	var earned := clampi(stars_earned, 1, 3)
	if earned > int(level_stars.get(key, 0)):
		level_stars[key] = earned
		level_fails.erase(key)
		save()
		record("level_complete", 1)


func campaign_completed_count() -> int:
	var total := 0
	for key in level_stars:
		if int(level_stars[key]) > 0:
			total += 1
	return total


func record_level_fail(level_id: int) -> int:
	var key := str(level_id)
	level_fails[key] = int(level_fails.get(key, 0)) + 1
	save()
	return int(level_fails[key])


func can_skip_level(level_id: int) -> bool:
	var key := str(level_id)
	return not level_stars.has(key) and int(level_fails.get(key, 0)) >= 3


func skip_campaign_level(level_id: int) -> void:
	var key := str(level_id)
	if not level_stars.has(key):
		level_stars[key] = 0
		save()


# ---------------------------------------------------------------------------
# Local records
# ---------------------------------------------------------------------------

func record_run(score: int, lines: int, reactions: int, label := "БЕСКОНЕЧНО") -> void:
	if score <= 0:
		return
	runs.append({
		"score": score, "lines": lines, "reactions": reactions,
		"ts": Time.get_unix_time_from_system(), "label": label,
	})
	runs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0)))
	if runs.size() > MAX_RUNS:
		runs.resize(MAX_RUNS)
	save()


func best_week_score() -> int:
	var cutoff := Time.get_unix_time_from_system() - 7.0 * 86400.0
	for run in runs:
		if float(run.get("ts", 0.0)) >= cutoff:
			return int(run.get("score", 0))
	return 0


func total_level_stars() -> int:
	var total := 0
	for key in level_stars:
		total += int(level_stars[key])
	return total


func highest_unlocked(total_levels: int) -> int:
	var index := 1
	while index <= total_levels and level_stars.has(str(index)):
		index += 1
	return mini(index, total_levels)


# ---------------------------------------------------------------------------
# Achievements
# ---------------------------------------------------------------------------

func achievement_count() -> int:
	return achievements.size()


func has_achievement(id: String) -> bool:
	return achievements.has(id)


func _achievement_value(kind: String) -> int:
	match kind:
		"discover":
			return discovered.size()
		"level_complete":
			return campaign_completed_count()
		"score_max":
			return int(totals.get("score_max", 0))
	return int(totals.get(kind, 0))


func _check_achievements() -> void:
	var unlocked := false
	for achievement in ACHIEVEMENTS:
		var id := str(achievement["id"])
		if achievements.has(id):
			continue
		if _achievement_value(str(achievement["kind"])) < int(achievement["goal"]):
			continue
		achievements.append(id)
		unlocked = true
		achievement_unlocked.emit(achievement.duplicate(true))
	if unlocked:
		save()


func _deferred_save() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_save_ms < 900:
		return
	_last_save_ms = now
	save()


# ---------------------------------------------------------------------------
# Persistence
# ---------------------------------------------------------------------------

func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	stars = int(cfg.get_value("progress", "stars", 0))
	daily_date = str(cfg.get_value("progress", "daily_date", ""))
	daily_claim_day = int(cfg.get_value("progress", "daily_claim_day", -1))
	daily_streak = int(cfg.get_value("progress", "daily_streak", 0))
	discovered.clear()
	for name in cfg.get_value("progress", "discovered", PackedStringArray()):
		discovered.append(str(name))
	achievements.clear()
	for id in cfg.get_value("progress", "achievements", PackedStringArray()):
		achievements.append(str(id))
	missions.clear()
	var parsed = JSON.parse_string(str(cfg.get_value("progress", "missions", "[]")))
	if parsed is Array:
		for mission in parsed:
			if mission is Dictionary:
				missions.append(mission)
	totals.clear()
	var parsed_totals = JSON.parse_string(str(cfg.get_value("progress", "totals", "{}")))
	if parsed_totals is Dictionary:
		for key in parsed_totals:
			totals[str(key)] = int(parsed_totals[key])
	level_stars.clear()
	var parsed_stars = JSON.parse_string(str(cfg.get_value("progress", "level_stars", "{}")))
	if parsed_stars is Dictionary:
		for key in parsed_stars:
			level_stars[str(key)] = int(parsed_stars[key])
	level_fails.clear()
	var parsed_fails = JSON.parse_string(str(cfg.get_value("progress", "level_fails", "{}")))
	if parsed_fails is Dictionary:
		for key in parsed_fails:
			level_fails[str(key)] = int(parsed_fails[key])
	runs.clear()
	var parsed_runs = JSON.parse_string(str(cfg.get_value("progress", "runs", "[]")))
	if parsed_runs is Array:
		for entry in parsed_runs:
			if entry is Dictionary:
				runs.append(entry)
		runs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("score", 0)) > int(b.get("score", 0)))
		if runs.size() > MAX_RUNS:
			runs.resize(MAX_RUNS)


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "stars", stars)
	cfg.set_value("progress", "daily_date", daily_date)
	cfg.set_value("progress", "daily_claim_day", daily_claim_day)
	cfg.set_value("progress", "daily_streak", daily_streak)
	cfg.set_value("progress", "discovered", PackedStringArray(discovered))
	cfg.set_value("progress", "achievements", PackedStringArray(achievements))
	cfg.set_value("progress", "missions", JSON.stringify(missions))
	cfg.set_value("progress", "totals", JSON.stringify(totals))
	cfg.set_value("progress", "level_stars", JSON.stringify(level_stars))
	cfg.set_value("progress", "level_fails", JSON.stringify(level_fails))
	cfg.set_value("progress", "runs", JSON.stringify(runs))
	cfg.save(SAVE_PATH)
