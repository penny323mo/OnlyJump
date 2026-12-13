extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.start_run()
	game.toggle_pause()
	if not check(game.distance_focus.visible,"normal rendering keeps distant scenery soft"):return
	game.web_command(["art_style","oil"])
	if not check(not game.distance_focus.visible,"oil painting uses one post effect"):return
	game.web_command(["art_style","normal"])
	if not check(game.distance_focus.visible,"normal focus restored"):return
	game.web_command(["quality","economy"])
	if not check(not game.distance_focus.visible,"economy skips the depth pass"):return
	var cfg:=ConfigFile.new()
	if not check(cfg.load(course_test_save)==OK and cfg.get_value("display","quality","")=="economy","manual render lock saved independently"):return
	game.free()
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var policy:=game.quality
	if not check(not game.art.media.spill.visible and not game.art.media.rim.visible,"economy disables local lights on reload"):return
	if not check(not game.distance_focus.visible,"economy also skips the depth pass on reload"):return
	for surface in game.art.district_materials:
		if surface.shader==preload("res://game/harbour.gdshader"): continue
		if not check(surface.get_shader_parameter("economy"),"facades use low-cost filtering on reload"):return
	game.start_run()
	game.toggle_pause()
	game.web_command(["quality","full"])
	if not check(game.art.media.spill.visible and game.art.media.rim.visible,"full quality restores both local lights"):return
	if not check(game.distance_focus.visible,"locked detail restores the depth pass"):return
	for surface in game.art.district_materials:
		if surface.shader==preload("res://game/harbour.gdshader"): continue
		if not check(not surface.get_shader_parameter("economy"),"full detail restores the facade shader"):return
	game.web_command(["quality","economy"])
	if not check(policy.level==2 and policy.mode=="economy","manual quality survives reopen"):return
	for i in 800:policy.sample(.016)
	if not check(policy.level==2,"fast frames cannot override lock"):return
	policy.select("auto")
	for i in 48:policy.sample(.04)
	policy.sample(2.)
	for i in 52:policy.sample(.04)
	if not check(policy.level==0,"a background gap resets incomplete pressure"):return
	for i in 26:policy.sample(.04)
	if not check(policy.level==1,"sustained slow frames lower resolution once"):return
	for i in 160:policy.sample(.04)
	if not check(policy.level==1,"cooldown avoids immediate second resize"):return
	for i in 1260:policy.sample(.016)
	if not check(policy.level==0,"sustained recovery restores quality"):return
	policy.select("full")
	for i in 600:policy.sample(.045)
	if not check(policy.level==0,"locked detail ignores automatic pressure"):return
	print("PASS render policy, sustained load, cooldown and manual lock")
	quit(0)
