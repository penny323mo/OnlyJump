extends "res://tests/route.gd"

func part_on(bone:String)->MeshInstance3D:
	for mount:BoneAttachment3D in game.player.costumes.mounts:
		if mount.bone_name==bone:return mount.get_child(0).get_child(0)
	return null

# The hidden reference sole is still useful to the stance solver. Test the
# actual visible tread independently, including the claws on the dinosaur.
func check_fit(id:String)->bool:
	var p:=game.player
	var shoulder:=Vector3.BACK.rotated(Vector3.UP,deg_to_rad(70))*.56
	for sample in [[0,Vector3.ZERO],[17,Vector3.BACK*.70],[15,shoulder]]:
		game.start_run()
		p.reset_at(game.art.stop_position(sample[0])+sample[1]+Vector3.UP*.12)
		await frames(45)
		if not check(game.ledge==sample[0] and p.is_on_floor(),"actual contact at "+str(sample[0])):return false
		for side:String in ["L","R"]:
			var shoe:=part_on("Foot."+side)
			if not check(shoe!=null and shoe.is_visible_in_tree(),"real "+id+" shoe"):return false
			var bottom:=shoe.get_aabb().position.y
			var samples:={}
			for v:Vector3 in shoe.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y>bottom+.004:continue
				var bin:=v.snapped(Vector3(.02,.01,.02))
				if samples.has(bin):continue
				var point:=shoe.to_global(v)
				var hit:=p.ground_at(point+Vector3.UP*.08,.24)
				if hit.get("collider")==p.stance.support:samples[bin]=point.y-hit.position.y
			if not check(samples.size()>=4,"sample distributed tread"):return false
			var low:float=samples.values().min()
			var high:float=samples.values().max()
			print("RIG ",id," ",sample[0]," ",side," visible tread ",low," ",high)
			if not check(low>-.015 and high<.015,"sole and contact plane within 15 mm"):return false
	return true

func check_grip(id:String)->bool:
	const B=Land.Branches
	var p:=game.player
	game.start_run()
	p.reset_at(game.art.stop_position(B.SHEET)+Vector3.LEFT*1.12)
	p.grab.rng.seed=1
	await frames(8)
	game.web_command(["stick",.15,0.])
	await frames(4)
	game.web_command(["stick",0.,0.])
	await frames(14)
	game.web_command(["jump"])
	for i in 90:
		await frames(1)
		if p.grab.active:break
	await frames(2)
	if not check(p.grab.active and p.costumes.extension>0. and p.costumes.extension<1.,"settle arms into the hold"):return false
	await frames(14)
	if not check(p.grab.active and p.costumes.extension==1.,"grip uses full reach"):return false
	for i in 2:
		var hand:=part_on("Palm2."+["L","R"][i])
		if not check(hand.global_position.distance_to(p.grab.hands[i])<.08,"actual hand on rim "+id):return false
	for i in 60:
		await frames(1)
		if not p.grab.active:break
	if not check(p.costumes.extension>0. and p.costumes.extension<1.,"smooth recovery from the hold"):return false
	await frames(16)
	if not check(p.is_on_floor() and p.grounded_ledge==B.BOARD and p.costumes.extension==0.,"release grip onto board"):return false
	game.toggle_pause()
	game.web_command(["film","recent",1.,false])
	var seen:=false
	for tick in 180:
		await frames(1)
		seen=seen or p.costumes.extension==1.
	game.web_command(["film_close"])
	return check(seen and p.costumes.extension==0. and p.is_on_floor(),"grip replay restores reach "+id)

func run()->void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	for id in ["bun","fish","cone","dino"]:
		game.show_intro()
		game.web_command(["character",id])
		if not await check_fit(id):return
		if not await check_grip(id):return
	print("PASS visible tread on roofs and slopes, grasp, pull-up and replay release")
	quit()
