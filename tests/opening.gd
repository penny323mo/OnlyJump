extends "res://tests/route.gd"

# Project the built meshes so rotations, feet, handles and speaker cones all
# count towards the daylight between jump targets. Recovery props can sit below.
func check_opening_spacing() -> bool:
	var pairs: Array[Vector2i]=[]
	for stage in range(8):
		pairs.append(Vector2i(stage,stage+1))
	pairs.append_array([Vector2i(0,Land.Branches.BED),Vector2i(4,Land.Branches.DRAWER),
		Vector2i(5,Land.Branches.DRAWER),Vector2i(6,Land.Branches.TAPE)])
	var hulls: Dictionary={}
	for body in game.art.get_children():
		if not body.has_meta("ledge"):continue
		var id:=int(body.get_meta("ledge"))
		if id>8 and id not in [Land.Branches.BED,Land.Branches.DRAWER,Land.Branches.TAPE]:continue
		var footprint:=PackedVector2Array()
		for mesh: MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
			for surface in mesh.mesh.get_surface_count():
				var vertices: PackedVector3Array=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
				for local in vertices:
					var point:=mesh.to_global(local)
					footprint.append(Vector2(point.x,point.z))
		if not check(not hulls.has(id),"one clearly identifiable opening object per stop"):return false
		hulls[id]=Geometry2D.convex_hull(footprint)
	for pair in pairs:
		var margin:=Geometry2D.offset_polygon(hulls[pair.x],.25)
		if not check(margin.size()==1 and Geometry2D.intersect_polygons(margin[0],hulls[pair.y]).is_empty(),
			"25 cm of open space between %s and %s" % [game.art.stop_name(pair.x),game.art.stop_name(pair.y)]):return false
	return true

func ordinary_jump(target: int, runup: int, angle: float, strength := 1.) -> bool:
	var player:=game.player
	var gap:=game.art.stop_position(target)-player.position
	var direction:=Vector2(gap.x,gap.z).normalized().rotated(game.camera_yaw+deg_to_rad(angle))
	game.web_command(["stick",direction.x*strength,direction.y*strength])
	await frames(runup)
	game.web_command(["jump"])
	var airborne:=false
	for tick in 90:
		await frames(1)
		if player.grab.active or game.falls>0:break
		if not player.is_on_floor():airborne=true
		elif airborne:break
	game.web_command(["stick",0,0])
	await frames(6)
	return check(airborne and player.is_on_floor() and game.ledge==target and game.falls==0,
		"ordinary jump to %s after %d ticks, %s degrees at %s stick" % [game.art.stop_name(target),runup,angle,strength])

func walk_to_suitcase_centre() -> void:
	var player:=game.player
	var centre:=game.art.stop_position(4)
	for tick in 35:
		var gap:=Vector2(centre.x-player.position.x,centre.z-player.position.z)
		if gap.length()<.20:break
		var steer:=gap.limit_length(.65).rotated(game.camera_yaw)
		game.web_command(["stick",steer.x,steer.y])
		await frames(1)
	game.web_command(["stick",0,0])
	await frames(6)

func check_roof_braking(braking: bool) -> bool:
	game.start_run()
	var player := game.player
	player.reset_at(Land.ROUTE[0]+Vector3.RIGHT*.25)
	await frames(15)
	game.web_command(["stick",1,0])
	game.web_command(["sprint",true])
	await frames(14)
	game.web_command(["jump"])
	await frames(1)
	var takeoff_speed := player.velocity.x
	game.web_command(["sprint",false])
	game.web_command(["stick",0,0])
	await frames(17)
	if not check(not player.is_on_floor() and is_equal_approx(takeoff_speed,player.velocity.x),
		"letting go preserves running takeoff momentum"):return false
	if not braking:
		for tick in 125:
			await frames(1)
			if game.falls>0: return true
		return check(false,"uncorrected sprint jump overshoots the starter roof")

	game.web_command(["stick",-1,0])
	game.landing_guide.refresh(player,game.world_move(),1./60.)
	if not check(game.landing_guide.visible,"counter-steering finds the starter roof again"):return false
	var forecast := game.landing_guide.global_position
	await frames(8)
	if not check(player.velocity.x>0. and player.velocity.x<takeoff_speed-1.3 and player.aim.x>.9 and player.model.rotation.x>.04,
		"full reverse input slows the jump and leans back while facing travel"):return false
	for tick in 60:
		await frames(1)
		if player.is_on_floor():break
	if not check(player.is_on_floor() and game.ledge==0 and game.falls==0 and game.player.jump_count==1,
		"counter-steering recovers the same sprint jump"):return false
	var error := forecast.distance_to(player.position)
	print("Air brake landing prediction error: %.3f m" % error)
	return check(error<.10,"counter-steering lands where the guide predicted")

