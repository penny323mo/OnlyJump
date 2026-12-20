extends "res://tests/route.gd"

var impact:=Vector3.INF
var apex:=0.
var takeoff_height:=0.

func jump_to(id: int, steps: int, speed: float) -> bool:
	game.web_command(["align"])
	await frames(6)
	var p:=game.player
	game.web_command(["sprint",true])
	game.web_command(["stick",0.,-speed/p.RUN_SPEED])
	await frames(steps)
	game.web_command(["jump"])
	impact=Vector3.INF
	apex=p.position.y
	takeoff_height=apex
	for i in 84:
		await frames(1)
		if i==1:game.web_command(["sprint",false])
		apex=maxf(apex,p.position.y)
		if p.is_on_wall_only() and impact==Vector3.INF:
			impact=Vector3(p.position.x,p.position.y,p.velocity.x)
		if p.is_on_floor() and game.ledge==id:break
		if p.grab.active:break
	game.web_command(["stick",0.,0.])
	return game.ledge==id and p.is_on_floor() and game.falls==0

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	for steps: int in [14,15,17,19,16]:
		game.start_run()
		game.player.grab.rng.seed=2
		# Use a reproducible standing position and phase on the stereo.
		game.player.reset_at(Vector3(1.372025,5.64,-14.413218))
		game.elapsed=21.
		await frames(16)
		if not check(await jump_to(8,15,4.69),"stereo to record"):return
		await frames(15)
		if not check(await jump_to(9,steps,4.82),"record to keys"):return
		print("steps ",steps," first wall (x, y, vx) ",impact," apex ",apex," landed ",game.player.position)
		var rise:=game.player.JUMP_SPEED**2/(2.*game.player.GRAVITY)
		if not check(absf(apex-takeoff_height-rise)<.002,"same natural jump apex"):return
		if steps>=16 and not check(impact.x>.289,"boot cannot enter case on contact"):return
		if steps>16:
			if not check(impact.y<7.21 and absf(impact.z)<.01 and game.player.position.x>-.4,"deep hit stays blocked"):return
			continue
		if steps==16 and not check(impact.y>7.26 and impact.z< -4. and impact.z> -4.79,"brush keeps only incoming momentum"):return
		await frames(127)
		if not check(await jump_to(10,14,5.70) and game.player.position.y>8.14,"natural next jump reaches camera top"):return
		if not check(game.player.jump_count==3,"no extra jumps"):return
	print("PASS keyboard arrival, light brush momentum, deep impacts, apex and upper camera")
	game.free()
	quit()
