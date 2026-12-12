extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	var van:=-1
	for id: int in Land.Branches.STOPS:
		if game.art.stop_name(id)=="牛奶貨車": van=id
	if not check(van>=0,"moving milk van under breakfast route"):return
	var balloon:=game.art.destination(van,false)
	var dryer:=game.art.destination(balloon,false)
	var truck: Node3D=game.art.branches.bodies[van]
	game.ledge=118
	game.player.reset_at(truck.position+Vector3.UP*1.9)
	await frames(38)
	if not check(game.ledge==van and game.player.is_on_floor() and game.falls==1,"truck catches a missed slice"):return
	var at:=game.player.position
	var local_foot:=truck.to_local(at)
	await frames(80)
	if not check(game.player.position.distance_to(at)>1. and local_foot.distance_to(truck.to_local(game.player.position))<.10,"truck carries without slipping"):return
	game.toggle_pause()
	at=game.player.position
	var frozen:=truck.position
	await frames(24)
	if not check(game.player.position==at and truck.position==frozen,"paused truck is still"):return
	game.toggle_pause()
	for tick in 410:
		if truck.position.x>9.95: break
		await frames(1)
	if not await leap(balloon,Vector3.ZERO,false):return
	var before:=game.player.position.y
	await frames(102)
	if not check(game.player.is_on_floor() and game.player.position.y>before+1.3,"balloon pulls the rider up"):return
	if not await leap(dryer,Vector3.ZERO,false):return
	await frames(92)
	if not check(game.player.is_on_floor() and game.ledge==14,"dryer gust carries the rider to the container"):return
	await frames(310)
	if not check(game.art.stop_position(balloon).y<before+.1,"balloon returns after its timed lift"):return
	print("PASS milk van fall, suspension, balloon lift, dryer flight and timed reset")
	quit(0)
