extends "res://tests/route.gd"

var reference:=PackedVector3Array()
var peak:=0.

func proportions() -> bool:
	var rig:=game.player.rig
	for i in reference.size():
		var difference:=reference[i].distance_to(rig.get_bone_pose_scale(i))
		peak=maxf(peak,difference)
		if not is_finite(difference) or difference>=.001 or not rig.get_bone_global_pose(i).is_finite():
			print("jump ",game.player.jump_count," ",rig.get_bone_name(i)," scale ",rig.get_bone_pose_scale(i)," expected ",reference[i])
			return check(false,"joint proportions changed during repeated motion")
	return true

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(12)
	var p:=game.player
	for i in p.rig.get_bone_count(): reference.append(p.rig.get_bone_rest(i).basis.get_scale())
	for j in 108:
		game.web_command(["jump"])
		for tick in 55:
			await frames(1)
			if not proportions():return
		if not check(game.ledge==0 and p.is_on_floor() and p.jump_count==j+1,"ordinary roof jump"):return
		if j in [11,47,107]:print("after ",j+1," roof jumps, maximum local scale error ",peak)
	game.toggle_pause()
	for i in 8:
		game.web_command(["film","recent",.5,false])
		if not check(game.film.active,"open recent jumps"):return
		await frames(15)
		if not proportions():return
		game.web_command(["film_close"])
		if not proportions():return
	game.toggle_pause()
	for id in [1,2,3]:
		game.face_target()
		if not await leap(id,Vector3.ZERO,false):return
		await frames(10)
		if not proportions():return
	game.start_run()
	await frames(20)
	if not proportions():return
	print("PASS stable joint scales across 108 jumps, replays, running and restart")
	game.free()
	quit()
