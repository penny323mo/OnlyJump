extends "res://tests/route.gd"

const B = Land.Branches
var steps := 0
var running_steps := 0
var palms := 0

func on_step(_ledge: int, running: bool) -> void:
	steps+=1
	if running: running_steps+=1

func on_palm(_ledge: int) -> void:
	palms+=1

func settle_at(id: int, offset := Vector3.ZERO) -> void:
	game.player.reset_at(game.art.stop_position(id)+offset)
	await frames(16)

func sound_contacts() -> bool:
	game.start_run()
	await settle_at(0)
	game.player.stance.stepped.connect(on_step)
	game.player.grab.palms_set.connect(on_palm)
	game.web_command(["stick",.57,0])
	await frames(88)
	game.web_command(["stick",0,0])
	var walk := steps
	if not check(walk>=2 and walk<=8 and game.stride_audio.stream==game.art.landing_sound(0),"real walking plants distinct audible steps"): return false
	await frames(30)
	if not check(steps==walk,"stopping makes no phantom contacts"): return false
	await settle_at(0,Vector3.LEFT*2.35)
	game.web_command(["sprint",true])
	game.web_command(["stick",1,0])
	await frames(52)
	game.web_command(["sprint",false])
	game.web_command(["stick",0,0])
	if not check(running_steps>=2 and game.stride_audio.volume_db>-27.,"running has its own louder foot contacts"):return false
	await settle_at(2,Vector3.LEFT*.65)
	var before := steps
	game.web_command(["stick",.56,0])
	await frames(48)
	game.web_command(["stick",0,0])
	if not check(steps>before and game.stride_audio.stream==game.art.landing_sound(2),"wood uses its own foot sound"): return false
	if not await check_rescue(1,true): return false
	return check(palms>0 and game.stride_audio.stream==game.art.landing_sound(13),"actual grip triggers the metal hand cue")

func cargo_escape() -> bool:
	game.start_run()
	await settle_at(16,Vector3.RIGHT*.5)
	var p := game.player
	game.web_command(["stick",0,-1])
	for tick in 38:
		await frames(1)
		if not p.is_on_floor():break
	game.web_command(["stick",0,0])
	for tick in 90:
		await frames(1)
		if p.is_on_floor():break
	if not check(p.is_on_floor() and game.ledge==B.CARGO_NET and game.falls==1,"a real girder slip lands on the net below"): return false
	if not await leap(15,Vector3.ZERO,false):return false
	if not await leap(16,Vector3.ZERO,false):return false
	await settle_at(B.CARGO_NET,Vector3(-.75,.40,-.48))
	if not check(p.is_on_floor() and game.ledge==B.CARGO_NET,"stand on the high side of the net"):return false
	game.web_command(["branch"])
	if not check(game.alternate and game.native_label.text.contains("木棧板"),"net offers a second way out"):return false
	if not await leap(B.CARGO_PALLET,Vector3.ZERO,false):return false
	return await leap(14,Vector3.ZERO,false)

func saved_foothold() -> bool:
	var personal_best := {"splits":{6:3600,24:14500},"jumps":30,"falls":3}
	game.summit_times.use_best(personal_best)
	game.start_run()
	await settle_at(6)
	var duck: Node3D = game.art.pickups.items["double"]
	game.player.equip(game.art.pickups.collect(duck.global_position-Vector3.UP*.53,0.))
	game.player.double_charges=2
	game.player.jump_count=9
	game.falls=2
	game.elapsed=14.5
	game.web_command(["look",.1,.03])
	game.web_command(["zoom",1.30])
	game.toggle_pause()
	if not check(game.resume_point.ledge==6 and game.resume_point.picked.has("double"),"pause snapshots the settled player and spent pickup"):return false
	var saved: Dictionary = game.resume_point.duplicate()
	game.show_intro()
	game.web_command(["practice",6])
	await frames(8)
	if not check(game.practice_start==6 and game.resume_point==saved,"practice keeps the separate ascent save"):return false
	var official_height := game.best
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	await frames(2)
	if not check(game.resume_point==saved,"reload reads the saved foothold"):return false
	game.web_command(["continue_ascent"])
	await frames(8)
	var p := game.player
	if not check(game.resumed_ascent and p.is_on_floor() and game.ledge==6 and game.highest_checkpoint==6
		and game.falls==2 and p.jump_count==9 and p.position.distance_to(saved.foot)<.1
		and game.elapsed>14.5 and game.elapsed<14.8 and is_equal_approx(game.camera_yaw,saved.yaw)
		and is_equal_approx(game.camera_pitch,saved.pitch) and is_equal_approx(game.camera_reach,saved.reach),
		"resume restores the real foothold, camera, timer and counters"):return false
	if not check(p.ability=="double" and p.double_charges==2 and not game.art.pickups.items["double"].visible,
		"remaining power and used pickup survive reload"):return false
	game.web_command(["mute"])
	await settle_at(24)
	return check(game.phase=="won" and game.resumed_best_cs>0 and game.resume_point.is_empty()
		and game.summit_times.best==personal_best and is_equal_approx(game.best,official_height),
		"resumed finish clears the bookmark and keeps official records separate")

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	if not await sound_contacts():return
	if not await cargo_escape():return
	if not await saved_foothold():return
	print("PASS footsteps and hand contacts, cargo net recovery and independent ascent resume")
	game.free()
	DirAccess.remove_absolute(course_test_save)
	quit()
