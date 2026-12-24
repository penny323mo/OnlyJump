extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(510)
	var flock:=game.art.street_life.flock
	var perch:=flock.birds[0].transform
	if not await leap(1,Vector3.ZERO,false): return
	await frames(10)
	game.toggle_pause()
	var foot:=game.player.position
	var camera:=game.camera.global_transform
	var model:=game.player.model.global_transform
	var time:=game.elapsed
	var motion:=game.player.costumes.scarf_motion
	var soaring:=flock.birds[0].transform
	var cabin:=game.art.street_life.cable.cars[0].transform
	if not check(soaring.origin.y>perch.origin.y+1. and is_finite(flock.launch),"first launch sends birds off the roof"):return
	var media:=game.art.media
	var reel:=media.reels[0].transform
	var source:=FileAccess.get_file_as_bytes(course_test_save)
	var platform: Transform3D=game.art.branches.lift.global_transform
	game.web_command(["film","recent",.5,true])
	if not check(game.native_label.text.contains("重播"),"paused ascent can replay the recent jump"):return
	await frames(22)
	if not check(flock.birds[0].transform.is_equal_approx(perch) and not game.art.street_life.cable.cars[0].transform.is_equal_approx(cabin),"scenery rewinds before takeoff"):return
	if not check(game.camera.fov<50. and game.camera.is_position_in_frustum(game.player.model.global_position+Vector3.UP*.62),"cinema frames the runner on an open roof"):return
	if not check(media.screen.get_shader_parameter("motion")==game.player.costumes.scarf_motion and not reel.is_equal_approx(media.reels[0].transform),"television and reels rewind with clip"):return
	if not check(is_equal_approx(media.wash_glass.get_shader_parameter("seconds"),game.player.costumes.scarf_motion.x),"laundry follows the rewound clip clock"):return
	if not check(game.player.costumes.scarf_motion.x<motion.x-7.,"scarf rewinds to the clip clock"):return
	if not check(game.camera.global_transform!=camera and game.player.model.global_position.distance_to(model.origin)>1.,"film rewinds the visible courier and camera"):return
	if not check(game.player.position==foot and game.elapsed==time and game.art.branches.lift.global_transform==platform,"playback leaves physics, timer and carriers untouched"):return
	var film=game.get("film")
	if not check(film.duration()>7.90 and film.duration()<=8.01 and film.cursor>.1 and film.cursor<.25,"bounded eight seconds and half speed"):return
	game.web_command(["film_close"])
	if not check(flock.birds[0].transform.is_equal_approx(soaring) and game.art.street_life.cable.cars[0].transform.is_equal_approx(cabin),"return restores the exact paused scenery"):return
	if not check(media.motion==motion and reel.is_equal_approx(media.reels[0].transform),"close restores the paused broadcast and tape"):return
	if not check(is_equal_approx(media.wash_glass.get_shader_parameter("seconds"),motion.x),"closing the clip restores the paused laundry"):return
	if not check(game.player.costumes.scarf_motion==motion,"return to live scarf pose"):return
	if not check(game.phase=="paused" and game.player.model.global_transform.is_equal_approx(model) and game.camera.global_transform.is_equal_approx(camera),"close restores original view and stays paused"):return
	if not check(FileAccess.get_file_as_bytes(course_test_save)==source,"replay never changes save"):return
	game.start_run()
	if not check(flock.birds[0].transform.is_equal_approx(perch) and is_inf(flock.launch),"new ascent resets birds"):return
	var soda:=Land.Branches.Arcade.SODA
	game.player.reset_at(game.art.stop_position(soda)+Vector3.UP*.54)
	await frames(168)
	if not check(game.ledge==Land.Branches.Arcade.SWITCH,"automatic boost reached switch"):return
	await frames(510)
	game.toggle_pause()
	game.web_command(["film","highlight",1.,false])
	if not check(game.native_label.text.contains("汽水") and game.player.model.global_position.distance_to(game.player.position)>2.,"auto-highlight outlives rolling buffer"):return
	game.web_command(["film_close"])
	game.start_run()
	game.toggle_pause()
	game.web_command(["film","highlight",1.,true])
	if not check(not film.active,"new run clears clips"):return
	game.start_run()
	await frames(10)
	for target in [1,2,3]:
		game.face_target()
		if not await leap(target,Vector3.ZERO,false):return
		await frames(6)
	game.toggle_pause()
	game.web_command(["film","recent",1.,true])
	if not check(film.active and film.cinema,"opening route gets a clear side shot"):return
	while film.cursor<film.duration():
		var view:=game.camera.global_basis.z
		film.advance(1./60.)
		if not check(film.cinema and view.angle_to(game.camera.global_basis.z)<.05,"align taps cannot reverse the replay camera"):return
	game.web_command(["film_close"])
	print("PASS eight-second highlights, half speed, preserved physics, saved launch and clean restart")
	quit(0)
