extends "res://tests/low_footholds.gd"

func run()->void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var hits:=[]
	# Reproduce the same settling height and lateral approach as a retry.
	await settle(10,Vector3(.58,-1.32,1.24),30.)
	await settle(10,Vector3(.39,-1.32,1.24),30.)
	print("stand ",p.position)
	p.landed.connect(func(stop: int, _strength: float):hits.append(stop))
	game.web_command(["align"])
	game.web_command(["stick",0.,-.60])
	game.web_command(["jump"])
	for tick in 92:
		await frames(1)
		if tick>4 and p.is_on_floor():break
	game.web_command(["stick",0.,0.])
	var start:=p.position
	if not check(game.ledge==10 and p.is_on_floor() and start.y>8.06 and start.y<8.15,"land on the high front lens"):return
	var lost:=0
	var wrong:=0
	var drift:=0.
	for i in 120:
		await frames(1)
		if not p.is_on_floor():lost+=1
		if game.climb_step(11)!=Land.ROUTE[10]:wrong+=1
		drift=maxf(drift,p.position.distance_to(start))
	print("idle lens ",start," off floor ",lost," wrong target ",wrong," contacts ",hits.size()," drift ",drift)
	if not check(lost==0 and wrong==0 and hits==[10] and drift<.001,"one landing, steady sign and grounded idle for two seconds"):return
	if not check(game.film.postcard.is_empty(),"no lens photograph while waiting"):return
	var before:=p.jump_count
	game.web_command(["align"])
	game.web_command(["stick",0.,-1.])
	game.web_command(["jump"])
	await frames(1)
	if not check(not p.is_on_floor() and p.jump_count==before+1 and absf(p.position.y-start.y-.10444)<.004,"normal departure after waiting"):return
	for tick in 94:
		await frames(1)
		if tick>4 and p.is_on_floor():break
	game.web_command(["stick",0.,0.])
	await frames(40)
	if not check(game.ledge==10 and p.is_on_floor() and game.climb_step(11)==Vector3.INF and not game.film.postcard.is_empty(),"jump from the rim earns a photo on the body"):return
	if not await leap(11,Vector3.ZERO,false):return
	print("PASS waiting on the camera rim, single landing and manual departure")
	# The far corner used to send the runner into the bezel for three jumps.
	await settle(10,Vector3(.58,-1.32,1.24),30.)
	if not check(game.ledge==10 and p.position.y<7. and p.is_on_floor(),"right shelf start"):return
	await stand_jump(.65)
	if not check(p.is_on_floor() and game.ledge==10 and p.position.y>7.80 and game.climb_step(11)==Land.ROUTE[10] and game.film.postcard.is_empty(),"outer corner to lens without an early photo"):return
	await stand_jump(1.)
	var depth:float=(p.position-Land.ROUTE[10]).dot(Vector3.BACK.rotated(Vector3.UP,deg_to_rad(Land.CAMERA_ANGLE)))
	if not check(p.is_on_floor() and p.position.y>8.01 and depth<.985 and game.ledge==10 and not game.film.postcard.is_empty(),"second jump onto the camera body from the outside"):return
	print("PASS two deliberate jumps from the far corner to the camera body")
	# At shallow contact the animated feet can release the prop while the
	# player's cylinder is still supported. Retry from the same shelf.
	await settle(10,Vector3(.58,-1.32,1.175),30.)
	await settle(10,Vector3(.545,-1.32,1.175),30.)
	await stand_jump(.525)
	if not check(p.is_on_floor() and p.position.y<7. and game.ledge==10,"short attempt stays on the shelf"):return
	await stand_jump(.525)
	start=p.position
	for i in 60:
		await frames(1)
		if not check(p.is_on_floor() and p.position.distance_to(start)<.001 and game.climb_step(11)==Land.ROUTE[10],"no blinking or lateral slip on the outer lens edge"):return
	if not check(game.film.postcard.is_empty(),"no credit while waiting on the outer lens"):return
	await stand_jump(1.)
	if not check(p.is_on_floor() and game.ledge==10 and not game.film.postcard.is_empty(),"manual recovery after the second try"):return
	print("PASS quiet outer rim after a short first hop")
	game.free()
	quit()
