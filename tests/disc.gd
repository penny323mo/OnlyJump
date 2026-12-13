extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var b:=game.art.branches
	if not check(b.FORKS.get(1)==127,"flying game disc at first footstool"):return
	var disc=b.bodies[127]
	game.start_run()
	game.player.reset_at(Land.ROUTE[1])
	await frames(15)
	game.web_command(["branch"])
	if not check(game.alternate and game.native_label.text.contains("光碟") and game.native_label.text.contains("錄音帶"),"disc shortcut directions"):return
	var dock: Vector3=disc.position
	if not await leap(127,Vector3.ZERO,false):return
	await frames(45)
	if not check(disc.position.y>dock.y+.12 and game.ledge==127,"disc lifts the passenger"):return
	var frozen: Vector3=disc.position
	var foot:=game.player.position
	var bookmark:=game.resume_point.duplicate(true)
	game.interrupt_run()
	await frames(30)
	if not check(disc.position==frozen and game.player.position==foot,"interruption freezes the ride"):return
	game.resume_run()
	await frames(100)
	if not check(game.player.is_on_floor() and game.ledge==127 and disc.position.distance_to(disc.EXIT)<.01,"ride reaches the upper stop"):return
	if not check(game.resume_point==bookmark and game.resume_point.get("ledge",-1)!=127,"moving disc is never a cold foothold"):return
	game.face_target()
	if not await leap(6):return
	await frames(12)
	if not check(game.ledge==6 and game.highest_checkpoint==6 and not game.falls,"jump off onto the playable cassette"):return
	await frames(245)
	if not check(disc.position==dock,"disc returns for another ride"):return
	game.start_run()
	game.player.reset_at(dock+Vector3.RIGHT*.73+Vector3.UP*.25)
	await frames(52)
	if not check(game.ledge==127 and game.player.is_on_floor() and disc.position==dock,"outer rim is safe but does not launch"):return
	game.player.reset_at(dock+Vector3.UP*.1)
	await frames(65)
	game.toggle_pause()
	var before: Vector3=disc.position
	game.web_command(["film","recent",1.,false])
	await frames(8)
	game.web_command(["film_close"])
	if not check(disc.position==before,"replay never moves the carrier"):return
	game.show_intro()
	if not check(disc.position==dock,"new run resets the ride"):return
	print("PASS neon game disc boarding, rim, ride, interruption, cassette jump, return and bookmark isolation")
	game.free()
	quit()
