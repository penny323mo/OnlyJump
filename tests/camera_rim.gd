extends "res://tests/low_footholds.gd"

# The high brass edge can support a shoe while the body of the camera is
# still more than a full shoe away. These are two actual Web approaches.
const RAIL := [Vector3(-3.756283,6.852999,-19.43708),Vector3(-3.754431,6.852999,-19.43465)]

func on_rail(at: Vector3) -> void:
	game.start_run()
	game.player.reset_at(at+Vector3.UP*.01)
	game.player.grab.rng.seed=2
	await frames(65)

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var crown: Vector3=Land.ROUTE[10]
	for sample: Vector3 in RAIL:
		await on_rail(sample)
		if not check(game.ledge==10 and p.is_on_floor() and p.position.distance_to(sample)<.01,"folding rail approach"):return
		game.web_command(["align"])
		await frames(10)
		game.web_command(["stick",0.,-.55])
		game.web_command(["jump"])
		await frames(32)
		game.web_command(["stick",0.,0.])
		await frames(83)
		var local: Vector3=(p.position-crown).rotated(Vector3.UP,deg_to_rad(-30.))
		print("front contact ",local," high ",p.position.y," photo ",not game.film.postcard.is_empty()," step ",game.climb_step(11))
		if not check(p.is_on_floor() and p.position.y>8.08 and local.z>1.03,"real high lens edge"):return
		if not check(game.film.postcard.is_empty() and game.dispatch.event.get("kind")!="camera","the high front rim is not the camera body"):return
		if not check(game.climb_step(11)==crown and game.native_label.text.contains("相機頂"),"from the rim aim at the camera, not the skateboard"):return
		var before:=game.elapsed
		await stand_jump(1.)
		if not check(p.is_on_floor() and game.ledge==10 and p.position.y>8.14 and game.climb_step(11)==Vector3.INF,"step onto actual camera body"):return
		if not check(not game.film.postcard.is_empty() and game.film.postcard.time>before and game.native_label.text.contains("滑板"),"photograph the second jump and show the next board"):return
	print("PASS high brass rim, second jump photograph and route")
	for sample: Vector3 in RAIL:
		await on_rail(sample)
		if not check(game.native_label.text.contains("半空放手"),"short push guidance before the first jump"):return
		game.web_command(["align"])
		game.web_command(["stick",0.,-.55])
		game.web_command(["jump"])
		await frames(20)
		game.web_command(["stick",0.,0.])
		await frames(69)
		if not check(p.is_on_floor() and game.ledge==10 and game.climb_step(11)==crown and game.film.postcard.is_empty(),"release in flight to stop on the lens"):return
		await stand_jump(1.)
		if not check(game.native_label.text.contains("滑板") and not game.film.postcard.is_empty(),"a second jump after a short push"):return
		if not await leap(11,Vector3.ZERO,false):return
	print("PASS short stick release, lens and camera to board")
	# The shutter plate used to stop a stride in the middle of the top.
	# Use the same requested speed on both sides and leave the real edge.
	for side: float in [-.32,-.16]:
		for ticks: int in [12,15,18]:
			await settle(10,Vector3(side,.38,.42),30.)
			await frames(14)
			var rest:=p.position
			await frames(15)
			if not check(p.is_on_floor() and p.position.distance_to(rest)<.01,"planted camera stance"):return
			game.web_command(["align"])
			await frames(5)
			game.web_command(["sprint",true])
			game.web_command(["stick",0.,-5.60/p.RUN_SPEED])
			for step in ticks:
				var prev:=p.position
				var grounded:=p.is_on_floor()
				await frames(1)
				var run:=(p.position-prev).slide(Vector3.UP).length()
				if not check(run<=p.RUN_SPEED/60.+.01,"no sideways boost over trim"):return
				if grounded and step>=4 and not check(run>.002,"the top plate cannot stop a stride"):return
			var foot:=p.position
			game.web_command(["jump"])
			await frames(1)
			if not check(p.jump_count==1 and absf(p.position.y-foot.y-.10444)<.004,"normal camera takeoff"):return
			game.web_command(["sprint",false])
			for i in 83:
				await frames(1)
				if i>4 and (p.is_on_floor() or p.position.y<7.1 or p.grab.active):break
			game.web_command(["stick",0.,0.])
			await frames(25)
			if not check(game.ledge==11 and p.is_on_floor() and game.falls==0,"land on deck after crossing the top plate"):return
	print("PASS six uninterrupted camera approaches with normal takeoff")
	game.free()
	quit()
