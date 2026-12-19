extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var sky: ShaderMaterial=game.get_world_3d().environment.sky.sky_material
	var wardrobe:=game.player.costumes
	var mount_count:=wardrobe.mounts.size()
	for id in ["bun","dino","fish","cone","courier"]:
		wardrobe.select(id)
		var shells:=wardrobe.rig.find_children("FlightHelmet","MeshInstance3D",true,false)
		if not check(shells.size()==int(id=="courier") and wardrobe.parts["Head"].visible==(id=="cone"),"one correct head after swapping costumes"):return
		if not check(wardrobe.parts["Hand_L"].visible==(id!="courier") and wardrobe.parts["Hand_R"].visible==(id!="courier"),"only courier wears fitted gloves"):return
	if not check(wardrobe.mounts.size()==mount_count,"no accumulated costume mounts"):return
	var cable:=game.art.street_life.cable
	for tick in 97:
		cable.advance(tick*.5)
		var a:=cable.cars[0].position
		var b:=cable.cars[1].position
		if not check(is_equal_approx(a.x+b.x,2.*cable.CENTRE) and absf(a.z-b.z)>3.,"opposed cars on separate lanes"):return
		for car in cable.cars:
			var progress: float=(car.position.x-cable.CENTRE)/cable.SPAN
			var anchor:=cable.cable_point(progress,signf(car.position.z+35.))
			if not check(anchor.is_equal_approx(car.position),"suspension follows the cable through reversals"):return
			var car_box:=car.transform*car.get_aabb()
			if absf(progress)>.78 and not check(car_box.position.y>cable.ROPE_HEIGHT-4.46 and absf(car_box.position.z+35.)<3.01 and absf(car_box.end.z+35.)<3.01,"cabin clears station floor and posts"):return
	var media:=game.art.media
	var dusk_spill:=media.spill.light_energy
	var dusk:=game.light.light_color
	var rooftop: ShaderMaterial=game.art.concrete
	var day_probe: Texture2D=rooftop.get_shader_parameter("reflection")
	var resolve:=game.distance_focus.material_override as ShaderMaterial
	var glass:=game.art.find_child("Glass",true,false) as MeshInstance3D
	if not check(glass!=null and glass.get_active_material(0)==game.art.windscreen,"windscreen uses the actual car glass"):return
	if not check(game.art.windscreen.get_shader_parameter("reflection")==day_probe,"car and rooftop share dusk reflections"):return
	var quilts:=0
	for finish in game.art.scanned_finishes:
		if finish.get_shader_parameter("quilted")==true: quilts+=1
	if not check(quilts==1,"one stitched ironing board cover"):return
	if not check(sky.get_shader_parameter("atmosphere") is Texture2D and day_probe!=null,"clouds and wet roof available at startup"):return
	if not check(not sky.get_shader_parameter("night"),"older saves open at dusk"):return
	game.web_command(["night",true])
	if not check(media.spill.light_energy>dusk_spill and media.reels.size()==2,"night spill and two tape hubs"):return
	var moon_probe: Texture2D=rooftop.get_shader_parameter("reflection")
	if not check(rooftop.get_shader_parameter("night") and resolve.get_shader_parameter("night"),"night reflections and distance lighting switch together"):return
	if not check(game.art.windscreen.get_shader_parameter("reflection")==moon_probe,"car reflects night harbour"):return
	if not check(wardrobe.kit.visor.get_shader_parameter("reflection")==moon_probe,"visor reflects the active sky after switching costumes"):return
	if not check(moon_probe!=null and day_probe!=moon_probe,"night has its own reflected skyline"):return
	for finish in game.art.scanned_finishes:
		if not check(finish.get_shader_parameter("reflection")==moon_probe,"varnish follows the harbour lights"):return
	if not check(sky.get_shader_parameter("night")==true and game.light.light_color!=dusk,"night changes sky and course lighting together"):return
	game.muted=true
	game.start_run()
	await frames(8)
	game.web_command(["night",false])
	if not check(sky.get_shader_parameter("night")==true,"playing cannot accidentally switch the light"):return
	var streamers:=game.art.street_life.find_child("LaundryLines",true,false) as MeshInstance3D
	if not check(streamers!=null and not streamers.mesh.get_faces().is_empty(),"sewn rooftop laundry silhouette"):return
	var cloth:=streamers.material_override as ShaderMaterial
	if not check(cloth!=null and cloth.get_shader_parameter("wind_clock")>0.,"fabric follows game time"):return
	if not check(cloth.get_shader_parameter("breeze")==0.,"sheltered start keeps distant cloth steady"):return
	game.player.reset_at(game.art.stop_position(18))
	await frames(12)
	if not check(cloth.get_shader_parameter("breeze")>.85,"high roofs catch the wind"):return
	var car_pose:=cable.cars[0].transform
	var reel:=media.reels[0].rotation.y
	var wind: float=cloth.get_shader_parameter("wind_clock")
	game.toggle_pause()
	var position:=game.player.position
	var scarf:=game.player.costumes.scarf_motion
	var elapsed:=game.elapsed
	var lamps:=game.art.street_life.find_child("HarbourLanterns",true,false) as MultiMeshInstance3D
	if not check(lamps!=null and lamps.is_visible_in_tree(),"night lanterns visible"):return
	game.web_command(["night",false])
	if not check(not rooftop.get_shader_parameter("night") and not resolve.get_shader_parameter("night"),"sunset returns in the same frame"):return
	if not check(game.art.windscreen.get_shader_parameter("reflection")==day_probe,"car restores dusk reflections"):return
	if not check(rooftop.get_shader_parameter("reflection")==day_probe,"switching back restores sunset reflections"):return
	if not check(not lamps.is_visible_in_tree() and not sky.get_shader_parameter("night"),"returning to dusk hides lights"):return
	game.web_command(["night",true])
	game.web_command(["night","false"])
	if not check(lamps.is_visible_in_tree(),"invalid preference ignored"):return
	await frames(10)
	if not check(car_pose==cable.cars[0].transform and cable.finish.get_shader_parameter("night"),"night lamps follow settings while cars stay paused"):return
	if not check(media.reels[0].rotation.y==reel and media.screen.get_shader_parameter("motion")==scarf,"tape and television freeze through menu changes"):return
	if not check(wardrobe.kit.visor.get_shader_parameter("motion")==scarf,"visor clock pauses with runner"):return
	if not check(game.player.costumes.scarf_motion==scarf,"scarf stops with the runner"):return
	if not check(game.player.position==position and game.elapsed==elapsed,"light changes preserve paused runner and timer"):return
	if not check(cloth.get_shader_parameter("wind_clock")==wind,"fabric freezes during interruption"):return
	game.toggle_pause()
	await frames(6)
	if not check(car_pose!=cable.cars[0].transform,"the cable restarts on deliberate input"):return
	if not check(media.reels[0].rotation.y!=reel and media.reels[0].rotation==media.reels[1].rotation,"both tape spindles turn again"):return
	if not check(game.player.costumes.scarf_motion.x>scarf.x,"scarf advances after deliberate resume"):return
	if not check(cloth.get_shader_parameter("wind_clock")>wind,"fabric resumes on deliberate input"):return
	if not check(game.art.street_life.find_children("*","CollisionObject3D",true,false).is_empty(),"new scenery cannot interfere with landings"):return
	print("PASS harbour district has wind-driven cloth, frozen pause and no extra collision")
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	await frames(3)
	if not check(game.get_world_3d().environment.sky.sky_material.get_shader_parameter("night")==true and game.muted,"night and sound survive reopening"):return
	if not check(not game.resume_point.is_empty() and game.resume_point.ledge==18,"changing light keeps the ascent bookmark"):return
	print("PASS night harbour choice, paused switch, safe foothold and reload")
	quit(0)
