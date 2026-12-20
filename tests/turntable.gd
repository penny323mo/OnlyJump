extends "res://tests/branches.gd"

func walk_on_and_off() -> bool:
	await start_on(0)
	var disc:=game.art.platter
	var player:=game.player
	var hub:=disc.global_position
	player.reset_at(hub+Vector3.RIGHT*1.75)
	await frames(10)
	var wood:=player.position
	await frames(30)
	if not check(game.ledge==8 and player.position.distance_to(wood)<.008,"wooden surround stands still"):return false
	game.web_command(["stick",-.70,0])
	for tick in 60:
		await frames(1)
		if not player.is_on_floor():return check(false,"walk onto the record without a jump")
		if player.position.distance_to(hub)<.92:break
	game.web_command(["stick",0,0])
	await frames(5)
	if not check(player.standing_platform==disc,"stationary thumb releases onto the rotating grooves"):return false
	var start:=player.position
	var foot:=disc.to_local(start)
	var yaw:=game.camera_yaw
	await frames(68)
	if not check(player.position.distance_to(start)>1. and disc.to_local(player.position).distance_to(foot)<.015,"vinyl carries the planted feet around the spindle"):return false
	if not check(is_equal_approx(game.camera_yaw,yaw),"riding the vinyl preserves manual camera heading"):return false
	game.toggle_pause()
	var stopped:=disc.global_transform
	start=player.position
	await frames(32)
	if not check(stopped.is_equal_approx(disc.global_transform) and start.is_equal_approx(player.position),"pause holds the record and rider together"):return false
	game.toggle_pause()
	for tick in 300:
		if (player.position-hub).normalized().dot(Vector3.RIGHT)>.985:break
		await frames(1)
	game.web_command(["stick",.72,0])
	for tick in 80:
		await frames(1)
		if not player.is_on_floor():return check(false,"walk down the bevel without falling")
		if player.position.x-hub.x>1.68:break
	game.web_command(["stick",0,0])
	await frames(4)
	wood=player.position
	await frames(48)
	return check(player.standing_platform==null and player.position.distance_to(wood)<.008 and game.ledge==8 and game.falls==0 and player.jump_count==0,"step back onto the cabinet and stop")

func takeoff(offset: Vector3) -> bool:
	await start_on(0)
	var disc:=game.art.platter
	var p:=game.player
	p.reset_at(disc.global_position+offset+Vector3.UP*disc.TOP)
	await frames(6)
	game.web_command(["align"])
	game.web_command(["sprint",true])
	game.web_command(["stick",0,-.90])
	await frames(11)
	var before:=p.velocity
	var radial:=p.position-disc.global_position
	var tangent:=Vector3.DOWN.cross(radial)*disc.SPEED
	game.landing_guide.refresh(p,game.world_move(),1./60.)
	if not check(game.landing_guide.visible and tangent.length()>.65,"running from the grooves shows a landing on the keyboard"):return false
	var mark:=game.landing_guide.position
	game.web_command(["jump"])
	await frames(1)
	var inherited:=Vector2(p.velocity.x-before.x,p.velocity.z-before.z)
	if not check(inherited.distance_to(Vector2(tangent.x,tangent.z))<.04,"jump inherits the tangent under the runner once"):return false
	if not await reach_floor(9):return false
	return check(mark.distance_to(p.position)<.10 and game.falls==0,"forecast matches the first key reached")

