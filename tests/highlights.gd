extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(510)
	if not await leap(1,Vector3.ZERO,false): return
	await frames(10)
	game.toggle_pause()
	var foot:=game.player.position
	var camera:=game.camera.global_transform
	var model:=game.player.model.global_transform
	var time:=game.elapsed
	var motion:=game.player.costumes.scarf_motion
	var media:=game.art.media
	var reel:=media.reels[0].transform
	var source:=FileAccess.get_file_as_bytes(course_test_save)
	var platform: Transform3D=game.art.branches.lift.global_transform
	game.web_command(["film","recent",.5,true])
	if not check(game.native_label.text.contains("重播"),"paused ascent can replay the recent jump"):return
	await frames(22)
	if not check(media.screen.get_shader_parameter("motion")==game.player.costumes.scarf_motion and not reel.is_equal_approx(media.reels[0].transform),"television and reels rewind with clip"):return
	if not check(game.player.costumes.scarf_motion.x<motion.x-7.,"scarf rewinds to the clip clock"):return
	if not check(game.camera.global_transform!=camera and game.player.model.global_position.distance_to(model.origin)>1.,"film rewinds the visible courier and camera"):return
	if not check(game.player.position==foot and game.elapsed==time and game.art.branches.lift.global_transform==platform,"playback leaves physics, timer and carriers untouched"):return
	var film=game.get("film")
	if not check(film.duration()>7.90 and film.duration()<=8.01 and film.cursor>.1 and film.cursor<.25,"bounded eight seconds and half speed"):return
	game.web_command(["film_close"])
	if not check(media.motion==motion and reel.is_equal_approx(media.reels[0].transform),"close restores the paused broadcast and tape"):return
	if not check(game.player.costumes.scarf_motion==motion,"return to live scarf pose"):return
	if not check(game.phase=="paused" and game.player.model.global_transform.is_equal_approx(model) and game.camera.global_transform.is_equal_approx(camera),"close restores original view and stays paused"):return
	if not check(FileAccess.get_file_as_bytes(course_test_save)==source,"replay never changes save"):return
	game.start_run()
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
	print("PASS eight-second highlights, half speed, preserved physics, saved launch and clean restart")
	quit(0)
