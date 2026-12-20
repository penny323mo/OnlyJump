extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	game.on_landing(12,0.)
	await frames(3)
	game.player.reset_at(Land.ROUTE[15]+Vector3.UP*.38)
	await frames(30)
	var d:=game.dispatch
	if not check(game.ledge==15 and d.cue(15,game.elapsed).contains("鋼樑"),"barrel gives a precision challenge"):return
	game.face_target()
	if not await leap(16,Vector3.ZERO,false):return
	game.toggle_pause()
	if not check(d.earned==d.HARBOUR and game.film.available_stamps()==0,"instant pause awards the stamp but cannot offer a pre-breach clip"):return
	game.web_command(["film","stamp-8",1.,false])
	if not check(not game.film.active,"reject a stamp without its actual breach frames"):return
	game.toggle_pause()
	await frames(15)
	if not check(d.bonus()==1 and d.event.get("kind")=="whale" and game.film.moment.contains("鯨"),"real centred steel landing calls the whale"):return
	var whale:=d.get("whale") as MeshInstance3D
	if not check(whale and whale.is_visible_in_tree() and not whale.get_aabb().size.is_zero_approx(),"whale appears on the successful landing"):return
	var start:=whale.global_transform
	game.toggle_pause()
	await frames(8)
	if not check(whale.global_transform==start,"no drifting when paused"):return
	game.toggle_pause()
	await frames(32)
	if not check(whale.global_transform!=start and whale.visible and d.bonus()==1,"animated breach with one award"):return
	if not check(game.film.available_stamps()==d.HARBOUR,"ticket becomes playable during the real breach"):return
	game.face_target()
	if not await leap(17,Vector3.ZERO,false):return
	await frames(74)
	if not check(not whale.visible and d.bonus()==1,"leave the lane and finish the movement"):return
	# A later headline and a complete turnover of the recent buffer must not
	# displace the one-off breach from the ticket.
	game.film.mark("另一跳",game.elapsed)
	await frames(507)
	game.toggle_pause()
	var clock:=game.elapsed
	var camera:=game.camera.global_transform
	var save:=FileAccess.get_file_as_bytes(course_test_save)
	game.web_command(["film","stamp-8",1.,false])
	if not check(game.film.active and game.film.title=="鋼樑鯨躍" and game.film.duration()>3.,"ticket retains the full breach after rolling buffer expires"):return
	game.film.advance(2.2)
	if not check(whale.visible and whale.scale.x>.8,"actual whale in recorded camera shot"):return
	game.web_command(["film_close"])
	if not check(not whale.visible and d.bonus()==1 and game.elapsed==clock and game.camera.global_transform.is_equal_approx(camera) and game.phase=="paused","closing stamp film restores the live pose and timer"):return
	if not check(FileAccess.get_file_as_bytes(course_test_save)==save,"a ticket replay cannot write to the bookmark"):return
	game.web_command(["film","highlight",1.,false])
	if not check(game.film.title=="另一跳","other highlights still work"):return
	game.web_command(["film_close"])
	game.start_run()
	await frames(12)
	game.toggle_pause()
	game.web_command(["film","stamp-8",1.,false])
	if not check(not game.film.active,"never present a stale ticket as the current clip"):return
	game.start_run()
	# Distances are to the nearest painted edge, not to the centre.
	for trial in [[.68,0.,"13 cm · 向右修正"],[-.68,0.,"13 cm · 向左修正"],
			[0.,.365,"8 cm · 收短助跑"],[0.,-.365,"8 cm · 加多一步"],
			[.58,.325,"5 cm · 收短助跑"],[0.,.286,"1 cm · 收短助跑"]]:
		d.jump(15,1.,Land.ROUTE[15],true,true)
		d.land(16,2.,Land.ROUTE[16]+Vector3(trial[0],0.,trial[1]))
		if not check(d.cue(16,2.1)=="差 "+trial[2] and d.bonus()==0 and d.event.is_empty(),"yellow miss %s got '%s'"%[trial,d.cue(16,2.1)]):return
		if not check(d.cue(16,4.2)=="" and d.cue(17,2.1)=="","no stale guidance"):return
		d.land(15,2.3)
		if not check(d.cue(16,2.4)=="","a new landing clears the miss"):return
	d.jump(15,1.,Land.ROUTE[15],true,false)
	d.land(16,2.,Land.ROUTE[16]+Vector3(.549,0.,.284))
	if not check(d.earned==d.HARBOUR and d.cue(16,2.1).contains("鯨"),"inside two edges still awards the whale"):return
	game.start_run()
	for miss: float in [-.68,.68,.0]:
		d.jump(15,10.,Land.ROUTE[15],true,true)
		if miss==0.:d.cancel_attempt()
		game.player.position=Land.ROUTE[16]+Vector3.RIGHT*miss
		game.on_landing(16,.4)
		if not check(d.bonus()==0,"outside the paint or interrupted approach"):return
	d.jump(15,12.,Land.ROUTE[15],true,true)
	d.jump(15,12.1,Land.ROUTE[15],false,true)
	game.on_landing(16,.4)
	if not check(d.bonus()==0 and d.cue(16,game.elapsed)=="","air action cannot redeem the precision landing"):return
	for known in [3,7]:
		game.start_run()
		d.earned=known
		for i in 2:
			d.jump(15,game.elapsed,Land.ROUTE[15],true,true)
			game.player.position=Land.ROUTE[16]
			game.on_landing(16,.4)
		if not check(d.bonus()==3 and d.earned==(known|8),"replace one missed action, never four seconds"):return
		if not check(d.reward.contains("齊章")==(known==7),"all-four distinction"):return
		d.land(18,2.)
		d.jump(18,3.,Land.ROUTE[18],true,false)
		d.advance(4.,Land.ROUTE[19])
		var badge:=d.get("pennant") as MeshInstance3D
		if not check(badge and badge.is_visible_in_tree()==(known==7) and d.finish_at==21.,"pennant needs four awards, same clock"):return
		d.land(24,19.)
		if not check(d.result.contains("齊章")==(known==7),"summit distinguishes a full set"):return
	game.start_run(12)
	if not check(game.practice_start==12 and not d.enabled and not whale.visible,"no effects in the middle practice section"):return
	# Exercise all four windows with the real sampler. No per-render-frame
	# history is retained and later repeats must not grow the collection.
	var film:=game.film
	for id: int in [d.STAMPS,d.MUSIC,d.MOTOR]:
		film.reset()
		film.capture(.05)
		film.capture(.10)
		film.keep_stamp(id,"between samples",.11)
		film.capture(.115)
		if not check(film.available_stamps()==0,"two pre-landing poses alone do not make a highlight"):return
		if not check(not film.begin("stamp-"+str(id),1.,false,[]),"direct requests also wait for the landing"):return
		film.capture(.15)
		if not check(film.available_stamps()==id,"first actual landing sample unlocks the shot"):return
	film.reset()
	for i in range(1,901):
		var t:=i*.05
		if i%200==0:
			var bit:=1<<int(i/200.-1.)
			film.keep_stamp(bit,"first",t)
			film.keep_stamp(bit,"again",t)
		film.capture(t)
	var allocated:=0
	for entry in film.stamp_clips.values():
		if not check(entry.label=="first" and entry.frames.size()>=25,"first moment retained for each stamp"):return
		allocated+=entry.frames.size()
	print("Four stamp clips retain ",allocated," shared samples")
	if not check(film.available_stamps()==d.FULL_SET and allocated<=400,"finite samples across the whole set"):return
	game.show_intro()
	if not check(film.stamp_clips.is_empty(),"main menu releases all stamp poses"):return
	print("PASS harbour precision, animated whale, missed lane, full set and capped catch-up")
	game.free()
	quit()
