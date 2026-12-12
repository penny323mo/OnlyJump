extends "res://tests/route.gd"

func stage_finish(id: int, seconds: float, falls: int) -> void:
	game.start_run(id)
	await frames(8)
	game.elapsed=seconds*.45
	game.player.position=game.art.stop_position(id+3)
	game.on_landing(id+3,0.)
	await frames(2)
	game.falls=falls
	game.elapsed=seconds
	game.player.position=game.art.stop_position(id+6)
	game.on_landing(id+6,0.)

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.practice_unlocks=(1<<6)|(1<<12)|(1<<18)
	game.segment_ghost.load_trace({"version":1,"ascent_cs":2500,"samples":PackedVector4Array([Vector4.ZERO,Vector4(1,2,3,2)])})
	var original:=game.segment_ghost.trace()
	for id: int in Game.PRACTICE_STOPS:
		await stage_finish(id,10.,0)
		await stage_finish(id,8.,1)
		await stage_finish(id,9.,0)
	var file:=ConfigFile.new()
	if not check(file.load(course_test_save)==OK and file.has_section_key("practice","ghosts"),"separate practice ghosts written on record improvement"):return
	var traces: Dictionary=file.get_value("practice","ghosts")
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	if not check(game.segment_ghost.trace()==original,"official trace preserved"):return
	for id: int in Game.PRACTICE_STOPS:
		for mode: String in ["clean","fastest"]:
			var duration:=900 if mode=="clean" else 800
			var trace: Dictionary=traces[id][mode]
			if not check(trace.time_cs==duration and roundi(trace.samples[-1].w*100.)==duration and trace.splits.has(id+3),"trace clock and common landing"): return
			game.show_intro()
			game.web_command(["practice",id,mode])
			await frames(7)
			if not check(game.practice_ghost.delta_text.is_empty(),"spawning is not a split"):return
			game.elapsed=duration*.005
			await frames(2)
			if not check(game.segment_ghost.visible,"selected personal trace plays in section "+str(id)):return
			game.on_landing(id+3,0.)
			game.update_hud()
			if not check(game.native_label.text.contains("慢") and game.native_label.text.contains("零跌" if mode=="clean" else "最快"),"first-arrival delta by selected route"):return
			game.toggle_pause()
			game.web_command(["segment_ghost",false])
			if not check(not game.segment_ghost.visible,"disable playback"):return
			game.web_command(["segment_ghost",true])
	if not check(game.segment_ghost.trace()==original,"playing sections cannot replace official reference"):return
	var runner:=game.practice_ghost
	traces[6].clean.time_cs=901
	traces[12].fastest.samples[1]=Vector4(INF,0,0,.1)
	traces[18].clean.splits[20]=-2
	runner.load_records(traces,game.practice_times.records)
	if not check(not runner.records[6].has("clean") and not runner.records[12].has("fastest") and not runner.records[18].has("clean") and runner.records[6].has("fastest"),"invalid fields isolated per trace"):return
	# The sampled path must not draw a diagonal from the street to the retry point.
	runner.begin(6,Vector3.ZERO)
	runner.record(.5,Vector3.DOWN*9)
	runner.record(.5,Vector3.UP*5,true)
	runner.record(.6,Vector3.UP*6)
	game.segment_ghost.reset_run()
	game.segment_ghost.play_trace(runner.samples,.3,Vector3.ZERO,runner.breaks)
	if not check(not game.segment_ghost.visible and runner.breaks==PackedInt32Array([1]),"no streak across a street reset"):return
	game.segment_ghost.play_trace(runner.samples,.52,Vector3.ZERO,runner.breaks)
	if not check(game.segment_ghost.visible and game.segment_ghost.position.y>5.,"resume playback after the retry"):return
	runner.begin(6,Vector3.ZERO)
	for n in 1300: runner.record(n*.1,Vector3.ZERO)
	if not check(runner.samples.is_empty(),"bounded practice recording"):return
	runner.finish(6,131.,Vector3.ZERO,{"fastest":14000,"clean":0},{"fastest":13100,"clean":0})
	if not check(not runner.records.has(6),"a new record without a capture cannot show the old route"):return
	print("PASS three practice sections, fastest and clean playback, split deltas and invalid traces")
	quit(0)
