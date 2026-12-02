extends "res://tests/route.gd"

func put_on(id: int) -> void:
	game.player.reset_at(game.practice_spawn(id))
	await frames(12)

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.web_command(["practice",6])
	if not check(game.phase=="intro" and game.practice_unlocks==0,"fresh save has no practice starts"): return

	game.start_run()
	await put_on(6)
	if not check(game.ledge==6 and game.practice_unlocks==(1<<6),"formal landing unlocks the cassette practice"): return
	for target in [7,8,9]:
		if not await leap(target,Vector3.ZERO,false): return
	if not check(game.segment_ghost.complete and game.segment_ghost.trace().is_empty(),
		"landings between cassette and keyboard record a trace for this ascent"): return
	await put_on(24)
	if not check(game.phase=="won" and game.segment_ghost.best_ascent_cs>0,"a completed ascent saves the trace"): return
	var official_record: Dictionary = game.summit_times.best.duplicate(true)
	var official_height := game.best
	var original_trace: Dictionary = game.segment_ghost.trace()
	var lift := game.art.branches.lift
	lift.advance(0.)
	if not check(lift.step_ready and lift.step_nosing.emission_enabled,"flat board at the near dock lights up"): return
	lift.advance(lift.PERIOD*.25)
	if not check(not lift.step_ready and not lift.step_nosing.emission_enabled,"moving folded step goes dark"): return
	lift.advance(lift.PERIOD*.5)
	if not check(lift.step_ready and lift.step_nosing.emission_enabled,"flat board at the far dock lights up"): return

	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	if not check(game.practice_unlocks==(1<<6) and game.segment_ghost.trace()==original_trace,
		"reload restores the exact checkpoint unlock and trace"): return
	game.web_command(["practice",6])
	await frames(10)
	if not check(game.practice_start==6 and game.practice_goal==12 and game.player.is_on_floor(),
		"practice begins on a real cassette foothold"): return
	for tick in 240:
		await frames(1)
		if game.segment_ghost.visible: break
	if not check(game.segment_ghost.visible and not game.segment_ghost.cast_shadow and game.segment_ghost.get_child_count()==0,
		"ghost follows the earlier route with no shadow or collider"): return
	var view := game.segment_ghost.position
	game.toggle_pause()
	await frames(12)
	if not check(game.segment_ghost.position.is_equal_approx(view),"pause freezes the ghost"): return
	game.web_command(["segment_ghost",false])
	if not check(not game.segment_ghost.visible and game.segment_ghost.trace()==original_trace,"ghost is optional"): return
	game.web_command(["restart"])
	await frames(10)
	if not check(game.practice_start==6 and game.ledge==6 and game.elapsed<.25,"retry starts the same segment"): return
	game.player.position.y=-9.2
	await frames(3)
	if not check(game.ledge==6 and game.falls==1,"street fall returns to the practice start"): return
	game.elapsed=18.25
	await put_on(12)
	if not check(game.phase=="won" and game.practice_unlocks==(1<<6) and game.best==official_height
		and game.summit_times.best==official_record and game.segment_ghost.trace()==original_trace,
		"practice ends at the next hold and keeps official progression intact"): return
	var first_fastest := roundi(game.elapsed*100.)
	if not check(game.practice_times.records[6]=={"fastest":first_fastest,"clean":0},
		"a run with a fall sets only the fastest time"): return
	game.web_command(["restart"])
	await frames(10)
	var fastest_line := "最快 "+game.summit_times.clock(first_fastest)
	if not check(game.native_label.text.contains(fastest_line),"a retry shows the current section target"): return
	game.elapsed=21.50
	await put_on(12)
	var first_clean := roundi(game.elapsed*100.)
	if not check(game.practice_times.records[6]=={"fastest":first_fastest,"clean":first_clean}
		and game.practice_times.finish_summary.begins_with("新零跌紀錄"),"a slower clean run raises its own record"): return
	var saved_times := game.practice_times.records.duplicate(true)
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	if not check(game.practice_times.records==saved_times and game.summit_times.best==official_record,
		"both section times survive a new session with the official ascent intact"): return

	game.web_command(["menu"])
	game.web_command(["start"])
	await put_on(12)
	await put_on(18)
	game.web_command(["menu"])
	game.web_command(["practice",12])
	await frames(12)
	if not check(game.practice_start==12 and game.player.is_on_floor() and game.ledge==12,"car practice spawns on its deck"): return
	game.elapsed=25.
	await put_on(18)
	if not check(game.practice_times.records[6]==saved_times[6] and game.practice_times.records[12].clean>0,
		"a different section maintains its own times"): return
	game.web_command(["menu"])
	game.web_command(["practice",18])
	await frames(12)
	if not check(game.practice_start==18 and game.player.is_on_floor() and game.ledge==18,"counter practice spawns on its deck"): return
	print("PASS course cues, persistent practice unlocks, safe retries and optional personal ghost")
	print("PASS independent fastest and clean practice records survive reopening")
	game.free()
	DirAccess.remove_absolute(course_test_save)
	quit()
