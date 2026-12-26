extends "res://tests/route.gd"

func leave_rim(id:String,delay:int,midair_pickup:=false)->bool:
	var p:=game.player
	game.start_run()
	p.reset_at(game.art.stop_position(16))
	await frames(8)
	game.web_command(["stick",0.,.64])
	for tick in 100:
		await frames(1)
		if not p.is_on_floor():break
	if not check(not p.is_on_floor() and game.ledge==16,"walk beyond the real rim"):return false
	await frames(delay)
	if midair_pickup:p.equip("double")
	game.web_command(["jump"])
	await frames(1)
	if midair_pickup:
		print("TRAIT ",id," midair pickup, charges left ",p.double_charges)
		return check(p.jump_count==1 and p.velocity.y>0. and p.double_charges==p.MAX_DOUBLE_CHARGES-1,
			"use equipped double jump outside ordinary grace "+id)
	var expected:=id=="dino" and delay==8
	print("TRAIT ",id," edge ",delay+1," ticks ",p.jump_count)
	return check(p.jump_count==int(expected) and (p.velocity.y>0.)==expected,"only the dinosaur can recover the late tap on foot")

func steer_flight(id:String,reverse:bool)->Vector3:
	var p:=game.player
	game.start_run()
	await frames(9)
	game.web_command(["stick",1.,0.])
	await frames(12)
	game.web_command(["jump"])
	await frames(3)
	game.web_command(["stick",-1. if reverse else 0.,0. if reverse else -1.])
	await frames(9)
	print("TRAIT ",id," steering ",reverse," ",p.velocity)
	return p.velocity

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var results:={}
	var apex:={}
	var air:={}
	for id in p.costumes.NAMES:
		game.show_intro()
		game.web_command(["character",id])
		if not check(p.costumes.key==id,"load "+id):return
		game.start_run()
		await frames(20)
		var grace:=p.grace
		if not check(p.is_on_floor(),"grounded start"):return
		var arc:=p.steer_in_air(Vector2(4,0),Vector2.UP,4.,.1,false)
		var stop:=p.steer_in_air(Vector2(4,0),Vector2.LEFT,4.,.1,false)
		p.equip("double")
		await frames(3)
		if not check(is_equal_approx(p.grace,p.COYOTE_TIME),"do not delay a second jump"):return
		if not check(is_equal_approx(p.steer_in_air(Vector2(4,0),Vector2.LEFT,4.,.1,false).x,2.82) and
			is_equal_approx(absf(p.steer_in_air(Vector2(4,0),Vector2.UP,4.,.1,false).y),.28/sqrt(2.)),
			"ordinary air control with a power "+id):return
		game.web_command(["stick",1.,0.])
		game.web_command(["sprint",true])
		await frames(6)
		if not check(is_equal_approx(p.velocity.length(),2.5),"ordinary powered start "+id):return
		game.start_run()
		await frames(20)
		# Across the roof, away from the automatic slowdown at its front lip.
		game.web_command(["stick",1.,0.])
		game.web_command(["sprint",true])
		await frames(6)
		var burst:=p.velocity.length()
		await frames(11)
		if not check(is_equal_approx(p.velocity.length(),p.RUN_SPEED),"shared running cap "+id):return
		game.web_command(["jump"])
		await frames(1)
		if not check(p.jump_count==1 and is_equal_approx(p.velocity.y,p.JUMP_SPEED-p.GRAVITY/120.),"same launch "+id):return
		results[id]=[burst,absf(arc.y),stop.x,grace]
		print("TRAIT ",id," start / turn / brake / grace ",results[id])
		await frames(23)
		if not check(absf(p.position.y-1.28)<.035 and absf(p.velocity.y)<.2,"matching apex "+id):return
		var pair:=[]
		for side in ["L","R"]:
			var index:=p.rig.find_bone("Palm2."+side)
			pair.append(p.model.to_local(p.rig.to_global(p.rig.get_bone_global_pose(index).origin)))
		for other in apex:
			var apart:float=pair[0].distance_to(apex[other][0])+pair[1].distance_to(apex[other][1])
			if not check(apart>.24,"distinguishable airborne gesture "+id+" versus "+other):return
		apex[id]=pair
		if not await leave_rim(id,8):return
		if not await leave_rim(id,8,true):return
		if id=="dino" and not await leave_rim(id,11):return
		air[id]=[await steer_flight(id,false),await steer_flight(id,true)]
		for mode in [Game.Challenge.WEEKLY,Game.Challenge.DRILL,Game.Challenge.PRECISION]:
			game.start_run(game.precision.START if mode==Game.Challenge.DRILL else 0,false,mode)
			if not check(game.challenge==mode and p.run_trait==p.Wardrobe.Trait.BALANCED,"challenge movement "+id):return
		game.start_run(0,false,Game.Challenge.PRECISION)
		await frames(18)
		if not check(is_equal_approx(p.grace,p.COYOTE_TIME) and p.steer_in_air(Vector2(4,0),Vector2.UP,4.,.1,false).is_equal_approx(Vector2(4,0).move_toward(Vector2.UP*4.,p.AIR_STEER*.1)),"equal challenge rules"):return
	var base:Array=results.courier
	if not check(is_equal_approx(base[0],2.5) and is_equal_approx(base[1],.28/sqrt(2.)) and is_equal_approx(base[2],2.82) and is_equal_approx(base[3],.12),"courier reference"):return
	for id in ["bun","fish","cone","dino"]:
		var sideways:float=air.courier[0].z-air[id][0].z
		var stop:float=air.courier[1].x-air[id][1].x
		if not check(sideways>.08 if id=="fish" else is_zero_approx(sideways),"stick steering "+id):return
		if not check(stop>.5 if id=="cone" else is_zero_approx(stop),"stick brake "+id):return
		var ability:=["bun","fish","cone","dino"].find(id)
		for i in 4:
			var gain:float=(results[id][i]-base[i])*(-1. if i==2 else 1.)
			if i!=ability:
				if not check(is_zero_approx(gain),"no stacked advantage "+id):return
			elif not check(gain>=[.49,.05,.4,.049][i] and gain<=[.75,.09,.55,.051][i],"different control trait "+id):return
	print("PASS five runner traits, launch, shared caps, double jump and challenge parity")
	quit()
