extends "res://tests/branches.gd"

# Use the actual key on the moving fan and isolate the second-tap timing
# with a double-jump charge at the keys and the lower camera shelf.
func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var top: Vector3=Land.ROUTE[10]
	for source: String in ["fan","keys","shelf"]:
		await start_on(8)
		if source=="fan":
			if not await leap(B.FAN,Vector3.ZERO,false):return
			await frames(60)
			if not await approach_pickup("jet"):return
			if not check(p.jet_armed and game.ledge==B.FAN,"took the wind-up key from the moving fan"):return
		else:
			if source=="keys":p.reset_at(game.art.stop_position(9)+Vector3.UP*.48)
			else:p.reset_at(top+Vector3(0,-1.32,1.24).rotated(Vector3.UP,deg_to_rad(30.)))
			await frames(35 if source=="keys" else 28)
			p.equip("double")
		if not check(p.is_on_floor() and game.art.upper_face(10,p.position,11)!=Vector3.INF,"jump starts below camera top"):return
		var count:=p.jump_count
		var begin:=game.elapsed
		var extra:=0.
		var grabbed:=false
		for i in 300:
			var gap:=top-p.position
			game.stick=(Vector2(gap.x,gap.z)*.82-Vector2(p.velocity.x,p.velocity.z)*.175).limit_length(.95)
			if i==0 or (i==21 and source!="fan"):
				if i>0:extra=p.position.y
				game.web_command(["jump"])
			await frames(1)
			grabbed=grabbed or p.grab.active
			if i>25 and p.is_on_floor():break
		game.stick=Vector2.ZERO
		await frames(18)
		var card: Dictionary=game.film.postcard
		print("takeoff ",source," second tap height ",extra," landed ",p.position," photo ",not card.is_empty())
		if not check(game.ledge==10 and p.position.y>8.14 and not grabbed and p.is_on_floor(),"real landing on the camera"):return
		if source=="fan":
			if not check(p.jump_count-count==1 and not p.jet_armed and p.ability.is_empty(),"one real jet, fuel consumed"):return
		elif not check(p.jump_count-count==2 and extra>8.01 and p.double_charges==2,"one charge, second push above the top threshold"):return
		if not check(not card.is_empty() and game.airmail.count==0 and game.dispatch.earned==0,"air action keeps the photo without awarding combo or points"):return
		var peak:=0.
		for frame: Dictionary in game.film.recent:
			if frame.time>begin:peak=maxf(peak,frame.body.origin.y)
		if not check(is_equal_approx(card.body.origin.y,peak) and card.time>begin and card.time<game.elapsed,"highest real pose from this ascent"):return
	print("PASS camera photographs across a fan jet and two high double jumps")
	game.free()
	quit()