func cross_from_near_grooves() -> bool:
	var disc:=game.art.platter
	var p:=game.player
	var centre:=disc.global_position+Vector3.UP*disc.TOP
	var keys: Vector3=Land.ROUTE[9]
	for spot: Vector3 in [Vector3(-.6,.05,-.3),Vector3(-.6,.05,.3),Vector3(-.3,.05,.6)]:
		for ticks in [13,14,15]:
			game.start_run()
			await frames(8)
			p.reset_at(centre+spot.rotated(Vector3.UP,disc.SPEED*.1))
			await frames(12)
			if not check(game.ledge==8 and p.standing_platform==disc,"standing on moving grooves"):return false
			game.show_route_ring=true
			game.web_command(["align"])
			var target:=game.approach_point(9)
			var yaw:=game.camera_yaw
			await frames(6)
			game.update_hud()
			if not check(target.z>keys.z and target.z<=keys.z+.51 and target.x==keys.x,"white key reference accounts for record drift"):return false
			if not check(game.landing_ring.visible and game.landing_ring.position.slide(Vector3.UP).is_equal_approx(target.slide(Vector3.UP)),"ring on selected keys"):return false
			if not check(game.approach_point(Land.Branches.FAN)==game.art.stop_position(Land.Branches.FAN),"fan branch unaffected"):return false
			game.web_command(["sprint",true])
			game.web_command(["stick",0.,-4.82/p.RUN_SPEED])
			await frames(ticks)
			game.web_command(["jump"])
			await frames(2)
			if not check(game.camera_yaw==yaw and game.approach_point(9)==target,"no camera follow or target shift in flight"):return false
			game.web_command(["sprint",false])
			if not await reach_floor(9):return false
			if not check(game.falls==0 and p.jump_count==1 and game.art.stop_position(9)==keys,"land directly without changing the stage"):return false
	game.start_run()
	await frames(8)
	p.reset_at(centre+Vector3(-.93,.05,0))
	await frames(12)
	game.web_command(["align"])
	if not check(p.standing_platform==disc and game.approach_point(9)==keys,"keep the centre line with a boot over the bevel"):return false
	p.reset_at(disc.global_position+Vector3.RIGHT*1.75)
	await frames(12)
	game.web_command(["align"])
	if not check(game.approach_point(9)==keys and p.standing_platform==null,"stationary surround has no lead"):return false
	p.reset_at(centre)
	await frames(12)
	game.web_command(["align"])
	return check(game.approach_point(9)==keys,"starting over at the label retains centre aim")

func reconsider_fan() -> bool:
	var disc:=game.art.platter
	var p:=game.player
	var centre:=disc.global_position+Vector3.UP*disc.TOP
	game.start_run()
	await frames(8)
	p.reset_at(centre+Vector3(.60,.05,0))
	await frames(12)
	game.show_route_ring=true
	game.web_command(["align"])
	var keys: Vector3=Land.ROUTE[9]
	if not check(game.approach_point(9)==keys,"starting on the far side uses centre keys"):return false
	for near_side in [true,false,true]:
		game.web_command(["branch"])
		var fan_yaw:=game.camera_yaw
		if not check(game.alternate and game.bearing(game.to_target(Land.Branches.FAN))==0,"switch to the fan"):return false
		await frames(roundi(PI/disc.SPEED*60.))
		if not check(p.standing_platform==disc and game.camera_yaw==fan_yaw,"waiting for half a turn keeps the fan view"):return false
		game.web_command(["branch"])
		var target:=game.approach_point(9)
		var yaw:=game.camera_yaw
		game.web_command(["align"])
		if not check(not game.alternate and target==game.approach_point(9) and is_equal_approx(game.camera_yaw,yaw),"returning from fan aims from the current grooves"):return false
		if not check((target.z>keys.z)==near_side,"returning across the spindle changes the lead"):return false
		game.update_hud()
		if not check(game.landing_ring.visible and game.landing_ring.position.slide(Vector3.UP).is_equal_approx(target.slide(Vector3.UP)),"selected keys match the ring after changing route"):return false
	var takeoff_target:=game.approach_point(9)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-4.82/p.RUN_SPEED])
	await frames(14)
	game.web_command(["jump"])
	await frames(7)
	if not check(not p.is_on_floor(),"already airborne over the rim"):return false
	game.web_command(["branch"])
	game.web_command(["branch"])
	if not check(game.approach_point(9)==takeoff_target,"do not move the keys under an airborne runner"):return false
	game.web_command(["sprint",false])
	if not await reach_floor(9):return false
	return check(game.falls==0 and p.jump_count==1,"take the keys after reconsidering the fan")

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	if not await walk_on_and_off():return
	for offset: Vector3 in [Vector3(.50,0,-.85),Vector3(.50,0,.65)]:
		if not await takeoff(offset):return
	if not await cross_from_near_grooves():return
	if not await reconsider_fan():return
	await start_on(7)
	if not await leap(8):return
	if not check(game.player.ground_at(game.player.position,.16).get("collider")==game.art.platter,"incoming jump lands on the visible record"):return
	game.start_run()
	if not check(is_zero_approx(game.art.platter.rotation.y),"restart resets the record"):return
	print("PASS turntable walk-on, rotating ride, wooden surround, tangent jumps and landing marks")
	game.free()
	DirAccess.remove_absolute(course_test_save)
	quit()
