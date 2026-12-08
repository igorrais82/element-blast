extends Node
## Headless smoke test for campaign completion, unlocks and the daily reward.
## Run: godot --headless --path . res://tools/CampaignTest.tscn

var failures := 0
var _saved := {}


func _ready() -> void:
	print("=== Element Blast campaign test ===")
	_snapshot_progress()
	var main = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	_check(CampaignData.count() == 12, "campaign should have 12 levels")
	var level: Dictionary = CampaignData.get_level(0)
	_check(not level.is_empty(), "first level should exist")

	main.start_campaign_level(0)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main.campaign_active, "campaign level should start")
	_check(main.campaign_moves_left == int(level["moves"]),
		"move budget should be applied")
	_check(main.game.rows == int(level["size"]), "level board size should be applied")

	main.game.score = int(level["goal"])
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main.campaign_completed_now, "level should complete when goal is reached")
	_check(main.complete_overlay.visible, "completion overlay should appear")
	_check(Progression.level_star(1) >= 1, "first level should be marked as completed")
	_check(Progression.highest_unlocked(CampaignData.count()) >= 2,
		"second level should unlock")

	Progression.daily_claim_day = -1
	Progression.daily_streak = 0
	var stars_before := Progression.stars
	var reward := Progression.claim_daily()
	_check(reward == 2, "first daily reward should be 2 stars (got %d)" % reward)
	_check(Progression.stars == stars_before + reward,
		"daily reward should add stars")
	_check(Progression.claim_daily() == 0, "daily reward can only be claimed once")

	main.start_endless()
	await get_tree().process_frame
	_check(not main.campaign_active, "endless mode should disable campaign rules")
	_check(main.game.rows == Profile.board_size,
		"endless mode should use the profile board size")

	main.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_restore_progress()

	if failures == 0:
		print("ALL CAMPAIGN TESTS PASSED")
		get_tree().quit(0)
	else:
		print("FAILURES: ", failures)
		get_tree().quit(1)


func _snapshot_progress() -> void:
	_saved = {
		"stars": Progression.stars,
		"level_stars": Progression.level_stars.duplicate(true),
		"achievements": Progression.achievements.duplicate(),
		"totals": Progression.totals.duplicate(true),
		"daily_claim_day": Progression.daily_claim_day,
		"daily_streak": Progression.daily_streak,
	}


func _restore_progress() -> void:
	Progression.stars = int(_saved["stars"])
	Progression.level_stars = _saved["level_stars"]
	Progression.achievements = _saved["achievements"]
	Progression.totals = _saved["totals"]
	Progression.daily_claim_day = int(_saved["daily_claim_day"])
	Progression.daily_streak = int(_saved["daily_streak"])
	Progression.save()


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: ", message)
	else:
		failures += 1
		print("  FAIL: ", message)
