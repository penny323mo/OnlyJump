extends "res://tests/route.gd"

class RunWithSound extends Game:
	var played: Array[AudioStream]=[]
	func play_sound(stream: AudioStream,pitch:=1.,level:=-9.) -> void:
		if not muted:played.append(stream)
		super.play_sound(stream,pitch,level)

# Stop the mixer even on a failed assertion. A later check cannot mask it.
var failed:=false
func check(ok: bool,message: String)->bool:
	if not ok:
		failed=true
		printerr("FAIL ",message)
	return ok

func arrive(margin: float, mask: int, drill:=false, restore:=false, quiet:=false) -> AudioStream:
	var scene:=game as RunWithSound
	game.muted=quiet
	game.start_run(18 if drill else 0)
	game.resumed_ascent=restore
	var ship:=game.dispatch
	ship.earned=mask
	ship.land(18,10.)
	ship.jump(18,11.,Land.ROUTE[18],true,true)
	game.elapsed=ship.finish_at-margin
	game.ledge=23
	game.player.position=Land.ROUTE[24]
	scene.played.clear()
	game.on_landing(24,.72)
	game.on_landing(24,.72)
	if not check(game.phase=="won" and ship.result.contains("趕上")==bool(margin>=0.) and ship.result.contains("齊章金旗")==bool(mask==15),"score is unchanged "+ship.result):return null
	if not check(not ship.voice.playing and scene.played.size()==(0 if quiet else 1),"one finish, countdown stops"):return null
	if quiet:
		check(not game.audio.playing and not game.footfall.playing,"silent landing")
		return null
	if not check(game.audio.playing and game.audio.stream==scene.played[0] and game.audio.stream.get_length()<=1.45,"short original voice"):return null
	print("Finish ",ship.result," ",game.audio.stream.resource_path," ",game.audio.volume_db)
	return game.audio.stream

func check_arrivals()->void:
	var scene:=RunWithSound.new()
	game=scene
	game.record_path=course_test_save
	root.add_child(game)
	game.practice_unlocks|=1<<18
	var late:=arrive(-.03,0,true)
	var aboard:=arrive(.58,0,true)
	var gold:=arrive(.13,15)
	if not check(late and aboard and gold and late!=aboard and aboard!=gold and late!=gold,"late, caught and four-stamp flag each have a different ending"):return
	if not check(arrive(0.,3)==aboard and arrive(.001,7)==aboard and arrive(-.001,7)==late,"same sign as the unrounded clock at the line"):return
	if not check(arrive(-.57,15)==late,"do not celebrate a catch for a late four-stamp run"):return
	if not check(arrive(.47,3,false,true)==aboard,"resumed catch"):return
	arrive(.24,15,false,false,true)
	game.muted=false
	game.start_run()
	if not check(not game.audio.playing and game.dispatch.result.is_empty() and game.dispatch.arrival.is_empty(),"replay and reset do not leak the previous arrival"):return
	game.elapsed=60.
	scene.played.clear()
	game.on_landing(24,0.)
	if not check(scene.played==[Game.SUMMIT_SOUND] and game.dispatch.result.is_empty() and game.dispatch.arrival.is_empty(),"ordinary completion remains unchanged"):return
	game.start_run()
	if not check(not game.audio.playing,"starting again stops the finish sound"):return

func run()->void:
	check_arrivals()
	game.show_intro()
	await frames(18)
	game.free()
	if not failed: print("PASS three audible endings, exact race sign, silent mode and ordinary summit")
	quit(1 if failed else 0)
