extends "res://tests/route.gd"

const FORK_LABELS := {
	0:"彈床",1:"搭碟",4:"抽屜會跌",6:"捲尺",8:"轉扇",10:"壓尺",12:"多士",
	13:"擺鐘",18:"窄桿",19:"搭吊籃",20:"彈簧",21:"木板會跌",Land.Branches.CARGO_NET:"棧板",
}
const PEG_TIP:="夾尾較遠 · 推盡加速跳"

func peg_launches() -> bool:
	var p:=game.player
	game.start_run()
	p.reset_at(Land.ROUTE[20]+Vector3.UP*.1)
	await frames(19)
	if not check(game.ledge==20 and not game.native_label.text.contains(PEG_TIP),"no sprint prompt at the hinge"):return false
	for pos: Vector3 in [Vector3(-2.231293,17.16094,-8.54304),Vector3(-2.226247,17.16094,-8.553282)]:
		for steps in range(14,17):
			game.start_run()
			p.reset_at(pos+Vector3.UP*.1)
			await frames(19)
			if not check(game.ledge==20 and p.is_on_floor() and game.native_label.text.contains(PEG_TIP),"recognise a long jump from the handle"):return false
			if steps==14:
				game.web_command(["branch"])
				if not check(game.alternate and not game.native_label.text.contains(PEG_TIP),"do not sprint towards the spring"):return false
				game.web_command(["branch"])
				for active in [false,true]:
					game.web_command(["pause"])
					game.web_command(["rescue_hints",active])
					game.web_command(["pause"])
					await frames(3)
					if not check(game.native_label.text.contains(PEG_TIP)==active,"respect rescue preference"):return false
			game.web_command(["align"])
			await frames(6)
			game.web_command(["sprint",true])
			game.web_command(["stick",0.,-1.])
			await frames(steps)
			game.web_command(["jump"])
			await frames(2)
			game.web_command(["sprint",false])
			if not check(not p.is_on_floor() and not game.native_label.text.contains(PEG_TIP),"release prompt on departure"):return false
			for i in 75:
				if p.is_on_floor() or p.grab.active:break
				await frames(1)
			game.web_command(["stick",0.,0.])
			await frames(10)
			if not check(game.ledge==21 and game.falls==0 and p.is_on_floor(),"advertised jump works at "+str(steps)):return false
		game.start_run()
		p.reset_at(pos+Vector3.UP*.1)
		p.equip("double")
		await frames(19)
		if not check(game.ledge==20 and p.ability=="double" and not game.native_label.text.contains(PEG_TIP),"let the player use the power"):return false
	return true

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	game.start_run()
	await frames(10)
	for pair: Array in [[0.,"↑"],[PI/2,"←"],[PI,"↓"],[-PI/2,"→"]]:
		game.web_command(["align"])
		game.web_command(["look",pair[0]/3.55,0])
		var yaw:=game.camera_yaw
		await frames(9)
		if not check(game.native_label.text.contains(pair[1]+" 絲絨腳凳"),"camera-relative cue "+pair[1]):return
		if not check(is_equal_approx(game.camera_yaw,yaw) and not game.landing_ring.visible,"manual camera and hidden ring"):return
	if not check(FORK_LABELS.size()==Land.Branches.FORKS.size(),"every fork has a preview"):return
	for id: int in FORK_LABELS:
		game.start_run()
		game.player.reset_at(game.practice_spawn(id))
		await frames(9)
		if not check(game.native_label.text.contains(FORK_LABELS[id]),"see choice before switching at "+str(id)):return
		game.web_command(["branch"])
		if not check(game.alternate and game.native_label.text.contains("↑ "),"branch retargets immediately"):return
		game.web_command(["branch"])
		if not check(not game.alternate and game.native_label.text.contains("↑ "),"return to main"):return
	game.start_run()
	game.player.reset_at(Land.ROUTE[6])
	await frames(8)
	game.player.reset_at(Vector3(0,-10,0))
	await frames(10)
	if not check(game.ledge==0 and game.highest_checkpoint==6 and game.native_label.text.contains("已到達") and game.native_label.text.contains("錄音帶"),"checkpoint is a visit, not respawn"):return
	if not await peg_launches():return
	print("PASS camera bearings, all fork choices and checkpoint meaning after a street fall")
	game.free()
	quit()
