extends "res://tests/stance.gd"

func joint(name: String) -> Vector3:
	var p:=game.player
	return p.model.to_local(p.rig.to_global(p.rig.get_bone_global_pose(p.rig.find_bone(name)).origin))

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	for costume in p.costumes.NAMES:
		p.costumes.select(costume)
		game.start_run()
		await frames(12)
		for sprint in [false,true]:
			game.web_command(["stick",0.,-1.])
			game.web_command(["sprint",sprint])
			await frames(8)
			var glow:=game.art.media.rim.light_energy
			var start:=p.position
			game.web_command(["jump"])
			await frames(1)
			if not check(game.art.media.rim.light_energy>glow and game.art.media.motion.z>.6,"takeoff lights every costume immediately"):return
			if not check(p.velocity.y>6. and p.position.y>start.y+.09,"first physics tick leaves the deck"):return
			await frames(5)
			var palm_a:=joint("Palm2.L")
			var palm_b:=joint("Palm2.R")
			if not check(maxf(palm_a.y,palm_b.y)>.76 and absf(palm_a.z-palm_b.z)>.38,"drive opposite arms before the first tenth of a second"):return
			if not check(minf(palm_a.z,palm_b.z)<-.42 and maxf(palm_a.z,palm_b.z)>.36,"front hand clears the helmet and the other swings behind the bag"):return
			await frames(7)
			var knee:=joint("LowerLeg.L")-joint("LowerLeg.R")
			var boots:=joint("Foot.L")-joint("Foot.R")
			if not check(absf(knee.y)>.09 and absf(boots.z)>.24 and knee.y*boots.z<0.,"one forward knee and a trailing boot"):return
			if not check(ankle_connected("L") and ankle_connected("R"),"airborne shin holds each boot"):return
			game.interrupt_run()
			var held:=joint("Foot.L")
			await frames(6)
			if not check(held.is_equal_approx(joint("Foot.L")),"interruption freezes takeoff"):return
			game.resume_run()
			game.web_command(["stick",0,0])
			await frames(11)
			if not check(absf(p.position.y-start.y-1.28)<.035 and absf(p.velocity.y)<.2,"same ballistic apex"):return
			await frames(10)
			if not check((joint("Foot.L")-joint("Foot.R")).length()>.24,"boots unfold separately"):return
			game.start_run()
			await frames(10)
	p.costumes.select("courier")
	game.start_run()
	await frames(10)
	game.web_command(["stick",1.,0.])
	await frames(14)
	var cadence:=p.animations.speed_scale
	var clock:=p.animations.current_animation_position
	game.web_command(["sprint",true])
	await frames(1)
	if not check(cadence>1.4 and p.animations.current_animation_position>=clock-.01,"walk to sprint preserves stride phase"):return
	await frames(10)
	if not check(p.animations.speed_scale>cadence and p.flight.pitch<-.12,"sprint quickens cadence and leans forward"):return
	game.web_command(["stick",0.,-1.])
	await frames(3)
	if not check(absf(p.flight.bank)>.035,"body banks into a turn"):return
	game.toggle_pause()
	game.show_intro()
	if not check(p.pose=="Idle" and p.animations.active and p.animations.speed_scale==1. and is_zero_approx(p.flight.bank),"menu clears sprint and turn"):return
	print("PASS immediate takeoff, arm drive, knee lift, attached boots and unchanged apex on five characters")
	game.free()
	quit()
