extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(8)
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
	await frames(10)
	if not check(cloth.get_shader_parameter("wind_clock")==wind,"fabric freezes during interruption"):return
	game.toggle_pause()
	await frames(6)
	if not check(cloth.get_shader_parameter("wind_clock")>wind,"fabric resumes on deliberate input"):return
	if not check(game.art.street_life.find_children("*","CollisionObject3D",true,false).is_empty(),"new scenery cannot interfere with landings"):return
	print("PASS harbour district has wind-driven cloth, frozen pause and no extra collision")
	quit(0)
