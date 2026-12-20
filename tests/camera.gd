extends "res://tests/branches.gd"

func visible_climber() -> bool:
	var size:=game.get_viewport().get_visible_rect().size
	var space:=game.get_world_3d().direct_space_state
	for height: float in [.06,.12,.65,1.12,game.player.BODY_HEIGHT+.10]:
		var target:=game.player.position+Vector3.UP*height
		var pixel:=game.camera.unproject_position(target)/size
		if not game.camera.is_position_in_frustum(target) or pixel.y<.03 or pixel.y>.97:return false
		var ray:=PhysicsRayQueryParameters3D.create(game.camera.position,target)
		ray.exclude=[game.player.get_rid()]
		ray.collide_with_areas=true
		if not space.intersect_ray(ray).is_empty():return false
	return true

func check_orbit(id: int) -> bool:
	await start_on(id)
	game.camera_pitch=deg_to_rad(10)
	game.game_camera(1.,true)
	for tick in 240:
		game.web_command(["look",-TAU/(3.55*240),0])
		await frames(1)
		var offset:=game.camera.position-game.player.position
		var facing:=Vector2(offset.x,offset.z).normalized()
		var requested:=Vector2(sin(game.camera_yaw),cos(game.camera_yaw))
		if not check(facing.dot(requested)>.999 and visible_climber(),"clear view while turning on "+game.art.stop_name(id)):return false
	return true

func check_zoom() -> bool:
	await start_on(0)
	var heading:=game.camera.global_basis
	var initial:=game.camera_distance
	game.web_command(["zoom",1.5])
	await frames(3)
	if not check(is_equal_approx(game.camera_distance,initial/1.5) and visible_climber(),"spreading fingers brings the camera closer"):return false
	game.web_command(["zoom",100])
	await frames(2)
	if not check(is_equal_approx(game.camera_distance,Game.CLOSEST_ZOOM) and visible_climber(),"close zoom keeps the whole character in frame"):return false
	var wall:=StaticBody3D.new()
	var blocker:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(4,5,.5)
	blocker.shape=shape
	wall.add_child(blocker)
	game.add_child(wall)
	var pivot:=game.player.position+Vector3.UP*1.08
	wall.position=pivot+(game.camera.position-pivot).normalized()*7.5
	await frames(2)
	game.web_command(["zoom",.01])
	await frames(75)
	if not check(game.camera_distance>Game.CLOSEST_ZOOM and game.camera_distance<7.5 and visible_climber(),"zoom-out respects the wall behind the player"):return false
	wall.free()
	await frames(90)
	if not check(absf(game.camera_distance-Game.FARTHEST_ZOOM)<.01 and game.camera.global_basis.is_equal_approx(heading),"clearing the wall restores the chosen distance and heading"):return false
	game.toggle_pause()
	game.web_command(["zoom",2])
	game.toggle_pause()
	if not check(is_equal_approx(game.camera_reach,Game.FARTHEST_ZOOM),"paused touches preserve zoom"):return false
	return true

func check_flight_framing() -> bool:
	game.start_run()
	await frames(12)
	var tape:=game.art.branches.tape
	var centre:=tape.global_position-Vector3.UP*.55
	var foot:=centre+Vector3(-3.,-2.96,0)
	var eye:=centre*2.-(foot+Vector3.UP*.64)
	var layer:=tape.collision_layer
	tape.clear_foreground(eye,foot)
	if not check(not tape.visible and tape.collision_layer==layer and layer!=0,"overhead tape clears the lens without changing its collision"):return false
	tape.clear_foreground(eye+Vector3.BACK*2.,foot+Vector3.BACK*2.)
	if not check(tape.visible and tape.opacity>0. and tape.opacity<1.,"tape returns gradually at the edge of the shot"):return false
	tape.clear_foreground(eye,tape.global_position)
	if not check(tape.visible and tape.opacity==1. and tape.strip.material_override==tape.ink,"tape scale remains readable on approach"):return false
	var basis:=game.camera.global_basis
	game.web_command(["jump"])
	await frames(9)
	if not check(game.camera_lift<-.1 and game.camera_lift>=-.31 and game.camera.global_basis.is_equal_approx(basis) and visible_climber(),"jump rises into a fixed heading"):return false
	await frames(36)
	if not check(game.camera_lift>.05 and game.camera_lift<=.19 and visible_climber(),"descent settles without overshooting"):return false
	await frames(34)
	if not check(is_zero_approx(game.camera_lift),"no residual lift on the roof"):return false
	game.web_command(["stick",1.,0.])
	game.web_command(["sprint",true])
	await frames(21)
	if not check(game.camera.fov>60. and game.camera.fov<=62.4 and game.camera.global_basis.is_equal_approx(basis),"sprint adds field of view without steering"):return false
	game.start_run()
	return check(is_zero_approx(game.speed_view) and is_equal_approx(game.camera.fov,59.),"restart clears sprint lens")

# Test the painted metal itself. A ray against the walkable surfaces alone
# cannot see the unwalkable shaft between the eye and the record.
func crosses_post(from: Vector3,to: Vector3,low: float,high: float,radius: float) -> bool:
	if minf(from.y,to.y)>high or maxf(from.y,to.y)<low:return false
	var a:=from
	var b:=to
	if absf(from.y-to.y)>.00001:
		a=from.lerp(to,inverse_lerp(from.y,to.y,clampf(from.y,low,high)))
		b=from.lerp(to,inverse_lerp(from.y,to.y,clampf(to.y,low,high)))
	a.y=0.
	b.y=0.
	return Geometry3D.get_closest_point_to_segment(Vector3.ZERO,a,b).length()<radius

