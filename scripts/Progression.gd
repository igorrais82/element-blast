extends Node
## Daily missions, stars and collection progress.

signal mission_completed(mission: Dictionary)
signal collection_changed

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


func _ready() -> void:
	load_data()
	ensure_daily()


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
	if changed:
		save()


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


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	stars = int(cfg.get_value("progress", "stars", 0))
	daily_date = str(cfg.get_value("progress", "daily_date", ""))
	discovered.clear()
	for name in cfg.get_value("progress", "discovered", PackedStringArray()):
		discovered.append(str(name))
	missions.clear()
	var parsed = JSON.parse_string(str(cfg.get_value("progress", "missions", "[]")))
	if parsed is Array:
		for mission in parsed:
			if mission is Dictionary:
				missions.append(mission)


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "stars", stars)
	cfg.set_value("progress", "daily_date", daily_date)
	cfg.set_value("progress", "discovered", PackedStringArray(discovered))
	cfg.set_value("progress", "missions", JSON.stringify(missions))
	cfg.save(SAVE_PATH)
