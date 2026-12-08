class_name CampaignData
extends RefCounted
## Campaign levels: each one has a clear goal, a move budget and an optional event.

static var LEVELS := [
	{
		"id": 1, "title": "ПЕРВЫЕ ЛИНИИ",
		"desc": "Набери 60 очков.", "type": "score", "goal": 60,
		"moves": 24, "size": 8, "event": "",
	},
	{
		"id": 2, "title": "РАЗГОН",
		"desc": "Набери 140 очков.", "type": "score", "goal": 140,
		"moves": 30, "size": 8, "event": "",
	},
	{
		"id": 3, "title": "ЧИСТЫЕ ЛИНИИ",
		"desc": "Собери 4 линии.", "type": "lines", "goal": 4,
		"moves": 30, "size": 8, "event": "",
	},
	{
		"id": 4, "title": "НАВОДНЕНИЕ",
		"desc": "Набери 200 очков во время потопа.", "type": "score", "goal": 200,
		"moves": 30, "size": 8, "event": "flood",
	},
	{
		"id": 5, "title": "ДВОЙНАЯ ЛИНИЯ",
		"desc": "Собери комбо из двух линий за один ход.", "type": "combo", "goal": 1,
		"moves": 26, "size": 8, "event": "",
	},
	{
		"id": 6, "title": "ОГНЕННЫЙ ШТОРМ",
		"desc": "Набери 280 очков в пекле.", "type": "score", "goal": 280,
		"moves": 30, "size": 8, "event": "firestorm",
	},
	{
		"id": 7, "title": "ПРОБУЖДЕНИЕ",
		"desc": "Запусти 4 пробуждения.", "type": "awaken", "goal": 4,
		"moves": 30, "size": 8, "event": "",
	},
	{
		"id": 8, "title": "ЛЕДНИКОВЫЙ ПЕРИОД",
		"desc": "Набери 350 очков на поле 10×10.", "type": "score", "goal": 350,
		"moves": 30, "size": 10, "event": "ice_age",
	},
	{
		"id": 9, "title": "ЦВЕТЕНИЕ",
		"desc": "Собери 8 линий, пока всё растёт.", "type": "lines", "goal": 8,
		"moves": 34, "size": 8, "event": "bloom",
	},
	{
		"id": 10, "title": "ВЫЖИТЬ В ШТОРМЕ",
		"desc": "Переживи 2 события.", "type": "event_end", "goal": 2,
		"moves": 32, "size": 8, "event": "firestorm",
	},
	{
		"id": 11, "title": "МАСТЕР",
		"desc": "Набери 600 очков на поле 10×10.", "type": "score", "goal": 600,
		"moves": 34, "size": 10, "event": "",
	},
	{
		"id": 12, "title": "ЛЕГЕНДА",
		"desc": "Набери 800 очков в лютый холод.", "type": "score", "goal": 800,
		"moves": 36, "size": 10, "event": "ice_age",
	},
]


static func count() -> int:
	return LEVELS.size()


static func get_level(index: int) -> Dictionary:
	if index < 0 or index >= LEVELS.size():
		return {}
	return LEVELS[index].duplicate(true)


static func goal_text(level: Dictionary) -> String:
	match str(level.get("type", "score")):
		"score":
			return "Набери %d очков" % int(level.get("goal", 0))
		"lines":
			return "Собери %d %s" % [int(level.get("goal", 0)),
				"линию" if int(level.get("goal", 0)) == 1 else "линий"]
		"combo":
			return "Собери двойную линию"
		"awaken":
			return "Запусти %d %s" % [int(level.get("goal", 0)),
				"пробуждение" if int(level.get("goal", 0)) == 1 else "пробуждения"]
		"event_end":
			return "Переживи %d %s" % [int(level.get("goal", 0)),
				"событие" if int(level.get("goal", 0)) == 1 else "события"]
	return "Выполни цель"