func check_record_view() -> bool:
	var disc:=game.art.platter
	var p:=game.player
	var blocked:=0
	var checked:=0
	for zoom:float in [Game.DEFAULT_CAMERA_REACH,Game.CLOSEST_ZOOM,Game.FARTHEST_ZOOM]:
		game.start_run()
		game.camera_reach=zoom
		p.grab.rng.seed=2
		await frames(8)
		p.reset_at(disc.global_position+Vector3.UP*disc.TOP+Vector3(-.6,.05,-.3).rotated(Vector3.UP,disc.SPEED*.1))
		await frames(12)
		if not check(game.ledge==8 and p.standing_platform==disc,"test starts on the near grooves"):return false
		game.web_command(["align"])
		var yaw:=game.camera_yaw
		for tick in range(20,91):
			if tick==26:
				game.web_command(["sprint",true])
				game.web_command(["stick",0.,-4.82/p.RUN_SPEED])
			if tick==40:game.web_command(["jump"])
			if tick==42:game.web_command(["sprint",false])
			if p.is_on_floor() and game.ledge==9:game.web_command(["stick",0.,0.])
			await frames(1)
			if not check(game.camera_yaw==yaw and game.camera_reach==zoom,"keep chosen heading and zoom while avoiding the pillar"):return false
			var eye:=game.camera.position-Land.ROUTE[13]
			for y:float in [.08,.64,1.20]:
				var body:=p.position+Vector3.UP*y-Land.ROUTE[13]
				checked+=1
				if crosses_post(eye,body,-2.06,-.16,.33) or crosses_post(eye,body,-2.22,-2.02,.55):
					if blocked<3:print("bollard in shot at tick ",tick," zoom ",zoom," eye ",eye," body ",body)
					blocked+=1
		if not check(game.ledge==9 and p.is_on_floor() and p.jump_count==1 and game.falls==0,"key landing after camera clearance"):return false
	if not check(blocked==0,"%d of %d record sight lines cross the painted bollard" % [blocked,checked]):return false
	# The decorative column has never supported the player below its narrow cap.
	var top:Vector3=Land.ROUTE[13]
	var ray:=PhysicsRayQueryParameters3D.create(top-Vector3.UP*.35,top-Vector3.UP*2.30,1)
	ray.hit_from_inside=true
	if not check(game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),"keep the passage underneath the bollard"):return false
	ray.from=top+Vector3.UP*.25
	ray.to=top-Vector3.UP*.25
	var cap:=game.get_world_3d().direct_space_state.intersect_ray(ray)
	if not check(not cap.is_empty() and cap.position.distance_to(top)<.005,"original bollard landing remains at its proper height"):return false
	print("PASS clear bollard through record takeoff and landing at three zooms, ",checked," sight lines")
	return true


func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.best=100
	game.muted=true
	var samples:=0
	var failures:=0
	for id: int in range(Land.ROUTE.size())+B.STOPS.keys():
		if id in [B.Arcade.TOAST,B.Arcade.BUTTER,B.Arcade.SIGN,B.Arcade.ROOM]:
			# Stage the switch and strike before placing the camera on a deployed deck.
			game.start_run()
			var course:=game.art.branches
			course.land(B.Arcade.TOASTER)
			course.land(B.Arcade.SWITCH)
			course.advance(.9,-1,Vector3.ZERO)
			course.advance(1.4,B.Arcade.LANE,course.arcade.ball.global_position)
			game.player.reset_at(game.art.stop_position(id))
			await frames(6)
		else:
			await start_on(id)
		if not check(game.player.is_on_floor(),"camera fixture has support "+str(id)):return
		for pitch: float in [9.,10.,24.,48.,72.]:
			for heading in 24:
				game.camera_pitch=deg_to_rad(pitch)
				game.camera_yaw=TAU*heading/24
				game.game_camera(1.,true)
				samples+=1
				if not visible_climber():
					failures+=1
					if failures<=5: print("blocked at ",game.art.stop_name(id)," pitch ",pitch," heading ",heading*15)
	if not check(failures==0,"%d of %d camera views crop or hide the climber" % [failures,samples]):return
	print("PASS camera orbit keeps head, body and feet visible in ",samples," views")
	for id: int in [1,7,10,13,B.AWNING,B.FAN,B.SHEET,B.COIL,B.LEVEL]:
		if not await check_orbit(id):return
	game.orbit(.25,1.)
	await frames(2)
	if not check(is_equal_approx(rad_to_deg(game.camera_pitch),72.),"manual tilt remains available after obstacle avoidance"):return
	game.start_run()
	await frames(5)
	if not check(is_zero_approx(game.camera_pitch_offset) and is_equal_approx(game.camera.fov,59.),"open rooftop restores normal camera"):return
	print("PASS continuous orbit keeps manual heading and a clear view on nine objects")
	if not await check_flight_framing():return
	if not await check_zoom():return
	print("PASS pinch zoom changes camera distance, respects obstacles and preserves heading")
	if not await check_record_view():return
	game.free()
	quit()
