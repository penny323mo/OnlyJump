extends "res://tests/route.gd"

class ObservedRun extends "res://game/ascent.gd":
	var shown:=-1
	var announcements:=0
	func update_hud() -> void:
		super.update_hud()
		if player.jump_count!=shown:
			shown=player.jump_count
			announcements+=1

func run() -> void:
	var scene:=ObservedRun.new()
	game=scene
	game.record_path=course_test_save
	root.add_child(game)
	game.start_run()
	await frames(16)
	game.hud_clock=0.
	var before:=scene.announcements
	game.web_command(["jump"])
	if not check(scene.announcements==before,"input request is not takeoff"):return
	await frames(1)
	if not check(scene.shown==1 and scene.announcements==before+1 and game.player.velocity.y>6.,"publish a true takeoff in the same physics tick"):return
	var normal:=game.audio.stream
	if not check(normal and normal!=game.JUMP_SOUND and game.audio.playing,"ordinary push has its own audible cue"):return
	game.web_command(["jump"])
	await frames(3)
	if not check(scene.announcements==before+1 and game.audio.stream==normal,"no new event for a rejected mid-air request"):return
	game.toggle_pause()
	if not check(silent(),"pause silences jump and impact"):return
	game.start_run()
	await frames(12)
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-1.])
	await frames(13)
	game.web_command(["jump"])
	await frames(1)
	if not check(scene.shown==1 and game.player.air_speed>game.player.WALK_SPEED and game.audio.stream!=normal,"accelerated takeoff has a different sound"):return
	var fast:=game.audio.stream
	game.interrupt_run()
	if not check(silent(),"background silences every run voice"):return
	game.start_run()
	game.player.reset_at(Land.ROUTE[2]+Vector3.UP*.1)
	await frames(16)
	game.face_target()
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-1.])
	await frames(12)
	game.web_command(["sprint",false])
	game.web_command(["jump"])
	await frames(1)
	if not check(game.ledge==2 and game.player.air_speed>game.player.WALK_SPEED+.1 and game.audio.stream==fast,"released sprint retains takeoff velocity and sound"):return
	if not check(game.sprinted_from_table,"coach recognises the same fast takeoff after releasing sprint"):return
	game.start_run()
	if not check(not game.sprinted_from_table,"new run resets the demonstration"):return
	await frames(15)
	game.web_command(["sprint",true])
	game.web_command(["jump"])
	await frames(1)
	if not check(game.audio.stream==normal,"holding sprint while stationary isn't a run-up"):return
	game.start_run()
	if not check(silent(),"restart clears outstanding samples"):return
	var clips: Array=[normal,fast]
	var d:=game.dispatch
	d.land(2,1.)
	d.jump(2,1.1,Land.ROUTE[2],true,false)
	d.advance(1.3,d.stamp_at(0)-Vector3.UP*.66)
	clips.append(d.voice.stream)
	d.land(7,3.)
	d.advance(3.01,Land.ROUTE[7])
	clips.append(d.voice.stream)
	d.land(11,4.)
	d.jump(11,4.1,Land.ROUTE[11],true,true)
	clips.append(d.voice.stream)
	d.land(12,4.75)
	clips.append(d.voice.stream)
	d.jump(15,6.,Land.ROUTE[15],true,true)
	d.land(16,6.6,Land.ROUTE[16])
	clips.append(d.voice.stream)
	d.land(18,8.)
	d.jump(18,8.5,Land.ROUTE[18],true,true)
	clips.append(d.voice.stream)
	d.advance(d.finish_at-2.97,Land.ROUTE[21])
	clips.append(d.voice.stream)
	for clip: AudioStream in clips:
		if not check(clip and clips.count(clip)==1 and clip.get_length()<=1.6,"short distinct motion and event samples"):return
		print("cue ",clip.resource_path," ",snappedf(clip.get_length(),.001))
	game.web_command(["mute"])
	d.advance(d.finish_at-1.97,Land.ROUTE[22])
	game.on_jump(false,true)
	if not check(silent() and d.last_tick==2,"mute keeps time without residual sounds"):return
	game.web_command(["mute"])
	d.advance(d.finish_at-1.9,Land.ROUTE[22])
	if not check(silent(),"unmute does not replay an old tick"):return
	d.advance(d.finish_at-.9,Land.ROUTE[23])
	if not check(d.voice.playing and d.last_tick==1,"new tick plays once"):return
	game.show_intro()
	if not check(silent(),"back to menu is silent"):return
	await frames(18)
	print("PASS true takeoff receipt, two pushes, seven event cues, no stale or interrupted sound")
	game.free()
	quit()

func silent() -> bool:
	return not (game.audio.playing or game.footfall.playing or game.stride_audio.playing or game.dispatch.voice.playing)
