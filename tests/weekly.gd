extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.art.lost_property.load_collected(7)
	game.start_run()
	game.player.reset_at(game.art.stop_position(6))
	await frames(12)
	game.toggle_pause()
	game.show_intro()
	var bookmark:=game.resume_point.duplicate(true)
	var high:=game.best
	var unlocked:=game.practice_unlocks
	var week_now:=game.weekly.week
	game.weekly.refresh(316800.)
	game.web_command(["weekly_preview"])
	if not check(game.weekly.week==week_now,"opening an old menu refreshes the weekly route"):return
	game.web_command(["weekly"])
	if not check(game.phase=="playing" and game.practice_start in [Land.Branches.CARGO_NET,Land.Branches.SHEET,Land.Branches.AWNING],"weekly job accessible with complete collection and bookmark"):return
	await frames(12)
	var source:=game.practice_start
	if not check(game.ledge==source and game.player.is_on_floor(),"delivery starts on a real lower support"):return
	game.toggle_pause()
	game.web_command(["restart"])
	await frames(10)
	if not check(game.ledge==source and game.elapsed<.3,"retry keeps the job"):return
	game.elapsed=34.5
	game.falls=1
	game.on_landing(game.practice_goal,0.)
	if not check(game.phase=="won" and game.native_label.text.contains("委託"),"delivery result"):return
	var save:=ConfigFile.new()
	if not check(save.load(course_test_save)==OK and save.get_value("weekly","best_cs",0)==3450 and save.get_value("weekly","stamps",0)>0,"independent clock and stamp"):return
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	await frames(4)
	game.web_command(["weekly"])
	game.elapsed=38.
	game.on_landing(game.practice_goal,0.)
	if not check(save.load(course_test_save)==OK and save.get_value("weekly","best_cs",0)==3450 and save.get_value("weekly","clean_cs",0)==3800,"slower clean run earns its own time after reload"):return
	if not check(not bookmark.is_empty() and game.resume_point==bookmark and game.best==high and game.practice_unlocks==unlocked and game.practice_times.records.is_empty() and game.summit_times.best.is_empty() and game.art.lost_property.collected==7,"commission preserves every ascent domain"):return
	# Macau Monday 00:00. The same Monday is used by players abroad.
	var cycle:=game.weekly
	cycle.refresh(316799.)
	if not check(cycle.week==-1,"Sunday belongs to the previous job"):return
	cycle.refresh(316800.)
	if not check(cycle.week==0,"Macau Monday starts the next job"):return
	for week in 3:
		cycle.refresh(316800.+week*604800.)
		game.web_command(["restart"])
		await frames(12)
		var start_id: int=[Land.Branches.AWNING,Land.Branches.CARGO_NET,Land.Branches.SHEET][week]
		if not check(game.ledge==start_id and game.player.is_on_floor(),"safe weekly start "+str(week)):return
		var first: int=[2,15,21][week]
		var goal: int=[6,18,24][week]
		for target in range(first,goal+1):
			if not await leap(target,Vector3.ZERO,false):return
		if not check(game.phase=="won" and game.falls==0 and game.practice_times.records.is_empty(),"real zero-fall delivery "+str(week)):return
	if not check(cycle.stamps==7 and game.resume_point==bookmark,"all three postage stamps remain separate from permanent items"):return
	game.show_intro()
	cycle.refresh(316800.)
	game.web_command(["weekly"])
	if not check(game.ledge==Land.Branches.AWNING and cycle.week==0,"a displayed ticket stays valid across midnight"):return
	game.show_intro()
	game.start_run()
	if not check(game.practice_start==0 and game.ledge==0,"leave delivery for normal play"):return
	print("PASS weekly dispatch, retry, stamps, independent clocks and bookmark isolation")
	quit(0)
