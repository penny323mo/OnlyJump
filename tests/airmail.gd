extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(12)
	var mail:=game.airmail
	if not check(mail!=null,"ascent has a paper plane chain"):return
	if not check(mail.count==0 and not mail.visible,"spawn isn't a jump"):return
	for target in range(1,7):
		game.face_target()
		if not await leap(target,Vector3.ZERO,false):return
		await frames(9)
		if not check(mail.count==target and mail.best==target,"one beat per higher landing"):return
		if target==2:
			if not check(not mail.visible,"no flyby on two jumps"):return
			# The deadline applies to takeoff, including the run-up, not landing.
			await frames(115)
			if not check(mail.remaining(game.elapsed)<.2,"second countdown is nearly spent"):return
		if target==3:
			if not check(mail.visible and not mail.planes[2].visible and game.film.moment.contains("紙飛機"),"three jumps launch the red and blue pair"):return
			var paused: Transform3D=mail.planes[0].global_transform
			var time:=game.elapsed
			game.interrupt_run()
			await frames(160)
			if not check(game.elapsed==time and mail.planes[0].global_transform==paused,"background freezes the formation"):return
			game.resume_run()
		if target==6:
			await frames(15)
			if not check(mail.visible and mail.planes[2].visible,"sixth landing adds the gold leader"):return
			game.toggle_pause()
			var pose: Transform3D=mail.planes[2].global_transform
			var source:=FileAccess.get_file_as_bytes(course_test_save)
			game.web_command(["film","highlight",.5,true])
			if not check(game.film.active and not mail.planes[2].is_visible_in_tree(),"highlight rewinds the formation"):return
			var replayed:=false
			for i in 330:
				if game.film.cursor>=game.film.duration():break
				game.film.advance(.05)
				if mail.planes[2].is_visible_in_tree():replayed=true
			game.web_command(["film_close"])
			if not check(replayed and mail.planes[2].global_transform.is_equal_approx(pose) and mail.best==6 and mail.count==6,"replay restores the live flyby without scoring"):return
			if not check(source==FileAccess.get_file_as_bytes(course_test_save),"replay leaves the checkpoint untouched"):return
			game.resume_run()
	await frames(152)
	if not check(mail.count==0 and mail.best==6 and not mail.visible,"waiting clears only current chain"):return
	game.toggle_pause()
	game.start_run(0,true)
	await frames(12)
	if not check(game.resumed_ascent and game.ledge==6 and mail.count==0 and mail.best==0,"cold resume keeps the checkpoint but no streak"):return
	game.face_target()
	if not await leap(7,Vector3.ZERO,false):return
	if not check(mail.count==1,"resumed ascent starts a fresh chain"):return
	game.start_run()
	await frames(10)
	if not check(mail.best==0 and mail.count==0 and not mail.visible,"fresh ascent resets medals"):return
	if not await leap(1,Vector3.ZERO,false):return
	await frames(18)
	game.web_command(["jump"])
	await frames(70)
	if not check(game.ledge==1 and mail.count==0 and mail.best==1,"same ledge cannot farm a chain"):return
	game.face_target()
	if not await leap(2,Vector3.ZERO,false):return
	await frames(18)
	game.player.equip("double")
	game.web_command(["jump"])
	await frames(13)
	if not check(mail.count==1 and mail.remaining(game.elapsed)<1.,"ordinary takeoff holds the countdown in flight"):return
	game.web_command(["jump"])
	await frames(2)
	if not check(game.player.stunt_time>0 and mail.count==0,"extra jump breaks the chain"):return
	game.start_run(0,false,Game.Challenge.PRECISION)
	await frames(10)
	if not await leap(2,Vector3.ZERO,false):return
	if not check(mail.count==0 and mail.best==0 and not mail.visible,"precision challenge keeps its own scoring"):return
	print("PASS paper plane chains, timed takeoff, gold formation, interruption, replay and challenge isolation")
	game.free()
	quit()
