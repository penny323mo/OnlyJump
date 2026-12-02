extends "res://tests/stance.gd"

var contacts: Array[float]=[]
var expected_ledge: int

func drop(id: int, height: float) -> bool:
	expected_ledge=id
	contacts.clear()
	game.player.reset_at(game.art.stop_position(id)+Vector3.UP*height)
	for i in 100:
		await frames(1)
		if not contacts.is_empty(): return true
	return check(false,"no landing on "+game.art.stop_name(id))

func torso_height() -> float:
	var p:=game.player
	var torso: MeshInstance3D=p.costumes.parts["Torso"]
	return torso.to_global(torso.get_aabb().get_center()).y-p.position.y

func check_buffered_rebound(ability: String) -> bool:
	game.start_run()
	var p := game.player
	await frames(15)
	p.equip(ability)
	game.web_command(["jump"])
	for tick in 60:
		await frames(1)
		if p.velocity.y<0. and p.position.y<.28:break
	if not check(not p.is_on_floor() and p.position.y>.12 and p.velocity.y<-4.,
		"tap while the soles are still in the air"):return false
	game.web_command(["jump"])
	var touched_down := false
	for tick in 12:
		await frames(1)
		if p.is_on_floor():
			touched_down = true
		if p.jump_count==2:break
	if not check(touched_down and p.jump_count==2 and not p.is_on_floor() and p.velocity.y>4.,
		"a late tap rebounds after touching down with "+ability):return false
	return check(p.ability==ability and p.hook.time_left==0. and p.stunt_time==0. and
		(ability!="double" or p.double_charges==p.MAX_DOUBLE_CHARGES),
		"only a ground jump fires, leaving the equipped power untouched")

func check_double_jump_beyond_the_rim() -> bool:
	game.start_run()
	var p := game.player
	p.reset_at(Land.ROUTE[0]+Vector3(5.00,.42,0.))
	p.equip("double")
	await frames(10)
	if not check(not p.is_on_floor() and p.position.y>0. and p.position.y<.28 and p.velocity.y<0.,
		"near roof height but outside the roof footprint"):return false
	game.web_command(["jump"])
	await frames(2)
	return check(p.jump_count==1 and p.double_charges==p.MAX_DOUBLE_CHARGES-1 and p.velocity.y>5.,
		"late double jump still saves a fall beyond the rim")

func check_rooftop_ambience() -> bool:
	var ambience := game.rooftop_ambience
	game.muted=false
	game.start_run()
	await frames(6)
	if not check(ambience.active and ambience.street.volume_db>ambience.wind.volume_db+15.,
		"street sound leads at the starter roof"):return false
	for voice in [ambience.street,ambience.wind]:
		var loop := voice.stream as AudioStreamWAV
		if not check(loop.loop_mode==AudioStreamWAV.LOOP_FORWARD and loop.loop_end>0 and absf(loop.get_length()-14.)<.03,
			"both beds use a whole fourteen-second loop"):return false
	game.player.reset_at(game.art.stop_position(23))
	await frames(2)
	if not check(ambience.wind_mix>0. and ambience.wind_mix<.4,"rising into the wind eases rather than cuts"):return false
	await frames(95)
	if not check(ambience.wind.volume_db>ambience.street.volume_db+10.,"wind leads near the summit"):return false
	game.toggle_pause()
	if not check(not ambience.active,"pause stops both beds"):return false
	game.toggle_pause()
	await frames(3)
	if not check(ambience.active,"resume starts the local mix"):return false
	game.web_command(["mute"])
	await frames(2)
	if not check(not ambience.active,"mute keeps both tracks silent during play"):return false
	game.web_command(["mute"])
	await frames(2)
	game.interrupt_run()
	if not check(not ambience.active,"tab interruption silences both beds"):return false
	game.show_intro()
	return check(not ambience.active,"the menu keeps the beds stopped")

func run() -> void:
	game=Game.new()
	var fixture:="user://onlyjump-impact-%s.cfg"%OS.get_process_id()
	game.record_path=fixture
	root.add_child(game)
	game.best=100
	game.muted=false
	game.start_run()
	game.player.landed.connect(func(id: int,strength: float):
		if id==expected_ledge: contacts.append(strength))
	cache_soles()
	await frames(30)
	if not check(game.footfall.stream==null,"spawn is quiet"):return
	if not await drop(2,.22):return
	var soft:=contacts[0]
	var quiet:=game.footfall.volume_db
	if not check(soft>0 and game.footfall.stream==preload("res://audio/land-wood.wav"),"small drop on the table plays wood without a jump"):return
	if not await drop(2,3.3):return
	if not check(contacts[0]>soft+.7 and game.footfall.volume_db>quiet+8.,"a higher fall makes a stronger impact"):return
	await frames(3)
	var crouched:=torso_height()
	if not check(game.player.stance.compression>.10,"heavy landing compresses the legs"):return
	for side in SIDES:
		var gaps:=clearances(side)
		if not check(not gaps.is_empty() and gaps.min()>-.025 and gaps.max()<.035 and ankle_connected(side),"feet stay planted through compression"):return
	await frames(24)
	if not check(torso_height()>crouched+.065 and is_zero_approx(game.player.stance.compression) and contacts.size()==1,"torso recovers without repeated landings"):return
	if not await drop(16,1.):return
	if not check(game.footfall.stream==preload("res://audio/land-metal.wav"),"girder plays metal"):return
	game.web_command(["jump"])
	await frames(2)
	if not check(game.player.velocity.y>4 and not game.player.is_on_floor() and is_zero_approx(game.player.stance.compression),"immediate jump releases the landing pose"):return
	if not await drop(1,1.):return
	if not check(game.footfall.stream==preload("res://audio/land-fabric.wav"),"footstool plays fabric"):return
	game.web_command(["mute"])
	if not await drop(2,2.):return
	if not check(not game.footfall.playing and game.footfall.stream==preload("res://audio/land-fabric.wav") and game.player.stance.compression>0,"mute silences landing audio and keeps the pose"):return
	for ability in ["","double","hook"]:
		if not await check_buffered_rebound(ability):return
	if not await check_double_jump_beyond_the_rim():return
	if not await check_rooftop_ambience():return
	print("PASS rooftop ambience follows height, mute, pause and interruption")
	print("PASS buffered landing rebound keeps the double jump and unused hook charges")
	print("PASS surface sounds, impact strength, planted landing compression and immediate rebound")
	game.free()
	DirAccess.remove_absolute(fixture)
	quit()
