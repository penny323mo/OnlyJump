extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var sky: ShaderMaterial=game.get_world_3d().environment.sky.sky_material
	var dusk:=game.light.light_color
	if not check(not sky.get_shader_parameter("night"),"older saves open at dusk"):return
	game.web_command(["night",true])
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
	var wind: float=cloth.get_shader_parameter("wind_clock")
	game.toggle_pause()
	var position:=game.player.position
	var elapsed:=game.elapsed
	var lamps:=game.art.street_life.find_child("HarbourLanterns",true,false) as MultiMeshInstance3D
	if not check(lamps!=null and lamps.is_visible_in_tree(),"night lanterns visible"):return
	game.web_command(["night",false])
	if not check(not lamps.is_visible_in_tree() and not sky.get_shader_parameter("night"),"returning to dusk hides lights"):return
	game.web_command(["night",true])
	game.web_command(["night","false"])
	if not check(lamps.is_visible_in_tree(),"invalid preference ignored"):return
	await frames(10)
	if not check(game.player.position==position and game.elapsed==elapsed,"light changes preserve paused runner and timer"):return
	if not check(cloth.get_shader_parameter("wind_clock")==wind,"fabric freezes during interruption"):return
	game.toggle_pause()
	await frames(6)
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
