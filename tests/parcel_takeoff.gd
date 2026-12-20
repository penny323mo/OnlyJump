extends "res://tests/route.gd"

# The same paper ridge as the 16-tick landing on the main harbour route.
# This used to throw a planted boot almost 60 cm forward on a single tick.
func crossing(stride: int) -> bool:
	game.start_run()
	var p:=game.player
	p.reset_at(Land.ROUTE[16]+Vector3(.016,.28,0.))
	p.grab.rng.seed=2
	await frames(28)
	if not check(game.ledge==16 and p.is_on_floor(),"stand on girder"):return false
	game.web_command(["align"])
	await frames(6)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-4.98/p.RUN_SPEED])
	await frames(16)
	game.web_command(["jump"])
	await frames(2)
	game.web_command(["sprint",false])
	for i in 90:
		if i>=4 and (p.is_on_floor() or p.grab.active):break
		await frames(1)
	game.web_command(["stick",0.,0.])
	await frames(81)
	if not check(game.ledge==17 and p.is_on_floor() and p.jump_count==1 and not p.grab.active,"arrive on paper ridge"):return false
	game.web_command(["align"])
	await frames(6)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-5.97/p.RUN_SPEED])
	var widest:=0.
	for i in stride:
		var before:=p.position
		await frames(1)
		widest=maxf(widest,(p.position-before).slide(Vector3.UP).length())
	var foot:=p.position
	game.web_command(["jump"])
	await frames(1)
	var movement:=p.position-foot
	widest=maxf(widest,movement.slide(Vector3.UP).length())
	print("carton stride ",stride," rise ",movement.y," max horizontal ",widest," launch ",foot)
	if not check(widest<=p.RUN_SPEED/60.+.01 and movement.y>.08 and p.jump_count==2,"no sideways ejection or downward first jump tick on carton"):return false
	await frames(1)
	game.web_command(["sprint",false])
	for i in 80:
		if game.ledge==18 or p.grab.active:break
		await frames(1)
	game.web_command(["stick",0.,0.])
	await frames(18)
	return check(game.ledge==18 and p.is_on_floor() and game.falls==0 and game.dispatch.ready_to_race and game.dispatch.finish_at<0.,"land on counter before starting the race")

func steady_stride(start: Vector3, degrees: float) -> bool:
	var p:=game.player
	game.web_command(["stick",0.,0.])
	game.web_command(["sprint",false])
	p.reset_at(Land.ROUTE[17]+start)
	await frames(23)
	if not check(p.is_on_floor() and game.ledge==17,"stationary paper tube start"):return false
	game.camera_yaw=deg_to_rad(degrees)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-.35])
	for i in 18:
		if not p.is_on_floor():break
		var before:=p.position
		await frames(1)
		var shift:=(p.position-before).slide(Vector3.UP).length()
		if not check(shift<=p.RUN_SPEED/60.+.01,"paper tube step from %s tick %d moved %.3f m"%[start,i,shift]):return false
	return true

func rim_contact(z: float, safe: bool) -> bool:
	var p:=game.player
	game.web_command(["stick",0.,0.])
	game.web_command(["sprint",false])
	p.reset_at(Land.ROUTE[17]+Vector3(.52,.7,z))
	await frames(5)
	var guide:=game.landing_guide
	guide.refresh(p,Vector2.ZERO,1./60.)
	var marked:=guide.visible and guide.predicted_ledge==17
	await frames(40)
	var stood:=game.ledge==17 and p.is_on_floor()
	return check(safe==marked and safe==stood,"toe and landing guide agree at z=%s"%z)

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(8)
	# Reopen safe legacy ridge positions. The cardboard slopes remain physical.
	for x: float in [-1.32,0.,1.32]:
		for z: float in [-.08,0.,.08]:
			var at:=Land.ROUTE[17]+Vector3(x,.001,z)
			var point:={"version":1,"ledge":17,"foot":at,"aim":Vector2.UP,"yaw":0.,"pitch":.4,
				"reach":5.75,"alternate":false,"elapsed":45.,"falls":0,"jumps":17,"checkpoint":12,
				"picked":PackedStringArray(),"ability":"","seconds":0.,"charges":0}
			if not check(game.valid_bookmark(point),"legacy paper ridge "+str(at)):return
			game.resume_point=point
			game.start_run(0,true)
			await frames(25)
			if not check(game.resumed_ascent and game.ledge==17 and game.player.is_on_floor() and game.player.position.distance_to(at)<.075,"restore legacy paper ridge"):return
		for z: float in [-.76,.76]:
			var ray:=game.player.ground_at(Land.ROUTE[17]+Vector3(x,0.,z),.78)
			var y:=Land.ROUTE[17].y-.68*absf(z)/1.15
			if not check(not ray.is_empty() and ray.collider.get_meta("ledge",-1)==17 and absf(ray.position.y-y)<.003 and signf(z)*ray.normal.z>.45,"retain paper slope on both sides"):return
	print("PASS carton ridge bookmarks and two sloping surfaces")
	for stride in [14,15]:
		if not await crossing(stride):return
	print("PASS paper ridge takeoff, bounded stride and counter landing")
	for sample in [[Vector3(-.92,.06,-.27),90.],[Vector3(-1.30,.06,.5),44.],[Vector3(-1.30,.06,-.82),90.]]:
		if not await steady_stride(sample[0],sample[1]):return
	for side: float in [-1.,1.]:
		for z: float in [1.36,1.37,1.39,1.41,1.43]:
			if not await rim_contact(z*side,z<=1.37):return
	print("PASS consistent paper tube strides, supported toes and clear side misses")
	game.free()
	quit()
