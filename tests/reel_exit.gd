extends "res://tests/route.gd"

const YAW:=70.

func place(x: float) -> void:
	game.start_run()
	game.player.grab.rng.seed=2
	game.player.reset_at(Land.ROUTE[15]+Vector3(x,.36,0).rotated(Vector3.UP,deg_to_rad(YAW)))
	await frames(30)

func approach(x: float, steps: int) -> bool:
	await place(x)
	var p:=game.player
	if not check(p.is_on_floor() and game.ledge==15 and p.velocity.is_zero_approx(),"steady approach on reel"):return false
	var gap:=Land.ROUTE[16]-p.position
	var air:=(p.JUMP_SPEED+sqrt(p.JUMP_SPEED**2-2.*p.GRAVITY*gap.y))/p.GRAVITY
	var speed:=p.GROUND_ACCEL*(air+.215)
	speed-=sqrt(speed*speed-2.*p.GROUND_ACCEL*gap.slide(Vector3.UP).length())
	game.web_command(["align"])
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-speed/p.RUN_SPEED])
	await frames(steps)
	game.web_command(["jump"])
	for i in 99:
		await frames(1)
		if game.ledge!=15 or p.grab.active:break
	game.web_command(["stick",0.,0.])
	game.web_command(["sprint",false])
	await frames(24)
	return game.ledge==16 and p.is_on_floor() and p.jump_count==1 and game.falls==0

func web_approach(steps: int) -> bool:
	# Off-axis landing recorded twice on Web. The outside of the boot
	# meets the curved rim before the centre is over it.
	game.start_run()
	var p:=game.player
	p.grab.rng.seed=2
	p.reset_at(Vector3(10.633622,12.798624,-18.713438)+Vector3.UP*.18)
	await frames(30)
	game.web_command(["align"])
	await frames(6)
	if not check(p.is_on_floor() and game.ledge==15,"recorded reel landing"):return false
	var exit:=Vector3.LEFT.rotated(Vector3.UP,deg_to_rad(YAW))
	var sideways:=Vector3.FORWARD.rotated(Vector3.UP,deg_to_rad(YAW))
	for dir: Vector3 in [exit,-exit,sideways,-sideways]:
		if not check(p.reel_step(Vector2(dir.x,dir.z)*5.60,1./60.,false)==0.,"no early or sideways lift"):return false
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-5.60/p.RUN_SPEED])
	await frames(steps)
	game.web_command(["jump"])
	await frames(2)
	game.web_command(["sprint",false])
	for i in 80:
		if p.is_on_floor() or p.grab.active:break
		await frames(1)
	game.web_command(["stick",0.,0.])
	await frames(12)
	return game.ledge==16 and p.is_on_floor() and p.jump_count==1 and game.falls==0

func run_from_side(pos: Vector3, steps: int) -> bool:
	# A light touch on two recorded landings used to send the boot over
	# half a metre along the axle in one frame, even against the stick.
	game.start_run()
	var p:=game.player
	p.reset_at(pos+Vector3.UP*.18)
	await frames(30)
	game.web_command(["align"])
	await frames(6)
	if not check(p.is_on_floor() and game.ledge==15,"side start on the tread"):return false
	var forward:=Vector3.FORWARD.rotated(Vector3.UP,game.camera_yaw)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-4.98/p.RUN_SPEED])
	for i in steps:
		var last:=p.position
		await frames(1)
		var shift:=(p.position-last).slide(Vector3.UP)
		var limit:=minf(4.98,p.GROUND_ACCEL*(i+1)/60.)/60.+.02
		if not check(shift.length()<=limit and shift.dot(forward)>=-.01,
				"stride "+str(i+1)+" at "+str(pos)+" displaced "+str(shift)+" limit "+str(limit)):return false
	game.web_command(["jump"])
	await frames(2)
	game.web_command(["sprint",false])
	for i in 80:
		if p.is_on_floor() or p.grab.active:break
		await frames(1)
	game.web_command(["stick",0.,0.])
	await frames(12)
	return game.ledge==16 and p.is_on_floor() and p.jump_count==1 and game.falls==0

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	for pos: Vector3 in [Vector3(10.41592,12.79519,-18.25558),Vector3(10.754,12.795,-19.194)]:
		var hits:=0
		var middle:=false
		for steps in range(14,17):
			if await run_from_side(pos,steps):
				hits+=1
				if steps==15:middle=true
		print("Side start ",pos," to beam ",hits,"/3")
		if not check(middle and hits>=2,"side start keeps adjacent takeoffs reachable"):return
	for pos: Vector3 in [Vector3(10.633622,12.798624,-18.713438),Vector3(10.62824,12.7972,-18.76769),
			Vector3(10.43904,12.7968,-18.26711),Vector3(11.28,12.8,-18.4),Vector3(10.65,12.8,-18.56)]:
		game.start_run()
		var p:=game.player
		p.reset_at(pos+Vector3.UP*.18)
		for i in 40:
			await frames(1)
			if game.ledge==15 and p.is_on_floor():break
		if not check(game.ledge==15 and p.is_on_floor(),"land without stick input"):return
		var start:=p.position
		for i in 60:
			await frames(1)
			if not check(p.is_on_floor() and (p.position-start).slide(Vector3.UP).length()<.01,"fixed reel does not slide a standing boot"):return
		game.web_command(["jump"])
		await frames(2)
		if not check(p.velocity.y>5. and p.position.y>start.y+.15,"jump still releases idle feet"):return
	for x: float in [0.,-.17,-.32,-.46]:
		var window:=0
		var longest:=0
		var successful: Array[int]=[]
		for steps in range(10,21):
			if await approach(x,steps):
				window+=1
				successful.append(steps)
				longest=maxi(window,longest)
			else:window=0
		print("Reel at ",x," → beam in ",successful)
		if not check(longest>=3,"three consecutive timings from each start"):return
		if not check(longest==successful.size(),"no stalled step between adjacent successful timings"):return
		if x==0. and not check(successful.has(12) and successful.has(15),"early main-line and later takeoff"):return
	for steps in range(13,17):
		if not check(await web_approach(steps),"off-axis crossing at stride "+str(steps)):return
	for sample in [[.36,0.],[0.,0.],[-.72,0.],[-1.23,.16]]:
		var centre:=Land.ROUTE[15]+Vector3(sample[0],sample[1],0).rotated(Vector3.UP,deg_to_rad(YAW))
		var point:={"version":1,"ledge":15,"foot":centre,"aim":Vector2.UP,"yaw":0.,"pitch":.4,
			"reach":5.75,"alternate":false,"elapsed":43.,"falls":0,"jumps":15,"checkpoint":12,
			"picked":PackedStringArray(),"ability":"","seconds":0.,"charges":0}
		if not check(game.valid_bookmark(point),"same reel support at "+str(centre)):return
		game.resume_point=point
		game.start_run(0,true)
		await frames(30)
		if not check(game.ledge==15 and game.player.is_on_floor() and game.player.position.distance_to(centre)<.075,"resume onto same surface"):return
	print("PASS reel run-up windows, early and late takeoff, original crown and flange bookmarks")
	game.free()
	quit()
