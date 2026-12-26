extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var post:=game.dispatch
	for id in ["courier","dino","fish","bun","cone"]:
		game.show_intro()
		p.costumes.select(id)
		game.start_run()
		p.reset_at(Land.ROUTE[18]+Vector3.UP*.18)
		await frames(30)
		if not check(p.is_on_floor() and game.ledge==18,"real support at section start"):return
		if id=="dino": post.earned=post.FULL_SET
		post.jump(18,game.elapsed,p.position,true,true)
		if id=="fish": game.elapsed=post.finish_at+.15
		await frames(16)
		p.reset_at(Land.ROUTE[24]+Vector3.UP*.15)
		for i in 40:
			await frames(1)
			if game.phase=="won":break
		if not check(game.phase=="won" and game.ledge==24 and p.is_on_floor(),"summit contact"):return
		var at:=game.elapsed
		var foot:=p.global_transform
		var count:=p.jump_count
		var trace:Dictionary=game.film.recent.back()
		var last:Transform3D=trace.camera
		var save:=FileAccess.get_file_as_bytes(course_test_save)
		var arrival:String=post.arrival
		var expected:String={"gold":"Dance","late":"Wave","aboard":"ThumbsUp"}.get(arrival,"")
		await frames(6)
		if not check(not expected.is_empty() and p.animations.current_animation==expected,"victory gesture for "+id+" "+arrival):return
		if id!="courier" and not check(p.costumes.fabric.get_shader_parameter("portrait")==true,"do not freeze a blink on the summit"):return
		var camera:=game.camera.global_transform
		if not check(not camera.is_equal_approx(last) and last==trace.camera and trace.time==at,"keep the true landing in the film"):return
		for h:float in [.03,.6,1.18]:
			var point:=p.position+Vector3.UP*h
			var screen:=game.camera.unproject_position(point)/get_root().get_visible_rect().size
			if not check(game.camera.is_position_in_frustum(point) and screen.x>.07 and screen.x<.44 and screen.y>.05 and screen.y<.94,"clear summit pose "+str(screen)):return
		var angles:=[]
		for side in [false,true]:
			game.web_command(["film","summit",1.,side])
			if not check(game.film.active and game.film.photograph and game.film.duration()==0. and game.film.caption()==game.summit_times.clock(roundi(at*100.)),"print current run, not best or stop ten"):return
			var focus:=game.camera.unproject_position(p.position+Vector3.UP*.62)/get_root().get_visible_rect().size
			if not check(focus.distance_to(Vector2(.5,.5))<.002,"centre face in square "+id):return
			angles.append(game.camera.global_transform)
			await frames(4)
		if not check(angles[0].origin.distance_to(angles[1].origin)>1.,"two physical camera angles"):return
		game.web_command(["film_close"])
		if not check(camera.is_equal_approx(game.camera.global_transform) and trace.camera==last,"restore picture without editing finish"):return
		game.web_command(["film","finish",1.,true])
		if not check(game.film.active,"can replay the actual finish"):return
		if id!="courier" and not check(not p.costumes.fabric.get_shader_parameter("portrait"),"real replay lighting"):return
		await frames(9)
		if not check(not camera.is_equal_approx(game.camera.global_transform),"replay owns the lens"):return
		game.web_command(["film_close"])
		await frames(3)
		if not check(camera.is_equal_approx(game.camera.global_transform),"restore the portrait after replay"):return
		if id!="courier" and not check(p.costumes.fabric.get_shader_parameter("portrait")==true,"restore the portrait expression"):return
		await frames(225)
		if not check(p.animations.current_animation=="Idle","settle after one gesture"):return
		if not check(p.global_transform==foot and game.elapsed==at and p.jump_count==count and game.film.recent.back().camera==last,"do not move feet or write a second finish"):return
		if not check(game.resume_point.is_empty() and save==FileAccess.get_file_as_bytes(course_test_save),"presentation cannot change records"):return
		game.start_run()
		await frames(15)
		if not check(game.phase=="playing" and p.pose=="Idle" and game.ledge==0 and not camera.is_equal_approx(game.camera.global_transform),"normal camera and pose on retry"):return
		if id!="courier" and not check(not p.costumes.fabric.get_shader_parameter("portrait"),"blink again on restart"):return
	game.practice_unlocks|=1<<6
	game.start_run(6)
	await frames(12)
	p.reset_at(Land.ROUTE[12]+Vector3.UP*.48)
	await frames(30)
	if not check(game.phase=="won" and game.ledge==12 and p.pose not in ["Dance","Wave","ThumbsUp"],"no summit pose on an earlier section"):return
	game.web_command(["film","summit",1.,false])
	if not check(not game.film.active,"no summit print before summit"):return
	print("PASS summit portraits, five outfits, finish replay, records and retry")
	quit()
