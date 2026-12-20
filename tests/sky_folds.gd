extends "res://tests/route.gd"

func visible_parts() -> Dictionary:
	var result:={}
	for part: MeshInstance3D in game.airmail.find_children("*","MeshInstance3D",true,false):
		if part.is_visible_in_tree():
			result[part.get_path()]=part.global_transform
	return result

func portrait_frame() -> bool:
	var flock:=game.airmail.escort
	var back:=Vector3(0,sin(deg_to_rad(24.)),cos(deg_to_rad(24.)))
	var focus:=Vector3.UP*1.08
	var good:=true
	for stage in [6,12,18]:
		for time: float in [.37,.53]:
			flock.pose(flock.district(stage),time,true)
			var models: Array=[flock.dragon[0]] if stage==18 else (flock.cranes if stage==6 else flock.fish)
			for body: MeshInstance3D in models:
				var depth:=5.75-(body.position-focus).dot(back)
				var half_width:=depth*tan(deg_to_rad(27.))*390./844.
				var screen_x:=.5+.5*body.position.x/half_width
				if not body.visible or screen_x<.085 or screen_x>.915:
					print("off centre ",stage," t=",time," screen X ",screen_x)
					good=false
	flock.pose(flock.district(18),.58,true)
	var joint: float=flock.dragon[-1].position.distance_to(flock.curl(.58-flock.LINKS*flock.LAG,true))
	print("tail joint gap ",joint)
	return check(good and joint<.001,"portrait escorts and continuous tail")

func profile() -> bool:
	var flock:=game.airmail.escort
	var back:=Vector3(0,sin(deg_to_rad(24.)),cos(deg_to_rad(24.)))
	var good:=true
	for age: float in [.43,.53,.63]:
		flock.pose(flock.district(12),age,false)
		var pos:=flock.fish[0].position
		var depth:=5.75-(pos-Vector3.UP*1.08).dot(back)
		var x:=.5+.5*pos.x/(depth*tan(deg_to_rad(27.))*951./585.)
		print("Left koi centre at ",age," = ",snappedf(x,.001))
		good=good and x>.32
	for age: float in [.48,.60]:
		flock.pose(flock.district(18),age,false)
		var head:=flock.dragon[0]
		var facing:=-head.basis.z.normalized()
		var aligned:=facing.dot(head.position.direction_to(flock.pearl.position))
		print("Dragon at ",age," towards centre ",-facing.x," towards pearl ",aligned)
		good=good and -facing.x>.49 and aligned>.55
	return check(good,"koi clears card and dragon turns towards pearl")

func folds_in_motion() -> bool:
	var flock:=game.airmail.escort
	var faces:=0
	for part: MeshInstance3D in flock.find_children("*","MeshInstance3D",true,false):
		if not check(part.material_override==game.airmail.planes[0].get_active_material(0) and part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"one warmed paper material"):return false
		var mesh:=part.mesh.get_faces()
		for i in range(0,mesh.size(),3):
			var n: Vector3=(mesh[i+1]-mesh[i]).cross(mesh[i+2]-mesh[i])
			if not check(n.is_finite() and n.length_squared()>0.,"valid facets on "+str(part.get_path())):return false
			faces+=1
	print("Paper triangles, including hidden formations ",faces)
	for entry in [[6,flock.wings[0]],[12,flock.tails[0]],[18,flock.dragon[4]]]:
		var limb: MeshInstance3D=entry[1]
		flock.pose(flock.district(entry[0]),.36,false)
		var start:=limb.transform
		flock.pose(flock.district(entry[0]),.53,false)
		if not check(limb.visible and not start.basis.is_equal_approx(limb.basis),"articulated on the flight clock"):return false
	return true

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(8)
	var mail:=game.airmail
	var proof: Dictionary
	var stamp: Dictionary
	for row in [[3,"紙飛機"],[5,"紙飛機"],[6,"紙鶴"],[11,"紙鶴"],[12,"錦鯉"],
			[Land.Branches.CARGO_PALLET,"錦鯉"],[17,"錦鯉"],[18,"舞龍"],[23,"舞龍"]]:
		var stop: int=row[0]
		game.start_run()
		game.ledge=game.art.stage(stop)-1
		game.player.position=game.art.stop_position(stop)
		mail.count=2
		mail.deadline=10.
		mail.takeoff(0.,game.player.position.y-.82)
		game.elapsed=.7
		game.on_landing(stop,0.)
		if not check(mail.count==3 and game.film.moment.contains(row[1]),"formation at %s, got %s"%[stop,game.film.moment]):return
		if not check(mail.launch.get("stage",-1)==game.art.stage(stop),"remember launch district for the replay"):return
		var event:=mail.launch
		mail.advance(1.07)
		var pose:=visible_parts()
		if not check(pose.size()>=3 and pose.size()<=13 and not mail.planes[2].is_visible_in_tree(),"bounded third-jump geometry"):return
		if not check(mail.planes[0].is_visible_in_tree()==(game.art.stage(stop)<6),"only one escort per side"):return
		if stop==6:
			proof=pose
			stamp=event
		var before:=FileAccess.get_file_as_bytes(course_test_save)
		for i in 100:
			mail.pose(.7+i/60.,event)
			for part: Transform3D in visible_parts().values():
				if not check(part.is_finite() and absf(part.basis.determinant())>0.,"no degenerate folds"):return
		if not check(visible_parts().is_empty(),"no idle formation"):return
		mail.pose(1.07,event)
		if not check(visible_parts()==pose and mail.best==3 and FileAccess.get_file_as_bytes(course_test_save)==before,"deterministic rewind without score or save changes"):return
		mail.cancel()
		if not check(mail.count==0 and mail.best==3,"break the chain without losing the best"):return
	mail.pose(1.07,stamp)
	if not check(visible_parts()==proof,"an older recording must not use the live district"):return
	if not portrait_frame():return
	if not profile():return
	if not folds_in_motion():return
	game.film.mark("上一段完整演出",1.1)
	game.elapsed=1.5
	game.player.position=Land.ROUTE[24]
	mail.count=5
	mail.deadline=3.
	mail.takeoff(1.1,Land.ROUTE[23].y)
	game.on_landing(24,0.)
	if not check(game.phase=="won" and mail.best==6 and game.film.moment=="上一段完整演出","summit still counts, never replace the film with an unseen launch"):return
	mail.advance(game.elapsed)
	game.film.capture(game.elapsed)
	if not check(visible_parts().is_empty() and game.film.recent.back().planes.is_empty(),"no frozen pearl on the summit or the finish film"):return
	if not check(mail.find_children("*","CollisionObject3D",true,false).is_empty(),"escorts cannot carry or block"):return
	game.start_run()
	if not check(visible_parts().is_empty() and mail.launch.is_empty(),"reset clears the district"):return
	print("PASS four skyline formations, branch district, deterministic motion, replay and final streak")
	game.free()
	quit()
