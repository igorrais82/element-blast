extends Node
## Headless smoke test for campaign completion, failure rules, unlocks and daily reward.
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

	_check(CampaignData.count() == 16, "campaign should have 16 levels")
	var level: Dictionary = CampaignData.get_level(0)
	_check(not level.is_empty(), "first level should exist")

	main.start_campaign_level(0)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main.campaign_active, "campaign level should start")
	_check(main.campaign_moves_left == int(level["moves"]),
		"move budget should be applied")
	_check(main.game.rows == int(level["size"]), "level board size should be applied")
	_check(main.game.queued_event.is_empty(),
		"handcrafted levels without events should not schedule random events")
	_check(main.briefing_open, "large level briefing should open on level start")
	_check(main.briefing_goal.get_theme_font_size("font_size") >= 36,
		"briefing goal should be displayed in huge font")
	_check(CampaignData.min_seconds(level) == 40.0,
		"every level should require at least 40 seconds")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	main._on_briefing_gui_input(click)
	await get_tree().process_frame
	_check(not main.briefing_open, "tap should close the level briefing")

	main.game.stats["lines"] = int(level["goal"])
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not main.campaign_completed_now,
		"level should not complete before the 40 second minimum")
	main.campaign_elapsed = 60.0
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main.campaign_completed_now, "level should complete when goal and time are met")
	_check(main.complete_overlay.visible, "completion overlay should appear")
	_check(Progression.level_star(1) >= 1, "first level should be marked as completed")
	_check(Progression.highest_unlocked(CampaignData.count()) >= 2,
		"second level should unlock")

	# --- hazard cubes: touching a forbidden cube fails the level ----------
	main.start_campaign_level(5)
	await get_tree().process_frame
	_check(main.campaign_active, "hazard level should start")
	main._hide_level_briefing()
	_check(main.game.board[0][3] != null and str(main.game.board[0][3]["t"]) == "hazard",
		"forbidden cube should be placed on the board")
	main._place_debug_cell(1, 3, "stone")
	main.game.begin_awakening()
	await get_tree().create_timer(1.0).timeout
	await get_tree().process_frame
	_check(main.campaign_completed_now, "hazard contact should fail the level")
	_check(main.complete_overlay.visible, "fail overlay should appear after hazard contact")
	_check(main.complete_title.text.contains("КУБИК"),
		"fail overlay should explain the forbidden cube (got: %s)" % main.complete_title.text)

	# --- lava + water contact fails the level ------------------------------
	var time_level: Dictionary = CampaignData.get_level(4)
	_check(str(time_level.get("type", "")) == "time" \
		and int(time_level.get("goal", 0)) >= 40,
		"danger levels should require holding out for 40 seconds")
	main.start_campaign_level(4)
	await get_tree().process_frame
	main._hide_level_briefing()
	_check(main.game.board[7][1] != null and str(main.game.board[7][1]["t"]) == "lava",
		"lava should be placed for the separation level")
	_check(main.game.board[7][6] != null and str(main.game.board[7][6]["t"]) == "water",
		"water should be placed for the separation level")
	main._place_debug_cell(7, 2, "water")
	main.game.begin_awakening()
	await get_tree().create_timer(1.0).timeout
	await get_tree().process_frame
	_check(main.campaign_completed_now, "lava meeting water should fail the level")
	_check(main.complete_title.text.contains("ЛАВА"),
		"fail overlay should explain the lava/water contact (got: %s)" % main.complete_title.text)

	# --- daily reward -------------------------------------------------------
	Progression.daily_claim_day = -1
	Progression.daily_streak = 0
	var stars_before := Progression.stars
	var reward := Progression.claim_daily()
	_check(reward == 2, "first daily reward should be 2 stars (got %d)" % reward)
	_check(Progression.stars == stars_before + reward,
		"daily reward should add stars")
	_check(Progression.claim_daily() == 0, "daily reward can only be claimed once")

	# --- endless mode -------------------------------------------------------
	main.start_endless()
	await get_tree().process_frame
	_check(not main.campaign_active, "endless mode should disable campaign rules")
	_check(main.game.rows == Profile.board_size,
		"endless mode should use the profile board size")
	_check(main.game.random_events, "endless mode should keep random events")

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
