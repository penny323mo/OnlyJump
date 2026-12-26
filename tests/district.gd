extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var sky: ShaderMaterial=game.get_world_3d().environment.sky.sky_material
	for slot in ["sunset","headlands","atmosphere"]:
		var map:=sky.get_shader_parameter(slot) as Texture2D
		if not check(map!=null and map.get_width()>=2048,"loaded sky map "+slot):return
	var grove:=game.art.street_life.groves
	var leaves:=grove.foliage.get_shader_parameter("leaf") as Texture2D
	if not check(leaves!=null and leaves.get_width()==512 and not grove.foliage.get_shader_parameter("night"),"filtered day leaves at start"):return
	if not check(grove.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and grove.multimesh.instance_count>0,"one instanced grove outside live shadow pass"):return
	var trees:=grove.multimesh
	var avenue:=grove.avenue()
	if not check(avenue.size()==trees.instance_count,"every planted tree uploaded"):return
	for i in trees.instance_count:
		var pose:=avenue[i]
		if DisplayServer.get_name()!="headless":
			if not check(pose.is_equal_approx(trees.get_instance_transform(i)),"baked position matches GPU upload "+str(i)):return
		var root_point:=pose.origin
		var crown:=pose*trees.mesh.get_aabb()
		if not check(absf(root_point.y+11.68)<.01,"tree rooted at kerb "+str(i)):return
		for stop in game.art.ROUTE:
			if not check(not crown.grow(.46).has_point(stop),"tree clear of foothold "+str(stop)):return
	var wardrobe:=game.player.costumes
	var mount_count:=wardrobe.mounts.size()
	for id in ["bun","dino","fish","cone","courier"]:
		wardrobe.select(id)
		var shells:=wardrobe.rig.find_children("FlightHelmet","MeshInstance3D",true,false)
		if not check(shells.size()==int(id=="courier") and not wardrobe.parts.Head.visible,"no inherited robot head after swapping"):return
		for side in ["L","R"]:
			if not check(not wardrobe.parts["Hand_"+side].visible,"no old pincers after swapping"):return
			var hand:=wardrobe.mounts.filter(func(part):return part.bone_name=="Palm2."+side)
			if not check(hand.size()==1 and hand[0].find_children("*","MeshInstance3D",true,false).size()==1,"one fitted hand per palm"):return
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
	# Inspect the actual playing surfaces, independent from the builders.
	var awning: StaticBody3D=game.art.branches.bodies[game.art.Branches.AWNING]
	var canvas:=awning.get_node_or_null("ScallopedCanvas") as MeshInstance3D
	if not check(canvas!=null and canvas.get_active_material(0) is ShaderMaterial,"woven scalloped canvas installed"):return
	var hem:=canvas.get_aabb()
	if not check(hem.size.is_equal_approx(Vector3(2.98,.24,2.34)) and is_zero_approx(hem.end.y),"scallops stay below the existing 2.98 by 2.34 face"):return
	var hits:=awning.find_children("*","CollisionShape3D",true,false)
	if not check(hits.size()==1 and hits[0].shape.size==Vector3(2.98,.06,2.34) and is_equal_approx(hits[0].position.y,-.03),"unchanged rescue collision"):return
	for name in ["InlaidWalnut","SeaBirdEnamel"]:
		var part:=game.art.find_child(name,true,false) as MeshInstance3D
		if not check(part!=null and part.material_override is ShaderMaterial,"finished face "+name):return
		var ink: Texture2D=part.material_override.get_shader_parameter("transfer")
		if not check(ink!=null and ink.get_width()>=512 and ink.get_image().has_mipmaps(),"filtered illustration on "+name):return
	var port:=game.art.find_child("WashGlass",true,false) as MeshInstance3D
	if not check(port!=null and port.material_override is ShaderMaterial,"drum under reflective glass"):return
	var lens_front: float=(port.transform*port.get_aabb()).end.z
	var seal_front:=0.
	for child in port.get_parent().get_children():
		if child is MeshInstance3D and child.mesh is TorusMesh:
			seal_front=maxf(seal_front,(child.transform*child.get_aabb()).end.z)
	if not check(lens_front<seal_front and lens_front>1.26,"port sits between the cabinet and door rim"):return
	var drum:=port.material_override as ShaderMaterial
	var media:=game.art.media
	var dusk_spill:=media.spill.light_energy
	var dusk:=game.light.light_color
	var rooftop: ShaderMaterial=game.art.concrete
	var day_probe: Texture2D=rooftop.get_shader_parameter("reflection")
	var resolve:=game.distance_focus.material_override as ShaderMaterial
	var glass:=game.art.find_child("Glass",true,false) as MeshInstance3D
	if not check(glass!=null and glass.get_active_material(0)==game.art.windscreen,"windscreen uses the actual car glass"):return
	if not check(game.art.windscreen.get_shader_parameter("reflection")==day_probe,"car and rooftop share dusk reflections"):return
	if not check(wardrobe.kit.lacquer.get_shader_parameter("reflection")==day_probe,"helmet sees the same dusk as the depot"):return
	var weaves:=0
	var quilts:=0
	for finish in game.art.scanned_finishes:
		if finish.get_shader_parameter("gingham")==true: weaves+=1
		if finish.get_shader_parameter("quilted")==true: quilts+=1
	if not check(weaves==2,"cloth extends from the catch sheet to the folded towel"):return
	if not check(quilts==1,"one stitched ironing board cover"):return
	if not check(sky.get_shader_parameter("atmosphere") is Texture2D and day_probe!=null,"clouds and wet roof available at startup"):return
	if not check(not sky.get_shader_parameter("night"),"older saves open at dusk"):return
	game.web_command(["night",true])
	if not check(media.spill.light_energy>dusk_spill and media.reels.size()==2,"night spill and two tape hubs"):return
	var moon_probe: Texture2D=rooftop.get_shader_parameter("reflection")
	if not check(rooftop.get_shader_parameter("night") and resolve.get_shader_parameter("night"),"night reflections and distance lighting switch together"):return
	if not check(game.art.windscreen.get_shader_parameter("reflection")==moon_probe,"car reflects night harbour"):return
	if not check(wardrobe.kit.visor.get_shader_parameter("reflection")==moon_probe,"visor reflects the active sky after switching costumes"):return
	if not check(drum.get_shader_parameter("reflection")==moon_probe and drum!=game.art.windscreen,"laundry and car share sky, not interior"):return
	if not check(wardrobe.kit.lacquer.get_shader_parameter("reflection")==moon_probe and grove.foliage.get_shader_parameter("night"),"crown and helmet switch to night"):return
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
	if not check(wardrobe.kit.lacquer.get_shader_parameter("reflection")==day_probe and not grove.foliage.get_shader_parameter("night") and trees==grove.multimesh,"restore dusk without rebuilding the trees"):return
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
	if not check(is_equal_approx(drum.get_shader_parameter("seconds"),scarf.x),"washing stops with the paused scene"):return
	if not check(cloth.get_shader_parameter("wind_clock")==wind,"fabric freezes during interruption"):return
	game.toggle_pause()
	await frames(6)
	if not check(car_pose!=cable.cars[0].transform,"the cable restarts on deliberate input"):return
	if not check(media.reels[0].rotation.y!=reel and media.reels[0].rotation==media.reels[1].rotation,"both tape spindles turn again"):return
	if not check(game.player.costumes.scarf_motion.x>scarf.x,"scarf advances after deliberate resume"):return
	if not check(drum.get_shader_parameter("seconds")>scarf.x,"washing restarts after deliberate input"):return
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
