extends "res://tests/route.gd"

func formation(id: int, event:=false) -> AudioStream:
	game.start_run()
	game.ledge=id-1
	game.player.position=Land.ROUTE[id]
	var mail:=game.airmail
	mail.count=5
	mail.deadline=3.
	mail.takeoff(0.,game.player.position.y-.82)
	if event: game.dispatch.jump(id-1,0.,Land.ROUTE[id-1],true,true)
	if id==23: game.dispatch.finish_at=2.5
	game.elapsed=.66
	game.on_landing(id,0.)
	return game.audio.stream if game.audio.playing else null

func test_flight() -> bool:
	var d:=game.dispatch
	var notes:=[]
	for extra in 4:
		game.start_run()
		d.earned=(1<<extra)-1
		d.land(18,1.)
		d.advance(4.,Land.ROUTE[18])
		if not check(not d.voice.playing,"no score before takeoff"):return false
		d.jump(18,5.,Land.ROUTE[18],true,true)
		var horn:=d.voice.stream
		if not check(horn==d.FERRY_SOUND and d.finish_at==20.+extra,"same horn and deadline"):return false
		d.advance(5.7,Land.ROUTE[19])
		if not check(d.voice.stream==horn,"let horn finish"):return false
		for i in range(1,d.duration()-3):
			var point:=19
			if extra==3:
				if i>=3:point=21
				if i>=5:point=23
			if i in [1,3,5]: d.land(point,5.+i-.1,Land.ROUTE[point])
			d.advance(5.+i+.02,Land.ROUTE[point])
			var phrase:=d.voice.stream
			if not check(d.voice.playing and phrase!=horn and phrase!=d.TICK_SOUND and phrase.get_length()<1.,"a short response at "+str(i)):return false
			var tick:=d.duration()-i
			var part:=2 if tick<=6 or point==23 else (1 if tick<=10 or point==21 else 0)
			var index:=part*2+(i-1)%2
			if index==notes.size(): notes.append(phrase)
			if not check(phrase==notes[index] and notes.count(phrase)==1,"answer urgency follows time and progress"):return false
			d.voice.stop()
			d.advance(5.+i+.15,Land.ROUTE[point])
			if not check(not d.voice.playing,"never replay the same beat"):return false
		if not check(notes.size()==6,"three calls and three answers"):return false
		for i in [3,2,1]:
			d.advance(d.finish_at-i+.04,Land.ROUTE[23])
			if not check(d.voice.stream==d.TICK_SOUND and d.last_tick==i,"reserve final countdown"):return false
		d.land(24,d.finish_at-.5,Land.ROUTE[24])
		if not check(not d.voice.playing and not d.result.is_empty(),"finish silences dispatch"):return false
		print("Chase ",d.duration()," seconds, phrases ",d.duration()-4)
	return true

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var flight:=test_flight()
	var sounds:=[]
	for id in [3,6,12,18]:
		var clip:=formation(id)
		if not check(clip!=null and not sounds.has(clip) and clip.get_length()<1.,"district sound "+str(id)):return
		sounds.append(clip)
	if not check(flight,"clocked chase"):return
	if not check(not formation(12,true) and game.dispatch.earned==4,"stamp takes priority over simultaneous formation"):return
	if not check(not formation(7) and game.dispatch.beat_end>game.elapsed,"keep the rhythm cue distinct"):return
	if not check(not formation(23) and game.airmail.best==6,"keep the countdown clear"):return
	game.start_run()
	var d:=game.dispatch
	d.land(18,1.)
	d.jump(18,2.,Land.ROUTE[18],true,true)
	d.advance(3.1,Land.ROUTE[19])
	game.toggle_pause()
	if not check(not d.voice.playing,"pause ends current phrase"):return
	game.toggle_pause()
	d.advance(3.2,Land.ROUTE[19])
	if not check(not d.voice.playing,"resume waits for a new beat"):return
	game.web_command(["mute"])
	d.advance(4.1,Land.ROUTE[20])
	game.web_command(["mute"])
	d.advance(4.2,Land.ROUTE[20])
	if not check(not d.voice.playing,"muted beat never catches up"):return
	d.advance(5.1,Land.ROUTE[4])
	if not check(not d.voice.playing,"no festive music on a missed climb"):return
	d.advance(6.1,Land.ROUTE[20])
	if not check(d.voice.playing,"return to a live chase"):return
	game.interrupt_run()
	if not check(not d.voice.playing,"background ends the phrase"):return
	game.start_run()
	d.advance(7.1,Land.ROUTE[21])
	if not check(not d.voice.playing,"no stale score on restart"):return
	game.show_intro()
	# Let the mixer retire the stopped playback instances before shutdown.
	await frames(18)
	print("PASS four district calls, live chase phrasing, interruption and countdown priority")
	game.free()
	quit()
