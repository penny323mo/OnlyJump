extends "res://tests/branches.gd"

func standing_and_hanging() -> bool:
	game.start_run()
	await frames(8)
	game.web_command(["stick",.76,0.])
	await frames(10)
	var clip:=game.player.animations
	var phase:=clip.current_animation_position
	game.web_command(["hide"])
	await frames(9)
	if not check(clip.current_animation_position==phase,"interruption freezes the running stride"):return false
	game.web_command(["resume"])
	await frames(3)
	if not check(clip.active and clip.current_animation_position!=phase,"deliberate resume restarts gait playback"):return false
	game.start_run()
	await frames(8)
	game.player.equip("glide")
	game.web_command(["hide"])
	var clock:=game.elapsed
	var foot:=game.player.position
	var power:=game.player.ability_time
	game.web_command(["hide"])
	await frames(20)
	if not check(game.phase=="interrupted" and game.elapsed==clock and game.player.position==foot and
		game.player.ability_time==power and game.player.is_on_floor(),"repeated hide freezes a standing player"): return false
	game.web_command(["resume"])
	await frames(2)
	if not check(game.elapsed>clock,"standing timer resumes only on deliberate input"): return false

	game.start_run()
	game.player.reset_at(Land.ROUTE[12]+Vector3.BACK*.35)
	await frames(10)
	game.face_target()
	game.player.grab.rng.seed=1
	game.web_command(["sprint",true])
	game.web_command(["stick",0,-1])
	await frames(8)
	game.web_command(["jump"])
	await frames(4)
	game.web_command(["stick",0,0])
	game.web_command(["sprint",false])
	for tick in 120:
		await frames(1)
		if not game.player.grab.active: continue
		clock=game.elapsed
		foot=game.player.position
		var grip_time := game.player.grab.elapsed
		game.web_command(["hide"])
		game.web_command(["hide"])
		await frames(20)
		if not check(game.phase=="interrupted" and game.elapsed==clock and game.player.position==foot and
			game.player.grab.elapsed==grip_time and game.player.grab.active,"repeated hide freezes an actual grip"): return false
		game.web_command(["resume"])
		await frames(2)
		return check(game.elapsed>clock and game.player.grab.elapsed>grip_time,"post-interruption grip resumes deliberately")
	return check(false,"failed to reach girder grip fixture")

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.best=100
	game.muted=true
	game.touch_web=true
	if not await standing_and_hanging(): return
	game.start_run()
	await frames(6)
	var player:=game.player
	player.equip("double")
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-.5])
	game.web_command(["jump"])
	await frames(12)
	game.web_command(["hide"])
	var foot:=player.position
	var momentum:=player.velocity
	var elapsed:=game.elapsed
	var power:=player.ability_time
	var camera:=game.camera.global_transform
	var lift:=game.art.branches.lift
	var clock:=game.art.branches.clock
	if not check(game.phase=="interrupted" and not game.sprint and game.stick==Vector2.ZERO and not player.is_on_floor(),"interrupt airborne sprint and release both thumbs"):return
	game.web_command(["stick",0.,0.])
	game.web_command(["sprint",true])
	game.web_command(["look",.13,0.])
	game.web_command(["zoom",1.4])
	await frames(40)
	if not check(game.phase=="interrupted" and player.position==foot and player.velocity==momentum and game.elapsed==elapsed and player.ability_time==power and game.art.branches.clock==clock,"preparing the next input freezes motion, route clock and power time"):return
	if not check(not camera.is_equal_approx(game.camera.global_transform) and game.camera_distance<game.DEFAULT_CAMERA_REACH-.5,"the frozen view allows manual orbit and zoom"):return
	game.web_command(["hide"])
	if not check(not game.sprint and game.phase=="interrupted","second interruption releases a newly armed sprint"):return
	game.web_command(["jump"])
	await frames(2)
	if not check(game.phase=="playing" and player.jump_count==2 and player.double_charges==player.MAX_DOUBLE_CHARGES-1,"jump resumes with exactly one midair charge"):return
	await start_on(B.LIFT)
	await frames(145)
	var deck:=lift.position
	if not check(player.is_on_floor() and player.get_platform_velocity().length()>1.,"ride a moving basket before interruption"):return
	game.web_command(["hide"])
	await frames(60)
	if not check(lift.position==deck and game.phase=="interrupted","basket stays at the same point in its trip"):return
	game.web_command(["sprint",true])
	game.web_command(["stick",.5,0.])
	if not check(game.phase=="playing" and game.stick==Vector2(.5,0) and game.sprint,"the first steering sample resumes with the prepared sprint"):return
	await frames(2)
	if not check(lift.position!=deck and game.falls==0,"carrier continues without a fall"):return
	game.web_command(["hide"])
	game.web_command(["pause"])
	game.web_command(["hide"])
	game.web_command(["jump"])
	if not check(game.phase=="paused" and game.stick==Vector2.ZERO and not game.sprint,"opening settings and hiding again keeps an explicit pause"):return
	game.web_command(["pause"])
	game.touch_web=false
	game.web_command(["hide"])
	if not check(game.phase=="paused","desktop focus loss opens the existing pause menu"):return
	print("PASS mobile interruption holds airborne and moving-platform state until deliberate input")
	print("PASS repeated interruption freezes standing and hanging states")
	game.free()
	quit()
