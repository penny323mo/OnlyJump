extends "res://tests/route.gd"

func settle(id: int, local: Vector3, yaw: float) -> void:
	game.start_run()
	game.player.grab.rng.seed=2
	game.player.reset_at(Land.ROUTE[id]+local.rotated(Vector3.UP,deg_to_rad(yaw)))
	await frames(24)

func stand_jump(amount: float) -> void:
	game.web_command(["align"])
	game.web_command(["stick",0.,-amount])
	game.web_command(["jump"])
	for i in 95:
		await frames(1)
		if i>4 and game.player.is_on_floor(): break
	game.web_command(["stick",0.,0.])
	# The first collision with the curved rim can precede a short slide.
	# Require a stable footing instead of sampling that initial contact.
	var stable:=0
	for i in 45:
		await frames(1)
		stable=stable+1 if game.player.is_on_floor() and game.player.velocity.is_zero_approx() else 0
		if stable>=6:break
	check(stable>=6,"settled on a real supporting surface")

func stereo_view() -> bool:
	game.camera_reach=5.15
	game.camera_pitch=deg_to_rad(34.)
	game.camera_yaw=deg_to_rad(-49.)
	game.game_camera(1./60.,true)
	await frames(8)
	var view:=game.camera.global_basis
	var space:=game.get_world_3d().direct_space_state
	for x: float in [-.22,0.,.22]:
		for y: float in [.10,.19,.65,1.12]:
			var target:=game.player.position+view.x*x+Vector3.UP*y
			var ray:=PhysicsRayQueryParameters3D.create(game.camera.position,target)
			ray.exclude=[game.player.get_rid()]
			if not check(game.camera.is_position_in_frustum(target) and space.intersect_ray(ray).is_empty(),
					"manual view past stereo includes both boots "+str(Vector2(x,y))):return false
	var heading:=Vector2(view.z.x,view.z.z).normalized()
	return check(heading.dot(Vector2(sin(deg_to_rad(-49.)),cos(deg_to_rad(-49.))))>.9999 and
			is_equal_approx(game.camera_reach,5.15),"manual bearing and requested zoom survive the obstruction")

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	for side: float in [-.4,0.,.42]:
		await settle(10,Vector3(side,-1.32,1.24),30.)
		if not check(game.ledge==10 and p.is_on_floor() and p.position.y<7.,"real camera lower shelf"):return
		if not check(game.native_label.text.contains("鏡頭頂") and not game.native_label.text.contains("滑板"),"first direct the runner onto the lens"):return
		var low:=p.position
		game.show_route_ring=true
		game.update_hud()
		if not check(game.landing_ring.visible and game.landing_ring.position.distance_to(Land.ROUTE[10])<1.,"optional ring and recovery agree"):return
		game.show_route_ring=false
		await stand_jump(.55)
		if not check(p.is_on_floor() and game.ledge==10 and p.position.y>low.y+.8 and not game.airmail.count,"move up on lens without gaining a new station"):return
		if not check(game.native_label.text.contains("推盡向前跳上相機頂"),"a second full-stick jump clears the rim, walking does not"):return
		var rim:=p.position.y
		await stand_jump(1.)
		print("camera x=",side," shelf, rim and body heights ",low.y," ",rim," ",p.position.y)
		if not check(p.is_on_floor() and game.ledge==10 and p.position.y>8.14 and game.native_label.text.contains("滑板"),"regular skateboard target returns on top"):return
		if not await leap(11,Vector3.ZERO,false):return
	# A wait on the ridged front rail may settle a fraction of a millimetre
	# lower than a quick tap. Both should clear the metal ring on the first hop.
	for side: float in [-.4,0.,.42]:
		for delay: int in [36,60]:
			await settle(10,Vector3(side,-1.32,1.24),30.)
			await frames(delay)
			var low:=p.position
			await stand_jump(.55)
			if not check(p.is_on_floor() and game.ledge==10 and p.position.y>low.y+.8 and game.climb_step(11)==Land.ROUTE[10],"delayed first hop onto lens x=%s wait=%d"%[side,delay]):return
			await stand_jump(1.)
			if not check(p.is_on_floor() and game.ledge==10 and p.position.y>8.14 and game.climb_step(11)==Vector3.INF,"delayed second hop onto camera body"):return
			print("delayed shelf x=",side," wait=",delay," cleared ",p.position.y)
	for c in [[7,Vector3(0,-.74,-1.66),-85.,"音響頂"],[12,Vector3(0,-.30,-1.63),28.,"車頂"],[17,Vector3(0,-.4,.99),0.,"紙盒頂"],[23,Vector3(0,-.68,.81),-30.,"梯頂"]]:
		await settle(c[0],c[1],c[2])
		if not check(game.ledge==c[0] and p.is_on_floor() and game.native_label.text.contains(c[3]),"real low contact "+c[3]):return
		if c[0]==7:
			if not await stereo_view():return
			var left: float=game.dispatch.beat_end-game.elapsed
			if not check(left>0. and game.native_label.text.contains("音響頂") and game.native_label.text.contains("接拍") and game.native_label.text.contains("秒"),"stereo ascent and live beat deadline must coexist"):return
			game.toggle_pause()
			await frames(8)
			if not check(game.flight_cue(true).is_empty() and is_equal_approx(left,game.dispatch.beat_end-game.elapsed),"no hidden time cost in pause"):return
			game.toggle_pause()
		var low:=p.position.y
		if c[0]==17:
			game.web_command(["align"])
			game.web_command(["stick",0.,-.5])
			for i in 42:
				await frames(1)
				if p.position.y>low+.37:break
			game.web_command(["stick",0.,0.])
			await frames(12)
		else: await stand_jump(.45)
		print(c[3]," ",low," -> ",p.position.y)
		if not check(game.ledge==c[0] and p.is_on_floor() and p.position.y>low+.15,"can ascend on "+c[3]):return
	await settle(10,Vector3(.42,-1.32,1.19),30.)
	game.web_command(["pause"])
	game.web_command(["rescue_hints",false])
	game.web_command(["pause"])
	await frames(8)
	if not check(not game.native_label.text.contains("鏡頭頂") and game.native_label.text.contains("滑板"),"honour rescue preference"):return
	game.web_command(["pause"])
	game.web_command(["rescue_hints",true])
	var before:=p.position
	if not check(not game.resume_point.is_empty() and game.resume_point.ledge==10,"real shelf bookmark"):return
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	await frames(7)
	game.web_command(["continue_ascent"])
	await frames(10)
	if not check(game.resumed_ascent and game.ledge==10 and game.player.position.distance_to(before)<.07 and game.native_label.text.contains("鏡頭頂"),"recover camera shelf on cold reopen"):return
	print("PASS camera shelf to lens to skateboard, radio, car, parcel, ladder and safe reopen")
	game.free()
	quit()
