extends "res://tests/route.gd"

# Three real departures (two Web runs and the nominal pole centre).
const FEET:=[Vector3(5.0655403,11.030942,-19.733501),Vector3(5.132425,11.030942,-19.667828),Land.ROUTE[13]]
const REAR:=Vector3(4.820896,11.030942,-19.960398)

func approach(index: int, steps: int) -> bool:
	game.start_run()
	var p:=game.player
	p.grab.rng.seed=2
	p.reset_at((REAR if index==-1 else FEET[index])+Vector3.UP*.1)
	await frames(19)
	if not check(game.ledge==13 and p.is_on_floor(),"steady pole"):return false
	game.web_command(["align"])
	await frames(6)
	if not check(game.bearing(game.to_target(14))==0,"compass agrees with manual aim"):return false
	var target:=game.approach_point(14)
	var support:=p.ground_at(target+Vector3.UP*.12,.3)
	if not check(not support.is_empty() and support.collider.get_meta("ledge",-1)==14,"align to the real container top"):return false
	var view:=game.camera_yaw
	game.web_command(["sprint",true])
	var speed:=4.069165 if index==0 else 4.04023
	game.web_command(["stick",0.,-(4.045 if index==-1 else speed)/p.RUN_SPEED])
	await frames(steps)
	game.web_command(["jump"])
	await frames(2)
	game.web_command(["sprint",false])
	for i in 85:
		if p.is_on_floor() or p.grab.active or p.position.y<9.3:break
		await frames(1)
	game.web_command(["stick",0.,0.])
	await frames(10)
	if index==-1:
		if not check(game.camera_yaw==view,"no automatic steering on a rear start"):return false
		await frames(25)
	return game.ledge==14 and p.is_on_floor() and p.jump_count==1 and game.falls==0

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var reached:=0
	for i in FEET.size():
		var best:=0
		var consecutive:=0
		var previous: int=[18,9,11][i]
		for steps in range(9,19):
			var landed:=await approach(i,steps)
			if steps>=previous and not check(landed,"keep successful stride "+str(steps)):return
			if landed:reached+=1
			var hit:=game.player.ground_at(game.player.position,.12)
			var stable: bool=landed and not hit.is_empty() and hit.collider.get_meta("ledge",-1)==14
			consecutive=consecutive+1 if stable else 0
			best=maxi(best,consecutive)
		print("Pole ",i," consecutive centred landings ",best)
		if not check(best>=3,"reachable landing with centre support"):return
	print("Container landings ",reached,"/30")
	if not check(reached>=27,"container corner must not reject the manual bearing"):return
	var rear:=0
	for steps in range(9,19):
		if await approach(-1,steps): rear+=1
	print("Rear starts ",rear,"/10")
	if not check(rear>=8,"avoid the near corner from a fast approach"):return
	print("PASS quay bearing, preserved timings and three stable approaches")
	game.free()
	quit()
