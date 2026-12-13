extends "res://tests/route.gd"

const B = Land.Branches

func check_grip(seed_value: int, pull: int) -> bool:
	game.start_run(18)
	game.camera_yaw=0.
	var p:=game.player
	p.reset_at(game.art.stop_position(B.SHEET)+Vector3.LEFT*1.12)
	p.grab.rng.seed=seed_value
	var before:=p.grab.rng.state
	await frames(8)
	game.web_command(["stick",.15,0])
	await frames(4)
	game.web_command(["stick",0,0])
	await frames(14)
	game.web_command(["jump"])
	for tick in 75:
		await frames(1)
		if p.grab.active: break
	if not check(p.grab.active and not p.grab.can_pull_up() and before==p.grab.rng.state,
		"practice offers a directional catch before climbing, independent of chance"): return false
	game.update_hud()
	if not check(game.native_label.text.contains("✋"),"hand prompt while in reach"): return false
	game.web_command(["jump"])
	game.toggle_pause()
	await frames(24)
	game.toggle_pause()
	if not check(p.grab.active and not p.grab.can_pull_up(),"pause freezes window and jump cannot bypass it"): return false
	game.web_command(["stick",pull,0])
	await frames(4)
	game.web_command(["stick",0,0])
	await frames(70)
	return check(game.ledge==(B.BOARD if pull==1 else B.SHEET) and not p.grab.active and p.jump_count==1,
		"pull in to rescue, release or push away to drop")

func blocked_practice() -> bool:
	game.start_run(18)
	var p:=game.player
	var dock: Vector3=Land.ROUTE[14]
	p.reset_at(dock+Vector3(0,-.65,1.62))
	var roof:=StaticBody3D.new()
	game.add_child(roof)
	game.art.solid(roof,dock+Vector3(0,1.18,1.36),Vector3(1.4,.2,1.15),"909090")
	await frames(2)
	p.grab.attempt=p.LedgeGrab.Attempt.JUMP
	if not check(not p.grab.try_catch(p,Vector2.UP,0,p.FOOT_RADIUS),"manual grip needs clear headroom"):return false
	roof.free()
	p.position=dock+Vector3(0,-.65,2.45)
	return check(not p.grab.try_catch(p,Vector2.UP,0,p.FOOT_RADIUS),"manual grip never extends reach")

func compare_falls(enabled: bool) -> int:
	game.set_hint("rescue_hints",enabled)
	var street:=0
	for offset: float in [-2.5,-.75,0.,.75,2.5]:
		game.start_run()
		game.ledge=16
		game.player.reset_at(game.art.stop_position(B.CARGO_NET)+Vector3(offset,1.5,0))
		var suggested:=false
		for frame in 150:
			await frames(1)
			suggested=suggested or game.rescue_message.contains("落點")
			if game.ledge==0 or game.player.is_on_floor(): break
		if game.ledge==0: street+=1
		if not check(suggested==(enabled and game.ledge==B.CARGO_NET),"hint only on a verified net landing"):return -1
	return street

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.practice_unlocks=1<<18
	if OS.get_cmdline_user_args()[0]=="grip_window":
		for pair in [[1,1],[2,1],[1,0],[1,-1]]:
			if not await check_grip(pair[0],pair[1]): return
		if not await blocked_practice():return
		game.start_run()
		if not check(not game.player.grab.manual,"official runs retain chance"): return
		print("PASS practice grip window, deterministic pull, timeout, pause and release")
	elif OS.get_cmdline_user_args()[0]=="rescue":
		game.start_run()
		game.set_hint("landing_guide",false)
		for id: int in [B.CARGO_NET,B.SHEET,B.TRACK,B.AWNING]:
			if id==B.SHEET:
				game.player.reset_at(game.art.stop_position(B.BOARD)+Vector3.UP*.8)
				await frames(8)
				if not check(not game.native_label.text.contains("落點"),"intact plank blocks the sheet"):return
				game.art.branches.land(B.BOARD)
				game.art.branches.advance(1.2,-1,Vector3.ZERO)
			game.ledge=23
			game.player.reset_at(game.art.stop_position(id)+Vector3.UP*1.65)
			await frames(8)
			game.update_hud()
			if not check(game.native_label.text.contains("落點") and game.native_label.text.contains(game.art.stop_name(id)) and not game.landing_guide.visible,"confirmed lower catch with marker off"):return
			await frames(26)
			if not check(game.ledge==id and game.native_label.text.contains("接返") and game.native_label.text.contains(game.art.stop_name(game.art.destination(id,false))),"return after actual landing"):return
			game.set_hint("rescue_hints",false)
			if not check(not game.native_label.text.contains("接返"),"rescue off immediately"):return
			game.set_hint("rescue_hints",true)
		game.player.reset_at(Vector3(40,9,40))
		await frames(8)
		if not check(not game.native_label.text.contains("落點"),"empty space has no suggested catch"):return
		var off:=await compare_falls(false)
		var on:=await compare_falls(true)
		if not check(off>0 and off<5 and on==off,"identical hands-off drops with either setting"):return
		print("Net offsets, no steering, street resets with hints off/on: %d/5, %d/5" % [off,on])
		print("PASS four forecast rescues, main route directions, no-hit and independent switch")
	else:
		game.start_run()
		var branches:=game.art.branches
		for source: int in B.FORKS:
			var id:=game.art.destination(source,true)
			var exit_name:=game.art.stop_name(game.art.destination(id,false))
			var preview:=branches.approach_hint(id,exit_name)
			if not check(preview.contains(exit_name) and preview.contains("·"),"each fork shows tradeoff and real exit "+str(id)):return
			if id in B.DROP_AFTER:
				if not check(preview.contains(str(B.DROP_AFTER[id])),"collapse preview uses actual limit"):return
				branches.land(id)
				branches.advance(.4,-1,Vector3.ZERO)
				if not check(branches.approach_hint(id,exit_name).contains("餘"),"loaded prop uses remaining time"):return
				branches.bodies[id].collision_layer=0
				if not check(branches.approach_hint(id,exit_name).contains("返位"),"spent prop asks to wait"):return
		if not check(B.FORKS.size()==13 and B.FORKS.get(1)==B.DISC and B.FORKS.get(12)==B.Arcade.TOASTER and not game.show_route_ring,"all forks with default ring hidden"):return
		print("PASS thirteen branch previews, exits, live collapse timing and unavailable surfaces")
	quit(0)