func stool_side(runup: int, release: int) -> bool:
	game.start_run()
	var p:=game.player
	await frames(14)
	game.web_command(["align"])
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-1.])
	await frames(runup)
	if not check(p.is_on_floor() and p.is_on_wall() and game.ledge==0,"boot reaches front of cushion"):return false
	var wall:=p.position
	if release==0:game.web_command(["stick",0.,0.])
	game.web_command(["jump"])
	var peak:=wall.y
	for step in range(1,57):
		await frames(1)
		peak=maxf(peak,p.position.y)
		if step==release:
			game.web_command(["stick",0.,0.])
			game.web_command(["sprint",false])
		if p.position.y<Land.ROUTE[1].y-.002 and step<=5:
			if not check(p.position.z>=wall.z-.006,"no motion through the cushion"):return false
		if step>8 and p.is_on_floor():break
	await frames(10)
	if not check(p.jump_count==1 and absf(peak-wall.y-1.28)<.005,"same single jump height"):return false
	if release==0:return check(game.ledge==0 and absf(p.position.z-wall.z)<.01,"no stick means no pull towards the stool")
	return check(game.ledge==1 and p.is_on_floor() and game.falls==0,"hold launch into the cushion %d ticks, release %d"%[runup,release])

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.best=100
	if not check_opening_spacing():return
	if not await stool_side(20,0):return
	for runup in range(17,22):
		for release in [1,3,5,8]:
			if not await stool_side(runup,release):return
	if not await check_roof_braking(false):return
	if not await check_roof_braking(true):return
	# Releasing the stick between the tap and the physics tick still uses the
	# tap direction. A short approach should be as responsive as a standing tap.
	for strength: float in [.45,1.]:
		for ticks in [0,1,3,5]:
			game.start_run()
			await frames(15)
			game.web_command(["stick",0.,-strength])
			if ticks: await frames(ticks)
			game.web_command(["jump"])
			game.web_command(["stick",0.,0.])
			await frames(1)
			var player := game.player
			if not check(not player.is_on_floor() and -player.velocity.z >= strength*player.STANDING_PUSH-.02,
				"short run-up preserves stick-scaled takeoff at tick %d" % ticks): return
	for strength: float in [.8,1.]:
		for angle: float in [-12.,0.,12.]:
			game.start_run()
			await frames(12)
			if not await ordinary_jump(1,4,angle,strength):return
	for target in range(1,10):
		for runup: int in [9,13,17]:
			for angle: float in [-12.,0.,12.]:
				game.start_run()
				game.player.reset_at(game.art.stop_position(target-1)+Vector3.UP*.12)
				await frames(22)
				if not await ordinary_jump(target,runup,angle):return

	# Keep all six runs continuous. Walk across the case from the actual landing
	# before aiming for the sole, which is narrower at the toe.
	for strength: float in [.90,1.]:
		for angle: float in [-8.,0.,8.]:
			game.start_run()
			await frames(12)
			for target in range(1,7):
				if target==5:await walk_to_suitcase_centre()
				if not await ordinary_jump(target,15,angle if target%2 else -angle,strength):return

	game.start_run()
	await frames(12)
	for target in range(1,11):
		if not await ordinary_jump(target,18,0.):return
	if not check(game.player.jump_count==10 and game.art.pickups.count==0,"ten ordinary jumps from the roof without a pickup"):return
	print("PASS nine forgiving walk jumps and a continuous ordinary climb to the camera")
	game.free()
	DirAccess.remove_absolute(course_test_save)
	quit()
