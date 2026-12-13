extends SceneTree

# Render the actual neighbourhood into two hemispherical reflection probes.
# Run from an imported checkout with a GL display, not in the Web client:
# godot --audio-driver Dummy --script scripts/bake-depot.gd
const Game = preload("res://game/ascent.gd")
const SIZE:=512
const DIRECTIONS:=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.UP]

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var temp:=OS.get_environment("TMPDIR")
	if DisplayServer.get_name()=="headless" or not temp.is_absolute_path() or not DirAccess.dir_exists_absolute(temp):
		printerr("A GL display and absolute TMPDIR are required to bake the roof.")
		quit(2)
		return
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(384,384)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var game:=Game.new()
	game.record_path=temp.path_join("onlyjump-probe-%s.cfg"%OS.get_process_id())
	viewport.add_child(game)
	game.process_mode=Node.PROCESS_MODE_DISABLED
	game.native_label.hide()
	game.distance_focus.hide()
	game.player.hide()
	for item in game.art.get_children():
		if item.has_meta("ledge"): item.hide()
	var camera:=game.camera
	camera.position=Vector3(.65,.08,.52)
	camera.fov=90.
	for night in [false,true]:
		game.set_night(night)
		game.update_hud()
		var faces: Array[Image]=[]
		var bases: Array[Basis]=[]
		for direction: Vector3 in DIRECTIONS:
			camera.look_at(camera.position+direction,Vector3.FORWARD if direction==Vector3.UP else Vector3.UP)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var face:=viewport.get_texture().get_image()
			if not face or face.get_size()!=viewport.size:
				printerr("Missing GL capture for ",direction)
				quit(1)
				return
			faces.append(face)
			bases.append(camera.basis.inverse())
		var probe:=Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGB8)
		for y in SIZE:
			for x in SIZE:
				var uv:=(Vector2(x,y)+Vector2(.5,.5))*2./SIZE-Vector2.ONE
				var ray:=Vector3(2.*uv.x,maxf(0.,1.-uv.length_squared()),2.*uv.y)
				var axis:=ray.abs().max_axis_index()
				var side:=4
				if axis==0: side=1 if ray.x>0 else 3
				if axis==2: side=2 if ray.z>0 else 0
				var view:=bases[side]*ray
				var sample:=(Vector2(view.x,-view.y)/-view.z*.5+Vector2(.5,.5))*viewport.size.x
				var pixel:=Vector2i(sample).clamp(Vector2i.ZERO,viewport.size-Vector2i.ONE)
				probe.set_pixel(x,y,faces[side].get_pixelv(pixel))
		var target:="res://assets/city/depot-%s.webp"%("night" if night else "dusk")
		if probe.save_webp(target,true,.92)!=OK:
			quit(1)
			return
		print("Baked ",target)
	viewport.free()
	quit()
