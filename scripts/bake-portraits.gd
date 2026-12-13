extends SceneTree

# Bake the actual five rigs in selector order. Run with a GL display after import:
# godot --audio-driver Dummy --script scripts/bake-portraits.gd
const Game=preload("res://game/ascent.gd")
const SIZE:=190

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var temp:=OS.get_environment("TMPDIR")
	if DisplayServer.get_name()=="headless" or not temp.is_absolute_path() or not DirAccess.dir_exists_absolute(temp):
		printerr("A GL display and an absolute TMPDIR are required.")
		quit(2)
		return
	var viewport:=SubViewport.new()
	viewport.size=Vector2i.ONE*SIZE*2
	viewport.own_world_3d=true
	viewport.transparent_bg=true
	viewport.msaa_3d=Viewport.MSAA_4X
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var game:=Game.new()
	game.record_path=temp.path_join("onlyjump-portrait-%s.cfg"%OS.get_process_id())
	viewport.add_child(game)
	game.process_mode=Node.PROCESS_MODE_DISABLED
	game.native_label.hide()
	game.distance_focus.hide()
	game.art.hide()
	game.player.heading.hide()
	game.player.reset_at(Vector3.ZERO)
	game.light.shadow_enabled=false
	game.env.background_mode=Environment.BG_COLOR
	game.env.fog_enabled=false
	game.camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	game.camera.size=1.74
	game.camera.position=Vector3(-1.95,1.52,-4.5)
	game.camera.look_at(Vector3(0,.68,0))
	var costumes:=game.player.costumes
	var sheet:=Image.create(SIZE*costumes.NAMES.size(),SIZE,false,Image.FORMAT_RGBA8)
	var i:=0
	for id in costumes.NAMES:
		costumes.select(id)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var frame:=viewport.get_texture().get_image()
		frame.convert(Image.FORMAT_RGBA8)
		frame.resize(SIZE,SIZE,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(frame,Rect2i(0,0,SIZE,SIZE),Vector2i(i*SIZE,0))
		i+=1
	quit(sheet.save_webp("res://web/characters.webp",true,.94))
