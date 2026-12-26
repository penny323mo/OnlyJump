extends SceneTree

# Bake the actual five rigs in selector order. Run with a GL display after import:
# godot --audio-driver Dummy --script scripts/bake-portraits.gd
const Game=preload("res://game/ascent.gd")
const SIZE:=260
# Both sides of a card use the real in-game rig. No additional viewport or
# model instances during play. The angle is measured from the front.
const POSES:={
	"courier":["Idle",.24,.12],
	"bun":["Running",.13,.52],
	"fish":["Wave",.73,-.42],
	"cone":["ThumbsUp",.74,.39],
	"dino":["Idle",.57,-.72]
}

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var temp:=OS.get_environment("TMPDIR")
	if DisplayServer.get_name()=="headless" or not temp.is_absolute_path() or not DirAccess.dir_exists_absolute(temp):
		printerr("A GL display and an absolute TMPDIR are required.")
		quit(2)
		return
	var viewport:=SubViewport.new()
	viewport.size=Vector2i.ONE*SIZE*3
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
	game.player.model.rotation=Vector3.ZERO
	game.light.shadow_enabled=false
	var fill:=DirectionalLight3D.new()
	fill.light_energy=.87
	fill.light_color=Color("ffefe2")
	viewport.add_child(fill)
	game.env.background_mode=Environment.BG_COLOR
	game.env.fog_enabled=false
	game.camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	game.camera.size=2.4
	var costumes:=game.player.costumes
	var sheet:=Image.create(SIZE*costumes.NAMES.size(),SIZE*2,false,Image.FORMAT_RGBA8)
	var i:=0
	for id in costumes.NAMES:
		costumes.select(id)
		if costumes.key!=id:
			printerr("Missing model for ",id)
			quit(1)
			return
		for back in 2:
			var pose:Array=POSES[id]
			game.player.animations.play("Idle" if back else pose[0],0.)
			game.player.animations.seek(.35 if back else pose[1],true)
			var yaw:float=(2.22 if id=="dino" else 3.18 if id=="courier" else 2.76) if back else pose[2]
			var centre:=Vector3(0,.74,0)
			game.camera.position=centre+Vector3(sin(yaw),.22 if back else .13,-cos(yaw))*4.
			game.camera.look_at(centre)
			fill.position=game.camera.position+game.camera.global_basis*Vector3(-1.7,2.5,0)
			fill.look_at(centre)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var frame:=viewport.get_texture().get_image()
			frame.convert(Image.FORMAT_RGBA8)
			var bounds:=frame.get_used_rect()
			if bounds.size.y<SIZE or not Rect2i(Vector2i.ONE,frame.get_size()-Vector2i.ONE*2).encloses(bounds):
				printerr("Clipped or empty portrait ",id," ",bounds)
				quit(1)
				return
			var edge:=ceili(bounds.size[bounds.size.max_axis_index()]*1.10)
			var card:=Image.create(edge,edge,false,Image.FORMAT_RGBA8)
			card.blit_rect(frame,bounds,(card.get_size()-bounds.size)/2)
			card.fix_alpha_edges()
			card.resize(SIZE,SIZE,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(card,Rect2i(0,0,SIZE,SIZE),Vector2i(i*SIZE,back*SIZE))
		i+=1
	quit(sheet.save_webp("res://web/characters.webp",true,.94))
