class_name CampaignData
extends RefCounted
## Campaign levels: each one has its own goal, danger rule, move budget and optional event.

static var LEVELS := [
	{
		"id": 1, "title": "ПЕРВЫЕ ЛИНИИ",
		"desc": "Собери 2 линии. Заполни целые строки или столбцы.",
		"type": "lines", "goal": 2, "moves": 20, "size": 8, "event": "",
	},
	{
		"id": 2, "title": "СТЕКЛОДУВ",
		"desc": "Создай 2 стекла: соедини лаву с песком во время пробуждения.",
		"type": "glass", "goal": 2, "moves": 28, "size": 8, "event": "",
		"prefill": [[7, 1, "lava"], [6, 1, "lava"], [7, 2, "sand"], [6, 2, "sand"],
			[7, 3, "sand"], [6, 3, "sand"]],
	},
	{
		"id": 3, "title": "АЛХИМИК",
		"desc": "Создай 2 обсидиана: сведи лаву с водой во время пробуждения.",
		"type": "obsidian", "goal": 2, "moves": 28, "size": 8, "event": "",
		"prefill": [[7, 2, "lava"], [7, 5, "water"]],
	},
	{
		"id": 4, "title": "ДВОЙНОЙ УДАР",
		"desc": "Собери двойную линию — две линии за один ход.",
		"type": "combo", "goal": 1, "moves": 24, "size": 8, "event": "",
	},
	{
		"id": 5, "title": "НЕ ДАЙ ВСТРЕТИТЬСЯ",
		"desc": "Переживи 2 пробуждения. Лава и вода не должны коснуться друг друга — раздели их блоками.",
		"type": "survive", "goal": 2, "moves": 20, "size": 8, "event": "",
		"fail_on": "lava_water",
		"prefill": [[7, 1, "lava"], [7, 6, "water"]],
	},
	{
		"id": 6, "title": "ЗАПРЕТНАЯ ЗОНА",
		"desc": "Переживи 2 пробуждения. Ни один блок не должен коснуться жёлто-чёрных кубиков.",
		"type": "survive", "goal": 2, "moves": 20, "size": 8, "event": "",
		"hazards": [[0, 3], [0, 4]],
	},
	{
		"id": 7, "title": "ОСТОРОЖНО, ПОРОХ",
		"desc": "Переживи 2 пробуждения. Порох не должен взорваться — держи огонь и лаву подальше.",
		"type": "survive", "goal": 2, "moves": 20, "size": 8, "event": "",
		"fail_on": "explode",
		"prefill": [[7, 2, "gunpowder"], [7, 3, "gunpowder"]],
	},
	{
		"id": 8, "title": "ОСТОРОЖНО, ОГОНЬ",
		"desc": "Переживи 2 пробуждения. Ничего не должно загореться — береги ростки и нефть от огня.",
		"type": "survive", "goal": 2, "moves": 20, "size": 8, "event": "",
		"fail_on": "ignite",
		"prefill": [[7, 2, "plant"], [7, 5, "oil"]],
	},
	{
		"id": 9, "title": "МИННОЕ ПОЛЕ",
		"desc": "Переживи 3 пробуждения. Держись подальше от трёх жёлто-чёрных кубиков.",
		"type": "survive", "goal": 3, "moves": 22, "size": 8, "event": "",
		"hazards": [[0, 2], [0, 5], [1, 4]],
	},
	{
		"id": 10, "title": "ЦВЕТЕНИЕ",
		"desc": "Собери 8 линий, пока всё растёт как безумное.",
		"type": "lines", "goal": 8, "moves": 34, "size": 8, "event": "bloom",
	},
	{
		"id": 11, "title": "НАВОДНЕНИЕ",
		"desc": "Собери 6 линий во время потопа.",
		"type": "lines", "goal": 6, "moves": 30, "size": 8, "event": "flood",
	},
	{
		"id": 12, "title": "СТЕКЛОДУВ В ПЕКЛЕ",
		"desc": "Получи 3 стекла в огненном шторме: сведи лаву с песком.",
		"type": "glass", "goal": 3, "moves": 30, "size": 8, "event": "firestorm",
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
		"desc": "Переживи 3 пробуждения. Лава и вода не должны встретиться, а блоки — коснуться опасных кубиков.",
		"type": "survive", "goal": 3, "moves": 24, "size": 8, "event": "",
		"fail_on": "lava_water",
		"hazards": [[0, 2], [0, 5]],
		"prefill": [[7, 1, "lava"], [7, 6, "water"]],
	},
	{
		"id": 16, "title": "ЛЕГЕНДА",
		"desc": "Переживи 3 пробуждения на поле 10×10: лава и вода порознь, опасные кубики нетронуты.",
		"type": "survive", "goal": 3, "moves": 28, "size": 10, "event": "",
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
		"survive":
			return "Переживи %d %s" % [goal,
				"пробуждение" if goal == 1 else "пробуждения"]
		"event_end":
			return "Переживи %d %s" % [goal,
				"событие" if goal == 1 else "события"]
		"glass":
			return "Получи %d стекла" % goal
		"obsidian":
			return "Создай %d обсидиана" % goal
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
