extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	# Keep a real official foothold, then play without unlocking practice.
	game.start_run()
	game.player.reset_at(Land.ROUTE[2]+Vector3.UP*.15)
	await frames(20)
	game.toggle_pause()
	game.show_intro()
	var saved:=FileAccess.get_file_as_bytes(course_test_save)
	var point:=game.resume_point.duplicate(true)
	if not check(not point.is_empty() and not saved.is_empty(),"official baseline"):return
	game.web_command(["precision"])
	await frames(12)
	if not check(game.phase=="playing" and game.ledge==1 and game.practice_goal==6,"five landings start on the stool without an unlock"):return
	var score=game.get("precision")
	if not check(score!=null and score.visible and score.marks.is_empty(),"one live target before any jump"):return
	for target in range(2,7):
		if not check(score.position.distance_to(Land.ROUTE[target])<.15,"marker over the next surface"):return
		if not await leap(target):return
		print("score ",score.marks," ",game.player.position-Land.ROUTE[target])
		if not check(score.marks.size()==target-1,"one mark per landing"):return
		await frames(7)
	if not check(game.phase=="won" and not score.visible and score.best==score.total() and score.best>=300 and game.native_label.text.contains("五跳"),"five physical jumps finish and show the score"):return
	if not check(game.resume_point==point and game.practice_unlocks==0 and game.practice_times.records.is_empty() and game.weekly.stamps==0 and saved==FileAccess.get_file_as_bytes(course_test_save),"challenge cannot overwrite ascent, practice or delivery"):return
	var best:int=score.best
	game.web_command(["restart"])
	await frames(12)
	if not check(score.marks.is_empty() and score.best==best and score.visible and game.ledge==1,"retry preserves only session best"):return
	game.player.position=Land.ROUTE[2]+Vector3.RIGHT*.91
	game.on_landing(2,1.)
	game.player.position=Land.ROUTE[2]
	game.on_landing(2,1.)
	game.on_landing(1,1.)
	game.on_landing(2,1.)
	game.on_landing(Land.Branches.DRAWER,1.)
	if not check(score.marks==[20],"no second chance by walking, dropping down, bouncing or using a branch"):return
	game.player.position=Land.ROUTE[4]+Vector3.LEFT*.51
	game.on_landing(4,1.)
	if not check(score.marks==[20,0,60],"skipping forfeits a mark, outer ring scores 60"):return
	var offsets=score.get("offsets")
	if not check(offsets!=null and offsets.size()==3 and offsets[1]==null,"first contacts retain an offset, skips have no invented landing"):return
	if not check(offsets[0][0]>80 and offsets[0][1]<-30 and offsets[2][0]<-40,"right and forward are relative to the previous station, even on a bend"):return
	game.toggle_pause()
	var frozen:=game.elapsed
	await frames(15)
	if not check(not score.visible and game.elapsed==frozen and score.total()==80,"paused target and score"):return
	game.toggle_pause()
	game.player.position=Vector3.DOWN*11.
	await frames(18)
	if not check(game.ledge==1 and score.total()==80 and score.visible,"street recovery preserves scored jumps"):return
	game.player.position=Land.ROUTE[6]
	game.on_landing(6,1.)
	if not check(game.phase=="won" and score.marks==[20,0,60,0,100] and score.best==best,"exact total, skipped targets and session best"):return
	for invalid in [0,6,1.5,"2"]:
		game.web_command(["drill",invalid])
		if not check(game.phase=="won","reject invalid drill number"):return
	for station in range(1,6):
		game.web_command(["drill",float(station)])
		await frames(12)
		if not check(game.phase=="playing" and game.ledge==station and game.practice_goal==station+1 and score.visible and score.position.distance_to(Land.ROUTE[station+1])<.15,"drill spawns on the actual preceding object, facing its target"):return
		game.web_command(["drill",station%5+1])
		if not check(game.ledge==station,"no mid-jump station switch"):return
		if not await leap(station+1):return
		if not check(game.phase=="won" and score.marks.size()==1 and score.total()>0 and score.offsets.size()==1 and score.best==best,"single landing, no fabricated five-jump best"):return
	game.web_command(["restart"])
	await frames(10)
	game.web_command(["jump"])
	await frames(65)
	if not check(game.phase=="won" and game.ledge==5 and score.marks==[0] and score.offsets==[null],"landing back on the takeoff object is a miss"):return
	game.web_command(["drill",3])
	await frames(10)
	game.on_landing(5,1.)
	if not check(game.phase=="won" and score.marks==[0],"overshooting the selected object is a miss"):return
	game.web_command(["restart"])
	await frames(8)
	game.toggle_pause()
	if not check(not score.visible and game.ledge==3,"pause keeps drill selection"):return
	game.web_command(["restart"])
	await frames(8)
	if not check(game.phase=="playing" and game.ledge==3 and score.marks.is_empty(),"repeat selected drill from pause"):return
	game.player.position=Vector3.DOWN*11.
	await frames(8)
	if not check(game.phase=="won" and score.marks==[0] and score.best==best,"street miss has no score or best"):return
	if not check(game.resume_point==point and saved==FileAccess.get_file_as_bytes(course_test_save) and game.practice_times.records.is_empty() and not game.practice_unlocks,"drills leave progress untouched"):return
	game.web_command(["precision"])
	await frames(10)
	if not check(game.phase=="playing" and game.ledge==1 and game.practice_goal==6 and score.marks.is_empty(),"return to a clean full challenge"):return
	print("PASS five individual landing drills, misses, offsets, pause and full rematch")
	game.web_command(["restart"])
	for id in range(2,7):
		game.player.position=Land.ROUTE[id]
		game.on_landing(id,1.)
	if not check(score.best==500 and score.total()==500,"five gold centres"):return
	game.show_intro()
	game.web_command(["continue_ascent"])
	await frames(12)
	if not check(game.resumed_ascent and game.ledge==2 and not score.visible and game.resume_point==point,"continue original run with no challenge target"):return
	print("PASS five precision jumps, first contacts, shortcuts, retry, perfect score and ascent isolation")
	game.free()
	quit()
