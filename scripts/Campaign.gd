class_name CampaignData
extends RefCounted
## Campaign levels: each one has its own goal, danger rule, move budget and minimum time.

const DEFAULT_MIN_SECONDS := 40.0

static var LEVELS := [
	{
		"id": 1, "title": "ПЕРВЫЕ ЛИНИИ",
		"desc": "Собери 4 линии.",
		"type": "lines", "goal": 4, "moves": 24, "size": 8, "event": "",
	},
	{
		"id": 2, "title": "СТЕКЛОДУВ",
		"desc": "Соедини лаву с песком во время пробуждения.",
		"type": "glass", "goal": 30, "moves": 24, "size": 8, "event": "",
		"prefill": [[7, 1, "lava"]],
	},
	{
		"id": 3, "title": "АЛХИМИК",
		"desc": "Сведи лаву с водой во время пробуждения.",
		"type": "obsidian", "goal": 40, "moves": 24, "size": 8, "event": "",
		"prefill": [[7, 1, "lava"]],
	},
	{
		"id": 4, "title": "ДВОЙНОЙ УДАР",
		"desc": "Собери две линии за один ход.",
		"type": "combo", "goal": 1, "moves": 24, "size": 8, "event": "",
	},
	{
		"id": 5, "title": "НЕ ДАЙ ВСТРЕТИТЬСЯ",
		"desc": "Лава и вода не должны встретиться.",
		"type": "time", "goal": 40, "moves": 30, "size": 8, "event": "",
		"fail_on": "lava_water",
		"prefill": [[7, 1, "lava"], [7, 6, "water"]],
	},
	{
		"id": 6, "title": "ЗАПРЕТНАЯ ЗОНА",
		"desc": "Не касайся жёлто-чёрных кубиков.",
		"type": "time", "goal": 40, "moves": 30, "size": 8, "event": "",
		"hazards": [[0, 3], [0, 4]],
	},
	{
		"id": 7, "title": "ОСТОРОЖНО, ПОРОХ",
		"desc": "Порох не должен взорваться.",
		"type": "time", "goal": 40, "moves": 30, "size": 8, "event": "",
		"fail_on": "explode",
		"prefill": [[7, 2, "gunpowder"], [7, 3, "gunpowder"]],
	},
	{
		"id": 8, "title": "ОСТОРОЖНО, ОГОНЬ",
		"desc": "Ничего не должно загореться.",
		"type": "time", "goal": 40, "moves": 30, "size": 8, "event": "",
		"fail_on": "ignite",
		"prefill": [[7, 2, "plant"], [7, 5, "oil"]],
	},
	{
		"id": 9, "title": "МИННОЕ ПОЛЕ",
		"desc": "Не касайся трёх жёлто-чёрных кубиков.",
		"type": "time", "goal": 40, "moves": 32, "size": 8, "event": "",
		"hazards": [[0, 2], [0, 5], [1, 4]],
	},
	{
		"id": 10, "title": "ЦВЕТЕНИЕ",
		"desc": "Собери 8 линий, пока всё растёт.",
		"type": "lines", "goal": 8, "moves": 34, "size": 8, "event": "bloom",
	},
	{
		"id": 11, "title": "НАВОДНЕНИЕ",
		"desc": "Собери 8 линий во время потопа.",
		"type": "lines", "goal": 8, "moves": 34, "size": 8, "event": "flood",
	},
	{
		"id": 12, "title": "СТЕКЛОДУВ В ПЕКЛЕ",
		"desc": "Создай стекло в огненном шторме.",
		"type": "glass", "goal": 40, "moves": 30, "size": 8, "event": "firestorm",
		"prefill": [[7, 2, "sand"], [6, 2, "sand"], [7, 3, "sand"]],
	},
	{
		"id": 13, "title": "ЛЕДНИКОВЫЙ ПЕРИОД",
		"desc": "Собери 2 двойные линии в лютый холод.",
		"type": "combo", "goal": 2, "moves": 30, "size": 8, "event": "ice_age",
	},
	{
		"id": 14, "title": "ВЫЖИТЬ В ШТОРМЕ",
		"desc": "Переживи 2 события подряд.",
		"type": "event_end", "goal": 2, "moves": 34, "size": 8, "event": "firestorm",
	},
	{
		"id": 15, "title": "ЛАВА ПРОТИВ ВОДЫ",
		"desc": "Лава и вода порознь, кубики нетронуты.",
		"type": "time", "goal": 40, "moves": 32, "size": 8, "event": "",
		"fail_on": "lava_water",
		"hazards": [[0, 2], [0, 5]],
		"prefill": [[7, 1, "lava"], [7, 6, "water"]],
	},
	{
		"id": 16, "title": "ЛЕГЕНДА",
		"desc": "Финальное испытание на поле 10×10.",
		"type": "time", "goal": 45, "moves": 34, "size": 10, "event": "",
		"fail_on": "lava_water",
		"hazards": [[0, 3], [0, 6], [1, 5]],
		"prefill": [[9, 1, "lava"], [9, 8, "water"]],
	},
]


static func count() -> int:
	return LEVELS.size()


static func get_level(index: int) -> Dictionary:
	if index < 0 or index >= LEVELS.size():
		return {}
	return LEVELS[index].duplicate(true)


static func min_seconds(level: Dictionary) -> float:
	if str(level.get("type", "")) == "time":
		return float(level.get("goal", DEFAULT_MIN_SECONDS))
	return float(level.get("min_seconds", DEFAULT_MIN_SECONDS))


static func goal_text(level: Dictionary) -> String:
	var goal := int(level.get("goal", 0))
	match str(level.get("type", "score")):
		"score":
			return "Набери %d очков" % goal
		"lines":
			return "Собери %d %s" % [goal, "линию" if goal == 1 else "линий"]
		"combo":
			return "Собери двойную линию" if goal == 1 \
				else "Собери %d двойные линии" % goal
		"awaken":
			return "Запусти %d %s" % [goal,
				"пробуждение" if goal == 1 else "пробуждения"]
		"time":
			return "Продержись %d секунд" % goal
		"event_end":
			return "Переживи %d %s" % [goal,
				"событие" if goal == 1 else "события"]
		"glass":
			return "Создай стекло: %d" % goal
		"obsidian":
			return "Создай обсидиан: %d" % goal
	return "Выполни цель"


static func rule_text(level: Dictionary) -> String:
	var parts: Array = []
	var fail := str(level.get("fail_on", ""))
	var hazard_list: Array = level.get("hazards", [])
	var has_hazards := not hazard_list.is_empty()
	match fail:
		"lava_water":
			if has_hazards:
				parts.append("Лава ≠ вода")
			else:
				parts.append("Лава и вода не должны встретиться")
		"explode":
			parts.append("Порох не должен взорваться")
		"ignite":
			parts.append("Ничего не должно загореться")
	if has_hazards:
		parts.append("Не трогай кубики" if fail == "lava_water" \
			else "Не трогай жёлто-чёрные кубики")
	match str(level.get("type", "")):
		"glass":
			parts.append("Лава + песок = стекло")
		"obsidian":
			parts.append("Лава + вода = обсидиан")
	var event_id := str(level.get("event", ""))
	if event_id != "":
		var event := EventDefs.get_event(event_id)
		if not event.is_empty():
			parts.append("Событие: " + str(event.get("name", "")))
	return " · ".join(parts)
