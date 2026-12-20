extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var post:=game.dispatch
	var berth:=post.ship.global_transform
	var propeller:=post.propeller.transform
	await frames(12)
	if not check(post.ship.is_visible_in_tree() and not post.pennant.visible and not post.ship.global_transform.is_equal_approx(berth)
			and not post.propeller.transform.is_equal_approx(propeller),"live ship waiting on the title"):return
	if not check(post.event.is_empty() and not post.voice.playing and post.finish_at<0. and not post.enabled
			and not post.ready_to_race and game.elapsed==0.,"no score or running clock on the title"):return
	game.start_run()
	await frames(10)
	if not check(not post.ship.is_visible_in_tree() and post.event.is_empty() and post.ship.scale.is_equal_approx(Vector3.ONE),"leave title ship behind on normal ascent"):return
	if not check(not game.film.begin("finish",1.,false,[]),"no finish film before an actual result"):return
	for id in [1,2]:
		game.face_target()
		if not await leap(id,Vector3.ZERO,false):return
		await frames(9)
	if not check(post!=null and post.stamps[0].is_visible_in_tree() and post.bonus()==0,"first table landing opens the three postmarks"):return
	if not check(post.find_children("*","CollisionObject3D").is_empty(),"event art cannot block or carry the runner"):return
	game.face_target()
	if not await leap(3,Vector3.ZERO,false):return
	await frames(12)
	if not check(post.bonus()==1 and game.airmail.count==3 and game.airmail.visible,"actual flight through stamps and existing plane reward"):return
	if not check(game.film.available_stamps()==post.STAMPS,"postage film follows the actual pickup"):return
	if not check(game.film.moment.contains("紙飛機") and game.film.moment.contains("郵章"),"shared landing keeps both highlights"):return
	game.remember_foothold()
	if not check(game.resume_point.get("ledge")==3,"safe TV bookmark after first stamp"):return
	game.start_run(0,true)
	await frames(12)
	if not check(game.resumed_ascent and post.enabled and post.earned==0 and game.film.available_stamps()==0 and game.ledge==3,"cold resume keeps the foothold, not a previous ticket"):return
	for id in [2,7,18]:
		game.start_run()
		game.player.reset_at(game.art.stop_position(id)+Vector3.UP*.12)
		await frames(22)
		game.remember_foothold()
		if not check(game.resume_point.get("ledge")==id,"safe dispatch departure "+str(id)):return
		game.start_run(0,true)
		await frames(12)
		if not check(not post.event.is_empty() and post.earned==0 and post.finish_at<0.,"rearm departure after cold resume "+str(id)):return
	game.start_run()
	game.player.reset_at(game.art.stop_position(7)+Vector3.UP*.12)
	await frames(22)
	if not check(post.notes[0].is_visible_in_tree() and post.beat_end>game.elapsed,"stereo starts a visible musical phrase"):return
	game.face_target()
	if not await leap(8,Vector3.ZERO,false):return
	await frames(7)
	game.face_target()
	if not await leap(9,Vector3.ZERO,false):return
	if not check(post.bonus()==1,"beat phrase needs stereo, record and keyboard"):return
	await frames(4) # Let the 20 Hz recorder sample the newly earned landing.
	if not check(game.film.available_stamps()==post.MUSIC,"music clip is independent of previous runs"):return
	game.start_run()
	game.player.reset_at(Land.ROUTE[11]+Vector3.UP*.15)
	await frames(13)
	game.face_target()
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-.90])
	await frames(15)
	game.web_command(["jump"])
	await frames(14)
	if not check(post.cars[0].is_visible_in_tree() and post.cars[1].is_visible_in_tree(),"racing pair only from skateboard sprint"):return
	game.web_command(["stick",0.,0.])
	game.web_command(["sprint",false])
	await frames(36)
	if not check(game.ledge==12 and post.bonus()==1,"real car landing awards a second"):return
	if not check(game.film.available_stamps()==post.MOTOR,"sprint jump saves the pair of cars"):return
	game.start_run()
	game.player.reset_at(Land.ROUTE[18]+Vector3.UP*.15)
	await frames(90)
	if not check(post.ship.is_visible_in_tree() and post.finish_at<0. and game.practice_unlocks & (1<<18),"the ship waits while reading the route"):return
	game.face_target()
	if not await leap(19,Vector3.ZERO,false):return
	await frames(12)
	if not check(post.finish_at>game.elapsed+13. and post.finish_at<game.elapsed+15.,"15-second flight starts on departure"):return
	if not check(game.flight_cue(true).contains("追飛船"),"active deadline is visible when a lower foothold needs help"):return
	var left: float=post.finish_at-game.elapsed
	var boat: Transform3D=post.ship.global_transform
	game.interrupt_run()
	await frames(35)
	if not check(is_equal_approx(left,post.finish_at-game.elapsed) and post.ship.global_transform==boat,"suspension freezes ship and timer"):return
	var saved:=FileAccess.get_file_as_bytes(course_test_save)
	game.web_command(["film","recent",.5,false])
	await frames(6)
	if not check(game.film.active and not post.ship.global_transform.is_equal_approx(boat),"rewind the race, not the gameplay state"):return
	game.web_command(["film_close"])
	if not check(post.ship.global_transform.is_equal_approx(boat) and saved==FileAccess.get_file_as_bytes(course_test_save) and is_equal_approx(post.finish_at-game.elapsed,left),"film restores race and preserves save"):return
	game.resume_run()
	var deadline: float=post.finish_at
	game.on_landing(18,0.)
	post.jump(18,game.elapsed,game.player.position,true,true)
	if not check(post.finish_at==deadline,"falling back cannot extend a race"):return
	game.elapsed=deadline+.25
	game.on_landing(24,0.)
	if not check(game.phase=="won" and post.result.contains("遲") and game.summit_times.best.splits[24]==roundi(game.elapsed*100.) and game.resume_point.is_empty(),"miss the ship but still set an official time"):return
	var original:=game.summit_times.best.duplicate(true)
	game.start_run(18)
	await frames(12)
	game.web_command(["jump"])
	await frames(10)
	if not check(post.finish_at>game.elapsed and post.bonus()==0,"final practice has the normal deadline"):return
	game.elapsed=post.finish_at-.12
	game.on_landing(24,0.)
	if not check(post.result.contains("趕上") and game.phase=="won" and game.summit_times.best==original,"practice can catch the flight without changing official results"):return
	game.start_run(0,false,Game.Challenge.PRECISION)
	game.on_landing(2,0.)
	if not check(post.event.is_empty() and post.bonus()==0 and post.result.is_empty(),"challenge has no delivery effects or leftover race"):return
	# Isolated rule checks for misses and retries in addition to the played jumps above.
	game.start_run()
	post.land(2,1.)
	post.jump(2,1.1,Land.ROUTE[2],true,false)
	for i in 4: post.advance(1.25,post.stamp_at(0)-Vector3.UP*.55)
	post.land(3,1.8)
	if not check(post.bonus()==0,"one stamp cannot count twice"):return
	if not check(post.cue(3,1.84).contains("郵章 1/2") and post.cue(4,1.84)=="" and post.cue(3,3.81)=="","local one-stamp feedback expires"):return
	post.jump(3,1.96,Land.ROUTE[3],true,false)
	if not check(post.cue(3,1.97)=="","no miss during the next jump"):return
	for n in [0,1,2,3]:
		post.reset(true)
		post.land(2,.5)
		post.jump(2,.6,Land.ROUTE[2],true,false)
		for i in n:post.advance(.71+i*.18,post.stamp_at(i)-Vector3.UP*.55)
		post.land(3,1.4)
		if n<2:
			if not check(post.cue(3,1.5).contains("郵章 %d/2"%n) and post.bonus()==0,"real count, no free stamp"):return
		else:
			if not check(post.cue(3,1.5).contains("+1 秒") and post.bonus()==1,"keep full award"):return
			post.land(2,4.)
			post.jump(2,4.1,Land.ROUTE[2],true,false)
			post.land(3,4.9)
			if not check(post.cue(3,5.)=="" and post.bonus()==1,"no miss on an earned stamp"):return
	post.reset(true)
	post.land(3,.2)
	if not check(post.cue(3,.3)=="","do not invent an attempt"):return
	post.land(2,.5)
	post.jump(2,.6,Land.ROUTE[2],true,false)
	post.cancel_attempt()
	post.land(3,1.5)
	if not check(post.cue(3,1.6)=="" and post.bonus()==0,"no false message after a cancelled flight"):return
	post.land(7,2.)
	post.land(9,3.)
	post.land(7,4.)
	post.land(8,6.)
	post.land(9,11.1)
	if not check(post.bonus()==0,"skipped turntable or late arrival do not score"):return
	post.land(7,11.2)
	post.land(8,11.3)
	post.land(7,11.5)
	post.land(9,11.9)
	if not check(post.bonus()==0,"returning to the speaker needs a fresh turntable beat"):return
	post.land(7,12.)
	post.land(8,13.)
	post.land(9,19.)
	post.land(7,20.)
	post.land(8,21.)
	post.land(9,23.)
	if not check(post.bonus()==1,"on-beat retry works once"):return
	for i in 3:
		post.land(11,24.)
		post.jump(11,24.5,Land.ROUTE[11],true,i!=0)
		if i==1:post.jump(11,24.6,Land.ROUTE[11],false,true)
		post.land(13 if i==2 else 12,25.)
	if not check(post.bonus()==1,"walking, a mid-air action or missing the car do not qualify"):return
	for i in 2:
		post.land(11,26.)
		post.jump(11,26.5,Land.ROUTE[11],true,true)
		post.land(12,27.)
	post.land(2,28.)
	post.jump(2,28.1,Land.ROUTE[2],true,false)
	for i in 3: post.advance(28.25+i*.16,post.stamp_at(i)-Vector3.UP*.55)
	post.land(3,28.9)
	post.land(18,31.)
	post.jump(18,32.,Land.ROUTE[18],true,false)
	if not check(post.bonus()==3 and post.finish_at==50.,"three different actions cap the advantage at three seconds"):return
	game.start_run()
	if not check(post.bonus()==0 and post.finish_at<0. and post.event.is_empty(),"restart clears the local challenge"):return
	var reel:=game.film
	for margin: float in [-.25,.12]:
		game.start_run()
		post.earned=post.FULL_SET if margin>0. else 0
		post.land(18,0.)
		post.jump(18,.5,Land.ROUTE[18],true,false)
		var end: float=post.finish_at-margin
		for i in 170: reel.capture(end-8.46+i*.05)
		var final_position: Vector3=reel.cast.model.global_position+Vector3.RIGHT*.08
		reel.cast.model.global_position=final_position
		post.land(24,end)
		reel.call("capture",end,post.result)
		var finish_save:=FileAccess.get_file_as_bytes(course_test_save)
		if not check(reel.begin("finish",.5,false,[]),"race clip available"):return
		if not check(reel.recent.size()<=reel.MAX_SAMPLES and reel.duration()>5.6 and reel.duration()<=5.81 and reel.call("caption").contains("追尾班飛船"),"five second run-in and short hold"):return
		reel.advance(2.*(reel.duration()-.81))
		if not check(reel.call("caption")!=post.result,"do not give the result before touchdown"):return
		reel.advance(.1)
		if not check(reel.call("caption")==post.result and reel.cast.model.global_position.is_equal_approx(final_position),"actual inter-sample finish shown with the correct result"):return
		reel.advance(3.)
		if not check(reel.call("caption")==post.result and reel.cursor==reel.duration() and reel.cast.model.global_position.is_equal_approx(final_position),"hold the same finish"):return
		reel.close()
		if not check(not reel.active and FileAccess.get_file_as_bytes(course_test_save)==finish_save,"finish film cannot change the save"):return
		reel.mark("之前的精彩一刻",end)
		game.phase="won"
		game.update_hud()
		var key:=InputEventKey.new()
		key.pressed=true
		key.physical_keycode=KEY_H
		game._input(key)
		if not check(reel.active and reel.title=="之前的精彩一刻","H still reaches the original native highlight after a race"):return
		key.physical_keycode=KEY_V
		game._input(key)
		if not check(not reel.active and game.native_label.text.contains("H · 精彩重播") and game.native_label.text.contains("V · 衝線重播"),"separate keyboard hints restored"):return
		game._input(key)
		if not check(reel.active and reel.decider,"main replay key opens the finish"):return
		game._input(key)
		if not check(game.phase=="won" and not reel.active,"return to results"):return
	game.start_run()
	if not check(not reel.begin("finish",1.,false,[]),"restart invalidates the finish"):return
	for edge in [[.001,"遲 <0.01 秒"],[0.,"準時"],[-.001,"早 <0.01 秒"],[-.12,"早 0.12 秒"],[.12,"遲 0.12 秒"]]:
		post.reset(true)
		post.land(18,0.)
		post.jump(18,.5,Land.ROUTE[18],true,false)
		post.land(24,post.finish_at+edge[0])
		if not check(post.result.contains(edge[1]) and post.result.contains("趕上")==bool(edge[0]<=0.),"unrounded race sign "+post.result):return
	print("PASS postmarks, rhythm, race cars, last flight, retries, loss, practice and replay")
	game.free()
	quit()
