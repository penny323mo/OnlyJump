extends "res://tests/route.gd"

func finish_at(times: Array) -> void:
	for pair: Array in times:
		game.elapsed=pair[1]
		game.on_landing(pair[0],0.)
	game.update_hud()

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	game.web_command(["review_segment"])
	if not check(game.phase=="playing" and not game.practice_start,"no shortcut during a run"):return
	finish_at([[6,15.12],[12,22.68],[6,25.],[18,42.45],[24,57.50]])
	if not check(game.native_label.text.contains("00:19.77") and game.native_label.text.contains("玩具跑車"),"show actual longest trainable split"):return
	var review: Dictionary=game.get("summit_review")
	if not check(review.times==[1512,756,1977,1505] and review.practice==12,"first arrivals, not revisits"):return
	var winner:=game.summit_times.best.duplicate(true)
	game.web_command(["review_segment",18])
	if not check(game.phase=="won","the browser cannot choose a different checkpoint"):return
	game.web_command(["review_segment"])
	if not check(game.phase=="playing" and game.practice_start==12 and game.practice_goal==18 and game.resume_point.is_empty(),"one action start from the recommended stop"):return
	finish_at([[18,6.]])
	game.web_command(["review_segment"])
	if not check(game.phase=="won" and game.get("summit_review").is_empty() and game.summit_times.best==winner,"practice remains separate"):return
	game.start_run()
	finish_at([[6,25.],[12,35.],[18,45.],[24,57.50]])
	if not check(game.get("summit_review").times==[2500,1000,1000,1250] and game.get("summit_review").practice==18 and game.summit_times.best==winner,"tie uses current split, not old PB or untrainable start"):return
	game.start_run()
	finish_at([[12,31.],[6,33.],[18,70.],[24,80.]])
	if not check(game.get("summit_review").times==[3300,-1,-1,1000] and game.get("summit_review").practice==18 and game.summit_times.best==winner,"no inverted or overlapping intervals on slower runs"):return
	game.start_run()
	finish_at([[6,18.],[18,55.],[24,73.]])
	if not check(game.get("summit_review").times==[1800,-1,-1,1800] and game.get("summit_review").practice==18,"missing arrival is not zero or carried from a prior run"):return
	game.start_run()
	finish_at([[24,76.]])
	game.web_command(["review_segment"])
	if not check(game.get("summit_review").practice==0 and game.phase=="won","no suggestion for unknown times"):return
	game.start_run()
	game.resumed_ascent=true
	finish_at([[6,1.],[12,5.],[18,9.],[24,12.]])
	game.web_command(["review_segment"])
	if not check(game.phase=="won" and game.get("summit_review").is_empty() and game.summit_times.best==winner,"resume never offers official splits"):return
	for mode in [Game.Challenge.PRECISION,Game.Challenge.DRILL,Game.Challenge.WEEKLY]:
		game.start_run(1 if mode==Game.Challenge.DRILL else 0,false,mode)
		finish_at([[game.practice_goal,8.]])
		game.web_command(["review_segment"])
		if not check(game.phase=="won" and game.get("summit_review").is_empty(),"challenge wins don't inherit splits"):return
	game.start_run()
	finish_at([[6,10.],[12,25.],[18,40.],[24,50.]])
	if not check(game.get("summit_review").practice==6,"equal durations choose first trainable stretch"):return
	game.practice_unlocks=0
	game.web_command(["review_segment"])
	if not check(game.phase=="won","recheck permission at activation"):return
	game.show_intro()
	if not check(game.get("summit_review").is_empty(),"clear the report on return"):return
	print("PASS current summit splits, skips, ties, direction, practice handoff and mode isolation")
	game.free()
	quit()
