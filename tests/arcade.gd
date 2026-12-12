extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	game.player.reset_at(game.practice_spawn(12))
	await frames(8)
	if not check(game.ledge==12 and game.art.destination(12,false)==13,"normal route still goes to bollard"):return
	game.toggle_pause()
	var saved:=game.resume_point.duplicate(true)
	if not check(saved.get("ledge")==12,"before the detour, the car is a real safe foothold"):return
	game.toggle_pause()
	game.web_command(["branch"])
	var entry:=game.art.destination(12,true)
	if not check(game.alternate and game.art.stop_name(entry)=="雙槽多士爐","select rooftop breakfast from toy car"):return
	var first:=game.art.destination(entry,false)
	var second:=game.art.destination(first,false)
	var can:=game.art.destination(second,false)
	if not check(not game.art.branches.bodies[first].visible and not game.art.branches.bodies[second].visible,"toast is stowed until triggered"):return
	if not await leap(entry,Vector3.ZERO,false):return
	await frames(12)
	var slice:Node3D=game.art.branches.bodies[first]
	var rising:=slice.global_transform
	game.toggle_pause()
	await frames(18)
	if not check(game.resume_point==saved,"timed branch cannot replace the car bookmark"):return
	if not check(slice.global_transform==rising,"pause freezes popping toast"):return
	game.toggle_pause()
	await frames(43)
	if not await leap(first,Vector3.ZERO,false):return
	if not await leap(second,Vector3.ZERO,false):return
	if not await leap(can,Vector3.ZERO,false):return
	await frames(90)
	if not check(game.player.is_on_floor() and game.art.stop_name(game.ledge)=="霓虹開關","soda burst reaches remote switch"):return
	print("PASS toy car detour, staggered toast and fizzy launch")
	var sign:=game.art.destination(game.ledge,false)
	if not check(game.art.stop_name(sign)=="翻轉霓虹招牌","switch deploys billboard"):return
	await frames(48)
	if not await leap(sign,Vector3.ZERO,false):return
	var lane:=game.art.destination(sign,false)
	if not await leap(lane,Vector3.ZERO,false):return
	var room:=game.art.destination(lane,false)
	var locked:=game.art.branches.bodies[room] as StaticBody3D
	if not check(locked.collision_layer==0,"room still locked before strike"):return
	game.face_target()
	game.web_command(["stick",0,-1])
	await frames(14)
	game.web_command(["stick",0,0])
	await frames(100)
	if not check(locked.collision_layer!=0,"walking into ball opens the secret room"):return
	if not await leap(room,Vector3.ZERO,false):return
	game.toggle_pause()
	if not check(game.resume_point==saved,"secret room cannot persist a half-open puzzle"):return
	game.toggle_pause()
	if not await leap(16,Vector3.ZERO,false):return
	if not check(game.falls==0 and game.highest_checkpoint==12,"secret path returns to girder without skipping checkpoint"):return
	game.start_run()
	if not check(not game.art.branches.bodies[first].visible and not locked.collision_layer and not game.art.branches.bodies[sign].collision_layer,"new ascent resets the entire chain"):return
	print("PASS billboard, bowling strike, secret room and girder return")
	quit(0)
