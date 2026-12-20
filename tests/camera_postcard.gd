extends "res://tests/low_footholds.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var film:Variant=game.film
	await settle(10,Vector3(-.738864,-1.38,.962573),30.)
	if not check(game.ledge==10 and p.is_on_floor() and game.native_label.text.contains("鏡頭頂"),"real lower corner from the slow Web run"):return
	await stand_jump(.55)
	if not check(p.position.y>7.9 and game.native_label.text.contains("相機頂"),"up onto lens"):return
	var before:=game.elapsed
	await stand_jump(1.)
	if not check(p.position.y>8.14 and game.native_label.text.contains("滑板"),"up onto camera"):return
	if not check(game.dispatch.event.get("kind")=="camera" and game.flight_cue(false).contains("留影"),"develop a shot on recovering from the low shelf"):return
	if not check(not film.postcard.is_empty() and film.postcard.time>before and film.postcard.time<game.elapsed,"keep a real airborne frame from this jump"):return
	var apex:Dictionary=film.postcard
	var peak:=0.
	var found:=false
	for v:Dictionary in film.recent:
		if v.time<before:continue
		peak=maxf(peak,v.body.origin.y)
		if is_same(apex,v):found=true
	if not check(found and is_equal_approx(apex.body.origin.y,peak),"share the existing peak pose, do not replace it with a rendered frame"):return
	if not check(not game.airmail.count and game.dispatch.count()==0 and game.dispatch.bonus()==0 and game.dispatch.finish_at<0.,"no fabricated streak or stamp"):return
	if not check(not game.dispatch.voice.playing,"muted shutter is silent"):return
	var paper:=game.dispatch.get("print_card") as MeshInstance3D
	if not check(paper!=null and paper.is_visible_in_tree(),"the camera spits a card"):return
	var shot:=paper.global_transform
	game.toggle_pause()
	var seconds:=game.elapsed
	var foot:=p.global_transform
	var lens:=game.camera.global_transform
	var save:=FileAccess.get_file_as_bytes(course_test_save)
	var marks:=game.dispatch.earned
	var recent:=game.film.recent.size()
	await frames(10)
	if not check(game.elapsed==seconds and paper.global_transform==shot,"paper and run clock stop on pause"):return
	game.web_command(["film","postcard",1.,true])
	if not check(film.active and film.photograph and film.title.contains("留影") and not paper.is_visible_in_tree(),"player initiated still, no floating camera in the actual photo"):return
	var angle:=game.camera.global_transform
	var pose:=p.model.global_transform
	await frames(10)
	if not check(film.cursor==0. and p.model.global_transform==pose and pose.origin.is_equal_approx(apex.body.origin),"motionless pose at jump apex"):return
	game.web_command(["film","postcard",1.,false])
	if not check(game.camera.global_transform!=angle and pose.origin.is_equal_approx(p.model.global_position),"different view of exactly the same jump"):return
	game.web_command(["film","recent",.5,false])
	if not check(film.active and not film.photograph and film.duration()>0.,"ordinary recent replay still available"):return
	game.web_command(["film_close"])
	if not check(not film.active and not film.photograph and p.global_transform==foot and game.camera.global_transform.is_equal_approx(lens),"restore live body and camera"):return
	if not check(paper.is_visible_in_tree() and paper.global_transform.is_equal_approx(shot),"restore paper in progress"):return
	if not check(game.elapsed==seconds and game.film.recent.size()==recent and game.dispatch.earned==marks and save==FileAccess.get_file_as_bytes(course_test_save),"photo never changes clock, score, recording or save"):return
	var key:=InputEventKey.new()
	key.pressed=true
	key.physical_keycode=KEY_I
	game._input(key)
	if not check(film.active and film.photograph,"native postcard shortcut"):return
	game._input(key)
	if not check(not film.active,"close native postcard shortcut"):return
	game.toggle_pause()
	await frames(520)
	if not check(is_same(film.postcard,apex) and film.recent.front().time>apex.time and not paper.is_visible_in_tree(),"one photo persists after rolling history expires"):return
	await stand_jump(0.)
	if not check(is_same(film.postcard,apex) and game.dispatch.event.is_empty(),"no new card on a repeat"):return
	game.start_run()
	await frames(12)
	if not check(film.postcard.is_empty() and not film.begin("postcard",1.,true,[]),"new ascent has no prior postcard"):return
	p.reset_at(Land.ROUTE[10]+Vector3.UP*.6)
	await frames(40)
	if not check(game.ledge==10 and film.postcard.is_empty(),"falling or being placed on the camera earns nothing"):return
	await stand_jump(0.)
	if not check(film.postcard.is_empty(),"no credit for hopping on the top"):return
	# A real keyboard-to-body jump can coincide with a third flight.
	# Preserve the card, leave the sky and the audio to the formation.
	await settle(9,Vector3.UP*.5,0.)
	game.airmail.count=2
	game.airmail.deadline=game.elapsed+2.5
	game.face_target()
	if not await leap(10,Vector3.ZERO,false):return
	if not check(game.airmail.count==3 and not game.airmail.launch.is_empty() and not film.postcard.is_empty(),"keyboard flight preserves both rewards"):return
	if not check(game.dispatch.event.is_empty() and game.flight_cue(false).contains("留影"),"formation gets the stage"):return
	game.show_intro()
	if not check(film.postcard.is_empty() and not paper.is_visible_in_tree(),"leave discards the shot"):return
	# A ledge pull cancels the original flight.
	await settle(10,Vector3(0,-1.32,1.24),30.)
	film.jump(game.elapsed,false,10)
	film.grip(game.elapsed)
	p.reset_at(Land.ROUTE[10]+Vector3.UP*.6)
	await frames(40)
	if not check(film.postcard.is_empty(),"a pull-up cannot earn a photo"):return
	game.practice_unlocks|=1<<6
	game.start_run(6)
	if not check(game.practice_start==6,"enter unlocked keyboard practice"):return
	await frames(8)
	p.reset_at(Land.ROUTE[10]+Vector3(0,-1.32,1.24).rotated(Vector3.UP,deg_to_rad(30.)))
	await frames(24)
	await stand_jump(.55)
	await stand_jump(1.)
	if not check(p.position.y>8.14 and game.ledge==10 and film.postcard.is_empty(),"practice climbing remains separate"):return
	print("PASS camera recovery photograph, cue, two angles, pause, replay, isolation and restart")
	game.free()
	quit()
