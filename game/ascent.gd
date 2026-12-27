extends Node3D

const Islands = preload("res://game/islands.gd")
const Climber = preload("res://game/climber.gd")
const SKY_SHADER = preload("res://game/sky.gdshader")
const DEFAULT_CAMERA_REACH := 5.75
const CLOSEST_ZOOM := 3.6
const FARTHEST_ZOOM := 11.0
const FULL_BODY_DISTANCE := 2.65
const CAMERA_FREE_STEP := .58
const JUMP_SOUND := preload("res://audio/lift.wav")
const PUSH_SOUND := preload("res://audio/push.wav")
const SPRINT_SOUND := preload("res://audio/push-fast.wav")
const SPRING_SOUND := preload("res://audio/spring.wav")
const SUMMIT_SOUND := preload("res://audio/summit.wav")
const ARRIVAL_SOUNDS := {
	"aboard":preload("res://audio/dock-aboard.wav"),
	"gold":preload("res://audio/dock-gold.wav"),
	"late":preload("res://audio/dock-late.wav")
}
const PRACTICE_STOPS := [6,12,18]
const BOOKMARK = preload("res://game/run_bookmark.gd")
const SAVE_FORMAT = preload("res://game/save_file.gd")
const NATIVE_SAVE = preload("res://game/native_save.gd")
var art := Islands.new()
var player := Climber.new()
var camera := Camera3D.new()
var summit_view := Vector2.ZERO
var light:=DirectionalLight3D.new()
var oil_paint := ColorRect.new()
var distance_focus: MeshInstance3D
var night:=false
var env:=Environment.new()
var landing_guide := preload("res://game/landing_guide.gd").new()
var landing_ring := MeshInstance3D.new()
var segment_ghost := preload("res://game/segment_ghost.gd").new()
var audio := AudioStreamPlayer.new()
var footfall := AudioStreamPlayer.new()
var stride_audio := AudioStreamPlayer.new()
var rooftop_ambience := preload("res://game/rooftop_ambience.gd").new()
var phase := "intro"
var elapsed := 0.0
var falls := 0
var ledge := 0
var bollard_origin: Vector3=Islands.ROUTE[13]
var key_lead:=0.
var highest_checkpoint := 0
var practice_unlocks := 0
var summit_review := {}
var film:=preload("res://game/highlights.gd").new()
var airmail:=preload("res://game/airmail.gd").new()
var dispatch:=preload("res://game/sky_dispatch.gd").new()
var jump_review := preload("res://game/jump_review.gd").new()
enum Challenge { NONE, WEEKLY, PRECISION, DRILL }
var challenge:=Challenge.NONE
var precision:=preload("res://game/precision.gd").new()
var weekly:=preload("res://game/weekly_delivery.gd").new()
var practice_start := 0
var practice_goal := 0
var practice_best := 0.
var practice_times := preload("res://game/practice_times.gd").new()
var practice_ghost := preload("res://game/practice_ghost.gd").new()
var resume_point := {}
var bookmark_clock := 0.
enum LandingSave { DIRECT, COLLECTING, DIRTY }
var landing_save := LandingSave.DIRECT
var resumed_ascent := false
var resumed_best_cs := 0
var resumed_summary := ""
var alternate := false
var best := 0.0
var summit_times := preload("res://game/summit_times.gd").new(Islands.ROUTE.size()-1)
var record_path := "user://summit.cfg"
var native_save: NATIVE_SAVE
var muted := false
var button_size := ""
var web: JavaScriptObject
var touch_web := false
var adjust_rendering:=false
var quality:=preload("res://game/render_policy.gd").new()
var web_callback: JavaScriptObject
var native_label: Label
var stick := Vector2.ZERO
var camera_yaw := 0.0
var camera_pitch := deg_to_rad(24.0)
var camera_reach := DEFAULT_CAMERA_REACH
var camera_distance := DEFAULT_CAMERA_REACH
var camera_anchor := Vector2.ZERO
var camera_lift:=0.
var speed_view:=0.
var recenter_camera := false
var camera_pitch_offset := 0.0
var frame_aerial := false
var camera_sweep := PhysicsShapeQueryParameters3D.new()
var camera_ray := PhysicsRayQueryParameters3D.new()
var show_route_ring := false
var show_landing_guide := true
var manual_grip := true
var rescue_hints := true
var rescue_message := ""
var return_until := 0.
# Capture the view when a movement gesture begins. Automatic camera motion
# must not feed back into that same held direction and turn it into a circle.
var native_drag := false
var sprint := false
var aligned_on_stool := false
var sprinted_from_table := false
var hud_clock := 0.0
var menu_time := 0.0
var notice := ""

func _ready() -> void:
	if OS.has_feature("web"):
		web = JavaScriptBridge.get_interface("OnlyJumpUI")
		touch_web = web != null and bool(web.touchGraphics)
	var lightweight := web != null and bool(web.lightweight)
	adjust_rendering=touch_web and not lightweight
	if lightweight:
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = SKY_SHADER
	sky_mat.set_shader_parameter("atmosphere",preload("res://assets/city/clouds.webp"))
	sky_mat.set_shader_parameter("sunset",preload("res://assets/city/sunset.webp"))
	sky_mat.set_shader_parameter("headlands",preload("res://assets/city/headlands.webp"))
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_sky_contribution = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = .93
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_sky_affect = 0.0
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	# Match the city light map's (.72, 1.82) street projection.
	light.rotation_degrees = Vector3(-27.06,-158.41,0)
	light.light_color = Color("ffdfae")
	light.light_energy = 0.61
	light.shadow_enabled = not lightweight
	# At the widest zoom (11 m), keep the runner and the next landing inside
	# one shadow map instead of drawing the whole course into four cascades.
	light.directional_shadow_max_distance = 19 if touch_web else 46
	if touch_web:
		light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(light)
	add_child(art)
	if touch_web:
		art.mobile_shadows()
		art.batch_mobile_props()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.32
	ring.outer_radius = 0.42
	ring.rings = 24
	ring.ring_segments = 5
	landing_ring.mesh = ring
	landing_ring.material_override = art.material("f89d3e")
	landing_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(landing_ring)
	add_child(precision)
	add_child(landing_guide)
	add_child(segment_ghost)
	add_child(player)
	player.build(art)
	art.media.follow(player.model)
	add_child(airmail)
	add_child(dispatch)
	dispatch.build(airmail.planes[0].get_active_material(0))
	film.configure(player,camera,art,pose_motion,airmail,dispatch)
	landing_guide.configure(player,art.branches.lift)
	var column := BoxShape3D.new()
	column.size = Vector3(.30,player.BODY_HEIGHT+.06,.30)
	camera_sweep.shape = column
	camera_sweep.collide_with_areas = true
	camera_ray.collide_with_areas = true
	camera_ray.exclude = [player.get_rid()]
	# Sweeping a box through every triangle of a scanned prop can stall an
	# entire Web frame. Keep these bodies in the sight lines and player physics.
	camera_sweep.exclude = camera_ray.exclude + art.detailed_props
	player.landed.connect(on_landing)
	player.jumped.connect(on_jump)
	art.branches.disc.chime.connect(func(pitch: float): play_sound(art.keys.TONE,pitch))
	player.stance.stepped.connect(on_step)
	player.grab.palms_set.connect(on_grip)
	add_child(camera)
	camera.make_current()
	camera.fov = 54
	camera.far = 320
	if not lightweight:
		var quad:=QuadMesh.new()
		quad.size=Vector2(2,2)
		var focus:=ShaderMaterial.new()
		focus.shader=preload("res://game/distance_focus.gdshader")
		focus.render_priority=Material.RENDER_PRIORITY_MIN
		distance_focus=MeshInstance3D.new()
		distance_focus.mesh=quad
		distance_focus.material_override=focus
		distance_focus.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		camera.add_child(distance_focus)
		# The shader writes clip-space POSITION. Keep its culling bounds
		# out of the moving lights so panning never changes its GL program.
		distance_focus.position.z=-camera.far*.5 if web else -1.
	add_child(audio)
	add_child(footfall)
	stride_audio.max_polyphony=2
	add_child(stride_audio)
	add_child(rooftop_ambience)
	var paint_layer:=CanvasLayer.new()
	paint_layer.layer=1
	paint_layer.visible=not lightweight
	add_child(paint_layer)
	paint_layer.add_child(oil_paint)
	oil_paint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	oil_paint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var paint_material:=ShaderMaterial.new()
	paint_material.shader=preload("res://game/oil_paint.gdshader")
	oil_paint.material=paint_material
	oil_paint.hide()
	oil_paint.visibility_changed.connect(update_focus)
	var data: ConfigFile
	if web:
		var snapshot: JavaScriptObject = web.initialSave()
		var choice := SAVE_FORMAT.load_data(str(snapshot.current),str(snapshot.previous),bool(snapshot.present))
		data=choice.data
		web.saveSource(choice.status)
	else:
		native_save=NATIVE_SAVE.new(record_path)
		data=native_save.load_snapshot()
	apply_save(data)
	player.reset_at(Islands.ROUTE[0])
	# The physics broad phase does not contain the new course in _ready.
	# Don't expose the resume button until its static support is confirmed.
	if not resume_point.is_empty():
		await get_tree().physics_frame
		if not valid_bookmark(resume_point): resume_point={}
	if web:
		web_callback = JavaScriptBridge.create_callback(web_command)
		warm_movement()
		RenderingServer.frame_post_draw.connect(func(): web.bindGame(web_callback), CONNECT_ONE_SHOT)
		RenderingServer.frame_post_draw.connect(draw_film_frame)
	else:
		var layer := CanvasLayer.new()
		layer.layer=2
		add_child(layer)
		native_label = Label.new()
		layer.add_child(native_label)
		native_label.position = Vector2(28,24)
		native_label.add_theme_font_size_override("font_size",22)
		native_label.add_theme_constant_override("outline_size",6)
	intro_camera()
	update_hud()

# WebGL compiles different programs inside and outside a point light,
# even for unshaded overlays. Draw both once under the opaque depot roof
# before input starts. Reuse the real materials, without moving live props.
func warm_movement() -> void:
	var samples:=Node3D.new()
	add_child(samples)
	var tile:=BoxMesh.new()
	var finishes: Array[Material]=[landing_guide.ink,player.foot_shadow.material,
		airmail.planes[0].get_active_material(0),airmail.trails,art.street_life.wind,
		art.street_life.paint,art.branches.lift.lit]
	# Camera occlusion swaps the tape measure to a shared alpha shader.
	if not art.branches.tape.translucent.is_empty():
		finishes.append(art.branches.tape.translucent.values()[0])
	finishes.append_array(art.model_finishes)
	for x: float in [0.,2.3]:
		for finish in finishes:
			var sample:=MeshInstance3D.new()
			sample.mesh=tile
			sample.material_override=finish
			sample.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sample.position=Vector3(x,-.18,-1.)
			sample.scale=Vector3.ONE*.01
			samples.add_child(sample)
	# The harbour crane is instanced and casts a shadow. Its two variants
	# can otherwise first appear when switching from the title camera.
	var beam:=MultiMeshInstance3D.new()
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.mesh=tile
	group.instance_count=1
	group.set_instance_transform(0,Transform3D.IDENTITY)
	beam.multimesh=group
	beam.material_override=art.material("bf8453")
	beam.position=Vector3(2.3,-.18,-1.)
	beam.scale=Vector3.ONE*.01
	samples.add_child(beam)
	# The tree batch intersects the television light at the depot.
	# Facing out to sea from the car drops that light from the frustum.
	# Warm the unlit instanced variant once, in the same hidden spot.
	var leaves:=MultiMeshInstance3D.new()
	leaves.multimesh=group
	leaves.material_override=art.street_life.groves.foliage
	leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaves.transform=beam.transform
	samples.add_child(leaves)
	RenderingServer.frame_post_draw.connect(samples.queue_free,CONNECT_ONE_SHOT)

func apply_save(data: ConfigFile) -> void:
	weekly.read(data)
	set_night(SAVE_FORMAT.read_bool(data,"display","night",false))
	quality.select(data.get_value("display","quality","auto"))
	apply_quality()
	summit_times.load_best(data.get_value("run","fastest_ascent",{}),Islands.Branches.STOPS)
	practice_times.load_records(data.get_value("practice","times",{}),PRACTICE_STOPS)
	practice_ghost.load_records(data.get_value("practice","ghosts",{}),practice_times.records)
	var unlocked: Variant = data.get_value("run","practice_unlocks",0)
	var splits: Dictionary = summit_times.best.get("splits",{})
	for id: int in PRACTICE_STOPS:
		if (unlocked is int and unlocked>=0 and (unlocked & (1<<id))!=0) or splits.has(id):
			practice_unlocks |= 1<<id
	segment_ghost.load_trace(data.get_value("run","segment_ghost",{}))
	segment_ghost.enabled=SAVE_FORMAT.read_bool(data,"controls","segment_ghost",true)
	art.lost_property.load_collected(data.get_value("discovery","lost_property",0))
	var costume: Variant=data.get_value("controls","character","courier")
	if costume is String and player.costumes.NAMES.has(costume): player.costumes.select(costume)
	show_route_ring=SAVE_FORMAT.read_bool(data,"controls","route_ring",false)
	show_landing_guide=SAVE_FORMAT.read_bool(data,"controls","landing_guide",true)
	manual_grip=SAVE_FORMAT.read_bool(data,"controls","manual_grip",true)
	rescue_hints=SAVE_FORMAT.read_bool(data,"controls","rescue_hints",true)
	best=SAVE_FORMAT.height(data,Islands.ROUTE,Islands.PREVIOUS_HEIGHTS)
	muted=SAVE_FORMAT.read_bool(data,"run","muted",false)
	var size_choice: Variant=data.get_value("controls","button_size","")
	if size_choice in ["compact","standard","large"]:
		button_size=size_choice
		if web: web.restoreButtonSize(button_size)
	var style: Variant=data.get_value("display","art_style","normal")
	oil_paint.visible=style is String and style=="oil"
	var stored: Variant = data.get_value("resume","foothold",{})
	if BOOKMARK.valid(stored): resume_point=stored
	var saved_time: Variant = data.get_value("resume","best_cs",0)
	if SAVE_FORMAT.integer_between(saved_time,0,SAVE_FORMAT.MAX_TIME_CS): resumed_best_cs=saved_time

func retry_save() -> void:
	if web: web.retrySave()
	elif native_save: native_save.retry()

func save_progress() -> void:
	# The landing signal runs inside player.step, before height and pickups.
	# Pause, interruption and direct calls outside this step still save immediately.
	if landing_save==LandingSave.DIRECT:
		save_record()
	else:
		landing_save=LandingSave.DIRTY

func save_record() -> void:
	var data := ConfigFile.new()
	data.set_value("run","best_height",best)
	if not summit_times.best.is_empty():
		data.set_value("run","fastest_ascent",summit_times.best)
	data.set_value("run","practice_unlocks",practice_unlocks)
	if art.lost_property.collected: data.set_value("discovery","lost_property",art.lost_property.collected)
	if not practice_times.records.is_empty(): data.set_value("practice","times",practice_times.records)
	if not practice_ghost.records.is_empty(): data.set_value("practice","ghosts",practice_ghost.records)
	var trace := segment_ghost.trace()
	if not trace.is_empty(): data.set_value("run","segment_ghost",trace)
	if not button_size.is_empty(): data.set_value("controls","button_size",button_size)
	data.set_value("controls","character",player.costumes.key)
	data.set_value("controls","route_ring",show_route_ring)
	data.set_value("controls","landing_guide",show_landing_guide)
	data.set_value("controls","manual_grip",manual_grip)
	data.set_value("controls","rescue_hints",rescue_hints)
	data.set_value("controls","segment_ghost",segment_ghost.enabled)
	data.set_value("run","muted",muted)
	data.set_value("display","art_style","oil" if oil_paint.visible else "normal")
	if not resume_point.is_empty(): data.set_value("resume","foothold",resume_point)
	if resumed_best_cs>0: data.set_value("resume","best_cs",resumed_best_cs)
	weekly.write(data)
	data.set_value("display","quality",quality.mode)
	if night: data.set_value("display","night",true)
	var text := SAVE_FORMAT.encode(data)
	if web: web.offerSave(text)
	elif native_save: native_save.offer(text)

func web_command(args: Array) -> void:
	if args.is_empty():
		return
	if film.active and not str(args[0]) in ["film","film_close","hide"]: return
	match str(args[0]):
		"film":
			if phase in ["paused","won"] and args.size()==4:
				var print_summit:=str(args[1])=="summit"
				if print_summit and not at_summit():return
				var stamp:=summit_times.clock(roundi(elapsed*100.)) if print_summit else ""
				film.begin(str(args[1]),float(args[2]),bool(args[3]),[landing_guide,landing_ring,player.heading,segment_ghost],stamp)
				if print_summit and film.active:
					var height:=.62*minf(1.,get_viewport().get_visible_rect().size.aspect())
					var axis:=Vector3(-.95,.4,.54) if args[3] else Vector3(.42,.23,1.)
					compose_summit(Vector3(.5,.5,height),axis.normalized())
					player.model.rotation=Vector3(0.,atan2(-.18,-1.),0.)
				if film.active:silence_run()
				if native_label and film.active: native_label.text="重播 · "+film.title+"    V 返回"
			return
		"film_close": film.close()
		"character":
			if phase=="intro" and args.size()==2 and player.costumes.NAMES.has(str(args[1])):
				player.costumes.select(str(args[1]))
				save_record()
		"start": start_run()
		"continue_ascent":
			if phase=="intro" and not resume_point.is_empty(): start_run(0,true)
		"weekly_preview":
			if phase=="intro": weekly.refresh()
		"weekly":
			if phase=="intro": start_run(0,false,Challenge.WEEKLY)
		"precision":
			if phase=="intro" or (challenge==Challenge.DRILL and phase in ["paused","won"]):
				start_run(0,false,Challenge.PRECISION)
		"drill":
			if phase!="won" or challenge not in [Challenge.PRECISION,Challenge.DRILL]: return
			if args.size()!=2 or not (args[1] is int or args[1] is float): return
			if args[1]>=precision.START and args[1]<precision.GOAL and args[1]==int(args[1]):
				start_run(int(args[1]),false,Challenge.DRILL)
		"practice":
			if phase=="intro" and args.size() in [2,3]:
				if args.size()==3 and str(args[2]) in practice_ghost.MODES: practice_ghost.mode=str(args[2])
				start_run(int(args[1]))
		"review_segment":
			if phase!="won" or practice_start or resumed_ascent or challenge!=Challenge.NONE or args.size()!=1: return
			var recommended: int=summit_review.get("practice",0)
			# start_run rechecks the unlock bit. Passing zero would abandon
			# the result and start a fresh official ascent.
			if recommended in PRACTICE_STOPS: start_run(recommended)
		"pause": toggle_pause()
		"hide": interrupt_run()
		"resume":
			if phase=="interrupted": resume_run()
		"menu": show_intro()
		"restart": start_run(practice_start,false,challenge)
		"mute":
			muted = not muted
			dispatch.muted=muted
			if muted:silence_run()
			save_record()
		"stick":
			if phase in ["playing","interrupted"] and args.size() == 3:
				stick = Vector2(float(args[1]),float(args[2])).limit_length()
				if phase=="interrupted" and not stick.is_zero_approx(): resume_run()
			return
		"look":
			if phase in ["playing","interrupted"] and args.size() == 3:
				orbit(float(args[1]),float(args[2]))
			return
		"zoom":
			if phase in ["playing","interrupted"] and args.size() == 2:
				var scale_factor := float(args[1])
				if is_finite(scale_factor) and scale_factor > 0:
					camera_reach = clampf(camera_reach/scale_factor,CLOSEST_ZOOM,FARTHEST_ZOOM)
					if phase=="interrupted": recenter_camera=true
			return
		"branch":
			if phase=="playing" and can_branch():
				alternate=not alternate
				face_target()
		"align":
			if phase == "playing": manual_align()
		"sprint":
			if phase in ["playing","interrupted"] and args.size()==2: sprint = bool(args[1])
		"route_ring","landing_guide","manual_grip","rescue_hints":
			if phase=="paused" and args.size()==2:
				set_hint(str(args[0]),bool(args[1]))
		"segment_ghost":
			if phase=="paused" and args.size()==2:
				segment_ghost.enabled=bool(args[1])
				if not segment_ghost.enabled: segment_ghost.hide()
				save_record()
		"button_size":
			if phase=="paused" and args.size()==2 and args[1] in ["compact","standard","large"]:
				button_size=args[1]
				save_record()
		"quality":
			if phase=="paused" and args.size()==2 and str(args[1]) in quality.MODES:
				quality.select(str(args[1]))
				apply_quality()
				save_record()
		"art_style":
			if phase=="paused" and args.size()==2 and args[1] in ["normal","oil"]:
				oil_paint.visible=args[1]=="oil"
				save_record()
		"night":
			if phase in ["intro","paused"] and args.size()==2 and args[1] is bool and args[1]!=night:
				set_night(args[1])
				save_record()
		"jump":
			if phase=="interrupted": resume_run()
			if phase == "playing": queue_jump()
			# The request may be buffered or rejected. Publish from on_jump.
			return
	update_hud()

func clear_controls() -> void:
	quality.reset_window()
	rescue_message=""
	landing_guide.hide()
	stick = Vector2.ZERO
	native_drag = false
	sprint = false
	player.jump_buffer = 0
	if web: web.clearInputs()

func can_branch() -> bool:
	return not precision.drill and not (challenge==Challenge.PRECISION and ledge==1) and Islands.Branches.FORKS.has(ledge)

func show_intro() -> void:
	film.reset()
	summit_view=Vector2.ZERO
	airmail.reset()
	dispatch.reset(false)
	player.animations.active=true
	art.street_life.flock.launch=INF
	if phase in ["playing","paused","interrupted"]: remember_foothold()
	phase = "intro"
	silence_run()
	challenge=Challenge.NONE
	summit_review={}
	precision.reset()
	weekly.refresh()
	practice_start=0
	practice_goal=0
	resumed_ascent=false
	segment_ghost.reset_run()
	ledge=0
	alternate=false
	art.branches.reset()
	art.platter.turn(0.)
	art.keys.reset()
	art.pickups.reset()
	clear_controls()
	player.reset_at(Islands.ROUTE[0])
	intro_camera()
	update_hud()

func practice_spawn(id: int) -> Vector3:
	# Start on the car's flat rear section. Its aiming centre is not a reliable
	# first contact on the imported collision mesh.
	return art.stop_position(id)+Vector3.BACK*.35 if id==12 else art.stop_position(id)

func valid_bookmark(point: Variant) -> bool:
	if not BOOKMARK.valid(point): return false
	var id: int = point.ledge
	# The detour is one timed sequence. Resume on the last permanent
	# support, never on a plate whose switch or timer would be reset.
	if id in art.branches.arcade.homes: return false
	if id==Islands.ROUTE.size()-1 or (id>=Islands.ROUTE.size() and not Islands.Branches.STOPS.has(id)): return false
	if point.checkpoint!=0 and point.checkpoint not in PRACTICE_STOPS: return false
	if point.foot.distance_to(art.stop_position(id))>=5.5 or point.charges>player.MAX_DOUBLE_CHARGES: return false
	var hit := player.ground_at(point.foot,.12)
	var body := hit.get("collider") as StaticBody3D
	return body!=null and not body is AnimatableBody3D and body.get_meta("ledge",-1)==id and \
		hit.normal.y>=cos(player.floor_max_angle) and absf(hit.position.y-point.foot.y)<=.075

func remember_foothold() -> void:
	if practice_start or not player.is_on_floor() or player.grab.active or player.spring_pad or player.track: return
	if player.hook.time_left>0. or (player.ability=="jet" and not player.jet_armed): return
	if player.velocity.slide(Vector3.UP).length_squared()>.49: return
	var id := player.grounded_ledge
	if id!=ledge or id<0 or id==Islands.ROUTE.size()-1 or (id==0 and player.jump_count==0 and falls==0): return
	var support := player.stance.support as StaticBody3D
	if not support or support is AnimatableBody3D or id in art.branches.arcade.homes: return
	var hit := player.ground_at(player.position,.12)
	if hit.get("collider")!=support or absf(hit.position.y-player.position.y)>.075: return
	var snapshot := {
		"version":BOOKMARK.VERSION,"ledge":id,"foot":player.position,"aim":player.aim,
		"yaw":camera_yaw,"pitch":camera_pitch,"reach":camera_reach,"alternate":alternate,
		"elapsed":elapsed,"falls":falls,"jumps":player.jump_count,"checkpoint":highest_checkpoint,
		"picked":art.pickups.taken(),"ability":player.ability,"seconds":player.ability_time,"charges":player.double_charges,
	}
	if not valid_bookmark(snapshot): return
	# Walking off a turntable onto its cabinet never changes the ledge ID.
	# Only a safe stop consumes the landing request.
	bookmark_clock=0.
	if snapshot!=resume_point:
		resume_point=snapshot
		save_progress()

func restore_foothold() -> void:
	var point := resume_point
	ledge=point.ledge
	elapsed=point.elapsed
	falls=point.falls
	highest_checkpoint=point.checkpoint
	practice_best=point.foot.y
	alternate=point.alternate and Islands.Branches.FORKS.has(ledge)
	camera_yaw=wrapf(point.yaw,-PI,PI)
	camera_pitch=clampf(point.pitch,deg_to_rad(9),deg_to_rad(72))
	camera_reach=clampf(point.reach,CLOSEST_ZOOM,FARTHEST_ZOOM)
	player.reset_at(point.foot)
	if ledge==13: bollard_origin=point.foot
	player.aim=point.aim.normalized()
	player.jump_count=point.jumps
	art.pickups.restore_taken(point.picked)
	player.equip(point.ability)
	player.ability_time=point.seconds
	player.double_charges=point.charges
	art.platter.turn(elapsed)
	art.branches.clock=fposmod(elapsed,art.branches.lift.PERIOD)
	art.branches.lift.advance(art.branches.clock)
	art.branches.fan.set_angle(elapsed*art.branches.fan.TURN_SPEED)
	notice="已返回上次企穩嘅位置"

func start_run(from_checkpoint := 0, restore := false, mode:=Challenge.NONE) -> void:
	if mode==Challenge.PRECISION:
		from_checkpoint=precision.START
		restore=false
	elif mode==Challenge.DRILL:
		if from_checkpoint<precision.START or from_checkpoint>=precision.GOAL: return
		restore=false
	elif mode==Challenge.WEEKLY:
		# Honour the displayed ticket when the book spans a Monday rollover.
		from_checkpoint=weekly.job().from
		restore=false
	elif from_checkpoint!=0 and (from_checkpoint not in PRACTICE_STOPS or (practice_unlocks & (1<<from_checkpoint))==0): return
	silence_run()
	jump_review.clear()
	if web: web.practiceMiss("")
	film.reset()
	summit_view=Vector2.ZERO
	airmail.reset()
	player.animations.active=true
	art.street_life.flock.launch=INF
	challenge=mode
	# Race, catch-up and section practice share a runner. Scored challenges
	# always use the courier's reference controls, regardless of appearance.
	player.run_trait=player.costumes.TRAITS[player.costumes.key] if mode==Challenge.NONE else player.Wardrobe.Trait.BALANCED
	summit_review={}
	dispatch.reset(mode==Challenge.NONE and from_checkpoint in [0,18],from_checkpoint==18)
	dispatch.muted=muted
	precision.reset(from_checkpoint+1 if mode==Challenge.DRILL else 0)
	weekly.result=""
	practice_start=from_checkpoint
	return_until=0.
	player.grab.manual=practice_start!=0 and manual_grip
	practice_goal=0
	if challenge==Challenge.PRECISION: practice_goal=precision.GOAL
	elif challenge==Challenge.DRILL: practice_goal=precision.drill
	elif challenge==Challenge.WEEKLY: practice_goal=weekly.job().goal
	elif practice_start: practice_goal=Islands.CHECKPOINTS[Islands.CHECKPOINTS.find(from_checkpoint)+1]
	practice_best=art.stop_position(from_checkpoint).y
	practice_times.finish_summary=""
	resumed_ascent=restore
	resumed_summary=""
	bookmark_clock=0.
	if not restore and not practice_start and not resume_point.is_empty():
		resume_point={}
		save_record()
	frame_aerial=false
	phase = "playing"
	elapsed = 0
	falls = 0
	highest_checkpoint = 0 if challenge!=Challenge.NONE else from_checkpoint
	summit_times.start_run()
	segment_ghost.reset_run()
	art.branches.reset()
	art.platter.turn(0.)
	art.keys.reset()
	art.pickups.reset()
	alternate=false
	ledge = from_checkpoint
	key_lead=0.
	aligned_on_stool=false
	sprinted_from_table=false
	clear_controls()
	camera_yaw = 0.0
	camera_pitch = deg_to_rad(24)
	notice = ""
	player.reset_at(practice_spawn(from_checkpoint))
	practice_ghost.begin(0 if challenge!=Challenge.NONE else from_checkpoint,player.position)
	if restore: restore_foothold()
	if ledge==18: dispatch.land(ledge,elapsed)
	pose_motion(Vector3(elapsed,0,0))
	if practice_start: face_target()
	game_camera(1.0,true)
	update_hud()

func silence_run() -> void:
	audio.stop()
	footfall.stop()
	stride_audio.stop()
	dispatch.voice.stop()
	art.keys.silence()
	rooftop_ambience.silence()

func toggle_pause() -> void:
	if phase in ["playing","interrupted"]:
		remember_foothold()
		phase = "paused"
		player.animations.active=false
		silence_run()
		clear_controls()
	elif phase == "paused":
		resume_run()
		return
	update_hud()

func interrupt_run() -> void:
	retry_save()
	if phase=="won":silence_run()
	if phase not in ["playing","interrupted"]: return
	remember_foothold()
	phase="interrupted" if touch_web else "paused"
	player.animations.active=false
	silence_run()
	clear_controls()
	update_hud()

func resume_run() -> void:
	player.animations.active=true
	phase="playing"
	player.resume_on_carrier=player.is_on_floor() and not player.get_platform_velocity().is_zero_approx()
	update_hud()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		interrupt_run()

func _input(event: InputEvent) -> void:
	if not web and event is InputEventKey and event.pressed and not event.echo and phase in ["paused","won"]:
		if event.physical_keycode==KEY_I and not film.postcard.is_empty():
			web_command(["film_close"] if film.active else ["film","postcard",1.,true])
			return
		var race:=not film.finish_result.is_empty()
		if event.physical_keycode==KEY_V or (race and event.physical_keycode==KEY_H):
			var pick:="finish" if race and event.physical_keycode==KEY_V else "highlight"
			web_command(["film_close"] if film.active else ["film",pick,.5,pick!="finish"])
			return
	if film.active: return
	if phase == "playing" and not web:
		if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			native_drag = event.pressed
		if event is InputEventMouseMotion and native_drag:
			var motion: Vector2 = event.relative / maxf(240.0,get_viewport().get_visible_rect().size.y)
			orbit(motion.x,motion.y)
	if event is InputEventKey and not event.echo:
		var key := event.physical_keycode as int
		if key == KEY_SPACE and phase == "playing":
			if event.pressed: queue_jump()
			get_viewport().set_input_as_handled()
		elif event.pressed:
			if key == KEY_ENTER and phase in ["won","intro"] and not web:
				start_run(practice_start,phase=="intro" and not resume_point.is_empty(),challenge)
			elif key==KEY_N and phase in ["intro","paused"] and not web:
				web_command(["night",not night])
			elif key==KEY_T and not web:
				web_command(["precision"])
			elif key>=KEY_1 and key<=KEY_5 and phase=="won" and not web:
				web_command(["drill",key-KEY_1+1])
			elif key==KEY_J and phase=="intro" and not web:
				web_command(["weekly"])
			elif key>=KEY_1 and key<=KEY_5 and phase=="intro" and not web:
				web_command(["character",player.costumes.NAMES.keys()[key-KEY_1]])
			elif key>=KEY_6 and key<=KEY_8 and phase=="intro" and not web:
				start_run(PRACTICE_STOPS[key-KEY_6])
			elif key==KEY_G and phase=="intro" and not web:
				practice_ghost.mode="fastest" if practice_ghost.mode=="clean" else "clean"
				update_hud()
			elif key==KEY_C and phase=="intro" and not web:
				web_command(["continue_ascent"])
			elif key in [KEY_ESCAPE,KEY_P]:
				toggle_pause()
			elif key == KEY_TAB and phase == "playing" and not web:
				web_command(["branch"])
			elif key == KEY_F and phase == "playing":
				manual_align()
			elif key == KEY_1 and phase == "paused" and not web:
				set_hint("route_ring",not show_route_ring)
			elif key == KEY_2 and phase == "paused" and not web:
				set_hint("landing_guide",not show_landing_guide)
			elif key == KEY_3 and phase == "paused" and not web:
				web_command(["art_style","normal" if oil_paint.visible else "oil"])
			elif key == KEY_4 and phase == "paused" and not web:
				web_command(["segment_ghost",not segment_ghost.enabled])
			elif key == KEY_5 and phase == "paused" and not web:
				set_hint("rescue_hints",not rescue_hints)
			elif key == KEY_6 and phase == "paused" and not web:
				set_hint("manual_grip",not manual_grip)
			elif key == KEY_R and phase == "won" and not web:
				web_command(["review_segment"])
			elif key == KEY_R and phase == "paused" and not web:
				start_run(practice_start,false,challenge)
			elif key == KEY_BACKSPACE and phase in ["paused","won"] and not web:
				show_intro()

func on_jump(from_spring: bool, ground_jump: bool) -> void:
	hud_clock=.06 # Refresh the trajectory and web HUD at the end of this tick.
	var fast:=ground_jump and player.air_speed>player.WALK_SPEED+.1
	dispatch.jump(ledge,elapsed,player.position,ground_jump,fast)
	if ledge==2 and fast: sprinted_from_table=true
	film.jump(elapsed,from_spring,ledge)
	if not practice_start and ground_jump:
		airmail.takeoff(elapsed,player.position.y)
	else:
		airmail.cancel()
	if ledge==0 and not from_spring and is_inf(art.street_life.flock.launch):
		art.street_life.flock.launch=elapsed
	if from_spring:
		notice="彈向"+art.stop_name(art.destination(ledge,false))
		play_sound(SPRING_SOUND,.9 if ledge==Islands.Branches.BED else 1.12)
	else:
		notice=""
		if not ground_jump:
			play_sound(JUMP_SOUND,1.12)
		else:
			play_sound(SPRINT_SOUND if fast else PUSH_SOUND,1.02 if player.jump_count%2 else .98)

func play_sound(stream: AudioStream, pitch := 1.0, level := -9.) -> void:
	if muted: return
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.volume_db = level
	audio.play()

func play_contact(index: int, volume: float, pitch: float) -> void:
	if muted or phase!="playing": return
	var sound := art.landing_sound(index)
	if stride_audio.stream!=sound: stride_audio.stream=sound
	stride_audio.volume_db=volume
	stride_audio.pitch_scale=pitch
	stride_audio.play()

func on_step(index: int, running: bool) -> void:
	# Piano notes already describe their own foot contacts.
	if index!=9: play_contact(index,-23. if running else -28.,1.42 if running else 1.27)

func on_grip(index: int) -> void:
	dispatch.cancel_attempt()
	airmail.cancel()
	film.grip(elapsed)
	play_contact(index,-23.,1.65)

func end_practice_flight(miss: bool) -> void:
	if jump_review.target_id<0: return
	if miss and web:
		var review:=jump_review.result(art.stop_name(jump_review.target_id))
		if not review.is_empty(): web.practiceMiss(JSON.stringify(review))
	jump_review.clear()

func finish_drill(index: int) -> void:
	if index==practice_goal:
		var points:=precision.land(index,player.position,Islands.ROUTE)
		play_sound(art.keys.TONE,1.5 if points==100 else 1.)
	precision.finish()
	phase="won"
	rooftop_ambience.silence()
	landing_guide.hide()
	hud_clock=.06

func on_landing(index: int, strength: float) -> void:
	if phase != "playing": return
	var photographed:=index==10 and ledge in [9,10,Islands.Branches.FAN] and not practice_start \
		and challenge==Challenge.NONE and film.takeoff.is_finite() \
		and art.upper_face(10,player.position,11)==Vector3.INF \
		and art.upper_face(10,film.photo_from,11)!=Vector3.INF and film.remember_postcard()
	film.land(elapsed,index)
	var earned_before:=dispatch.earned
	dispatch.land(index,elapsed,player.position)
	var highlight:=dispatch.reward.get_slice(" · ",0) if dispatch.earned!=earned_before else ""
	if not highlight.is_empty(): film.keep_stamp(dispatch.earned^earned_before,highlight,elapsed)
	if not practice_start:
		var forward:=index!=ledge and art.stage(index)>=art.stage(ledge)
		if airmail.land(elapsed,player.position,camera_yaw,forward,art.stage(index),index==Islands.ROUTE.size()-1):
			var wings:=airmail.formation_name()
			highlight=wings if highlight.is_empty() else wings+" · "+highlight
			# A stamp, the turntable rhythm and the final warning each need
			# their own space. A silent formation still counts for the film.
			var warning:=dispatch.finish_at>=elapsed and dispatch.finish_at-elapsed<=3.
			if dispatch.earned==earned_before and dispatch.beat_end<elapsed and not warning:
				var call:=airmail.formation_sound()
				if call: play_sound(call,1.05 if airmail.count>=6 else 1.,-13.)
				else: play_sound(art.keys.TONE,2. if airmail.count>=6 else 1.5)
	if photographed: dispatch.snap(elapsed,player.position,camera_yaw,camera_reach,airmail.launch.is_empty())
	if not highlight.is_empty():film.mark(highlight,elapsed)
	if strength>0. and not muted:
		footfall.stream=art.landing_sound(index)
		footfall.volume_db=lerpf(-24.,-9.,strength)
		footfall.pitch_scale=lerpf(1.12,.89,strength)
		footfall.play()
	if index!=Islands.Branches.AWNING or player.ability!="hook": frame_aerial=false
	if practice_start:
		end_practice_flight(art.stage(index)<art.stage(ledge))
		if challenge==Challenge.NONE and index!=practice_start: practice_ghost.land(index,elapsed)
	if challenge==Challenge.DRILL:
		# Settling onto the start pad isn't an attempt. A jump back onto
		# that same pad or landing on a different prop ends the attempt.
		if index!=practice_start or player.jump_count>0:
			ledge=index
			finish_drill(index)
		return
	if challenge==Challenge.PRECISION:
		var points:=precision.land(index,player.position,Islands.ROUTE)
		if points>=60 and index!=practice_goal:
			play_sound(art.keys.TONE,1.5 if points==100 else 1.)
	if art.stage(index) < art.stage(ledge):
		falls += 1
		notice = "下層平台接住咗你"
	elif index != ledge:
		notice = "跣腳時拉返向鋼樑，可以試扶邊" if index==16 else ""
	rescue_message=""
	if index!=ledge:
		alternate=false
		return_until=elapsed+3. if index in Islands.Branches.RESCUES and rescue_hints else 0.
	if practice_start==0 and not resumed_ascent:
		summit_times.land(index,elapsed,player.jump_count,falls)
		if index in PRACTICE_STOPS and (practice_unlocks & (1<<index))==0:
			practice_unlocks |= 1<<index
			save_progress()
	# With no section replay, retain the original cassette preview for
	# fastest only. Never label an official route as a zero-fall practice.
	var fallback:=practice_start==segment_ghost.START and practice_ghost.mode=="fastest" and practice_ghost.selected.is_empty()
	if index==segment_ghost.START and not resumed_ascent and (not practice_start or fallback):
		segment_ghost.enter_segment(elapsed,player.position,practice_start==0)
	elif index==segment_ghost.FINISH:
		segment_ghost.exit_segment(elapsed,player.position)
	ledge = index
	if index==8: aim_from_record()
	if index==13: bollard_origin=player.position
	if index in Islands.CHECKPOINTS and index>highest_checkpoint:
		highest_checkpoint=index
	art.branches.land(index)
	match index:
		8: notice="黑膠會帶住你轉，行返木邊可以企定"
		9: notice="沿白鍵行可以彈音階，行近黑鍵會踩到半音"
		Islands.Branches.TRACK: notice="順住橙槽滑，棋盤格起跳返滑板"
		Islands.Branches.CARGO_NET: notice="貨網接住咗你 · 沿網行高，再跳電纜轆"
		Islands.Branches.CARGO_PALLET: notice="由木棧板跳返貨櫃"
		Islands.Branches.PENDULUM: notice="擺向鋼樑、接近高位就起跳"
		Islands.Branches.LEVEL: notice="踩低近端，跑到紅刻度起跳"
		Islands.Branches.POLE: notice="沿桿行到高端，再跳洗衣機"
		Islands.Branches.LIFT: notice="搭到另一端，踏板放平就跳去晾衫架"
		Islands.Branches.DRAWER: notice="抽屜滑緊出嚟，跳去錄音帶！"
		Islands.Branches.BOARD: notice="木板向下傾，跳去太陽傘！"
		Islands.Branches.BED,Islands.Branches.COIL: notice="" if player.spring_pad else "跳落細圈先會彈起"
		Islands.Branches.SHEET: notice="被單接住咗你"
		Islands.Branches.AWNING: notice="布篷接住咗你，跳返木茶几"
	if practice_start and art.stage(index)>=practice_goal:
		phase = "won"
		rooftop_ambience.silence()
		landing_guide.hide()
		segment_ghost.hide()
		if challenge==Challenge.PRECISION:
			precision.finish()
		elif challenge==Challenge.WEEKLY:
			if weekly.finish(elapsed,falls): save_record()
		else:
			var old: Dictionary=practice_times.records.get(practice_start,{})
			if practice_times.finish(practice_start,elapsed,falls):
				practice_ghost.finish(practice_start,elapsed,player.position,old,practice_times.records[practice_start])
				save_record()
		play_sound(ARRIVAL_SOUNDS.get(dispatch.arrival,SUMMIT_SOUND))
	elif index == Islands.ROUTE.size()-1:
		phase = "won"
		rooftop_ambience.silence()
		landing_guide.hide()
		resume_point={}
		if resumed_ascent:
			var time := roundi(elapsed*100.)
			if resumed_best_cs==0 or time<resumed_best_cs: resumed_best_cs=time
			resumed_summary="續玩登頂 %s · 續玩最快 %s" % [summit_times.clock(time),summit_times.clock(resumed_best_cs)]
		else:
			segment_ghost.finish_ascent(elapsed)
			summit_review=summit_times.review(Islands.CHECKPOINTS,practice_unlocks)
			best=maxf(best,snappedf(player.position.y,.1))
		save_record()
		play_sound(ARRIVAL_SOUNDS.get(dispatch.arrival,SUMMIT_SOUND))
	elif index!=0:
		bookmark_clock=2.
	hud_clock = .06 # Publish the landing after this tick's height and pickup updates.

func keyboard_move() -> Vector2:
	return Vector2(
		int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		int(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - int(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))

func world_move() -> Vector2:
	var move := (keyboard_move()+stick).limit_length()
	return move.rotated(-camera_yaw)

func queue_jump() -> void:
	player.request_jump(world_move())

func set_hint(which: String, enabled: bool) -> void:
	if which=="route_ring": show_route_ring = enabled
	if which=="landing_guide":
		show_landing_guide=enabled
		if not enabled: landing_guide.hide()
	if which=="manual_grip":
		manual_grip=enabled
		player.grab.manual=practice_start!=0 and enabled
	if which=="rescue_hints":
		rescue_hints=enabled
		rescue_message=""
		return_until=0.
	save_record()
	update_hud()

func direction_arrow(offset: Vector3) -> String:
	var screen:=Vector2(offset.x,offset.z).rotated(camera_yaw)
	if screen.length_squared()<.01: return "◎"
	return ["→","↘","↓","↙","←","↖","↑","↗"][posmod(roundi(screen.angle()/(PI/4.)),8)]

func refresh_guidance(move: Vector2, delta: float) -> void:
	rescue_message=""
	if phase!="playing" or player.grab.active: return
	var target:=art.destination(ledge,alternate)
	var falling:=rescue_hints and not player.is_on_floor() and player.velocity.y<0. and target>=0
	# Below the highest reachable handhold. Reuse the marker's first solid
	# contact, never the nearest object by distance or the last frame's mark.
	var missed:=falling and player.position.y+player.grab.HAND_HEIGHT<art.stop_position(target).y
	if show_landing_guide or missed:
		landing_guide.refresh(player,move,delta)
		var catch_id:=landing_guide.predicted_ledge
		if missed and catch_id in Islands.Branches.RESCUES and catch_id!=ledge:
			rescue_message="%s 落點 · %s" % [direction_arrow(landing_guide.global_position-player.position),art.stop_name(catch_id)]
		if not show_landing_guide: landing_guide.hide()
	if rescue_hints and player.is_on_floor() and elapsed<return_until and not alternate and ledge in Islands.Branches.RESCUES and not aiming_at_aerial():
		rescue_message="%s 接返主線 · %s" % [direction_arrow(art.stop_position(target)-player.position),art.stop_name(target)]

func pose_motion(motion: Vector3) -> void:
	player.costumes.pose_scarf(motion)
	art.media.pose(motion)
	art.street_life.advance(motion.x)

func _physics_process(delta: float) -> void:
	if phase=="interrupted" and recenter_camera: game_camera(delta,true)
	if phase != "playing": return
	elapsed += delta
	art.platter.turn(elapsed)
	art.branches.advance(delta,player.grounded_ledge if player.is_on_floor() else -1,player.position)
	landing_guide.follow_support()
	var turn := int(Input.is_physical_key_pressed(KEY_E)) - int(Input.is_physical_key_pressed(KEY_Q))
	if turn != 0: orbit(turn*delta*2.1/3.55,0)
	var move := world_move()
	var leaving:=practice_start!=0 and player.is_on_floor()
	var before:=player.position
	landing_save=LandingSave.COLLECTING
	player.step(delta,move,sprint or Input.is_physical_key_pressed(KEY_SHIFT),camera)
	if player.costumes.extension>0. or player.grab.active or player.hook.time_left>0.:
		# The palms arrive with the body, then relax over the last few frames
		# of recovery. The hook line already terminates at the outstretched hand.
		var reach:=move_toward(player.costumes.extension,0.,delta/.12)
		if player.hook.time_left>0.:reach=1.
		elif player.grab.active:reach=smoothstep(0.,player.grab.SETTLE_TIME,player.grab.elapsed)
		player.costumes.set_reach(reach)
	if player.hook.time_left>0.: dispatch.cancel_attempt()
	dispatch.advance(elapsed,player.position)
	if player.hook.time_left>0. or player.grab.active: airmail.cancel()
	airmail.advance(elapsed)
	var pace:=Vector2(player.velocity.x,player.velocity.z).length()
	pose_motion(Vector3(elapsed,minf(1.,pace/5.),clampf(player.velocity.y/9.,-1.,1.)))
	if practice_start and phase=="playing" and not player.is_on_floor():
		if leaving:
			var target:=art.destination(ledge,alternate)
			if target>=0:
				jump_review.begin(target,before,approach_point(target),player.get_real_velocity(),player.GRAVITY)
		if jump_review.target_id>=0:
			jump_review.record(player.position,approach_point(jump_review.target_id),delta)
	if phase=="playing":
		if practice_start and challenge==Challenge.NONE: practice_ghost.record(elapsed,player.position)
		if practice_start and not practice_ghost.selected.is_empty():
			var replay:=practice_ghost.selected
			segment_ghost.play_trace(replay.samples,elapsed,player.position,replay.breaks)
		else:
			segment_ghost.advance(elapsed,player.position)
	art.keys.advance(delta,player.is_on_floor() and player.grounded_ledge==9,player.position,muted)
	if player.hook.time_left>0: landing_guide.hide()
	if player.is_on_floor() and player.grounded_ledge>=0 and not player.grab.active:
		var foot_height:=snappedf(player.position.y,.1)
		if practice_start or resumed_ascent:
			practice_best=maxf(practice_best,foot_height)
		elif phase=="playing" and foot_height>best:
			best=maxf(best,foot_height)
			save_progress()
	if phase=="playing":
		var found:=art.pickups.collect(player.position,delta)
		if found!="":
			player.equip(found)
			notice="執到"+str(art.pickups.ITEMS[found][0])
			play_sound(JUMP_SOUND,1.55)
		if not practice_start and player.is_on_floor():
			var item := art.lost_property.collect(player.grounded_ledge,player.position)
			if not item.is_empty():
				notice="尋回失物 · "+item
				play_sound(JUMP_SOUND,1.68)
				save_progress()
		if not practice_start:
			bookmark_clock+=delta
			if bookmark_clock>=2. and player.is_on_floor():
				remember_foothold()
	var changed:=landing_save==LandingSave.DIRTY
	landing_save=LandingSave.DIRECT
	if changed: save_record()
	if player.position.y < -9:
		film.takeoff=Vector3.INF
		airmail.cancel()
		dispatch.cancel_attempt()
		if practice_start: end_practice_flight(true)
		clear_controls()
		if challenge==Challenge.DRILL:
			finish_drill(-1)
			update_hud()
			return
		if practice_start: segment_ghost.reset_run()
		else: segment_ghost.street_fall()
		var count := player.jump_count
		falls += 1
		alternate=false
		ledge = practice_start
		player.reset_at(practice_spawn(practice_start))
		if practice_start and challenge==Challenge.NONE: practice_ghost.record(elapsed,player.position,true)
		player.jump_count = count
		notice = "返回練習起點" if practice_start else "跌返街面，返到起點"
		if challenge==Challenge.WEEKLY: notice="返回委託起點"
		if challenge==Challenge.PRECISION: notice="返回腳凳 · 已計分嘅落點會保留"
		camera_yaw = 0.0
		camera_pitch = deg_to_rad(24)
		if practice_start: face_target()
		game_camera(delta,true)
	else:
		game_camera(delta)
	film.capture(elapsed,dispatch.result if phase=="won" else "")
	if phase=="playing" and not muted: rooftop_ambience.blend(player.position.y,delta)
	hud_clock += delta
	if player.grab.active or (player.is_on_floor() and move.is_zero_approx() and not player.coasting()): landing_guide.hide()
	if hud_clock >= 0.06:
		refresh_guidance(move,delta)
		hud_clock = 0
		update_hud()

func intro_camera() -> void:
	camera.fov = 52
	camera.position = Vector3(3.85+sin(menu_time*0.11)*0.21,3.07,6.42)
	var viewport_size := get_viewport().get_visible_rect().size
	var portrait := viewport_size.x < viewport_size.y
	camera.look_at(Vector3(.1 if portrait else -4.14,.38 if portrait else 2.29,-3.5), Vector3.UP)
	dispatch.at_berth(menu_time,portrait)

func orbit(dx: float, dy: float) -> void:
	frame_aerial=false
	recenter_camera = true
	camera_yaw = wrapf(camera_yaw-dx*3.55,-PI,PI)
	camera_pitch = clampf(camera_pitch+dy*2.25,deg_to_rad(9),deg_to_rad(72))
	if ledge==1 and not alternate and player.is_on_floor() and absf(dx)>.0001 and absi(bearing(to_target(2)))<=6:
		aligned_on_stool=true

func manual_align() -> void:
	if ledge==1 and not alternate and player.is_on_floor(): aligned_on_stool=true
	if ledge==13 and player.is_on_floor(): bollard_origin=player.position
	face_target()

func aim_from_record() -> void:
	# The near grooves carry a runner towards the back of the piano. Lead
	# towards the white keys, sampling once so waiting never turns the view.
	var disc:=art.platter
	var arm:=(player.position-disc.global_position).slide(Vector3.UP)
	# A sole at the bevel may step onto stationary wood. Leave a small
	# clearance there so a sliver of support cannot shift an established line.
	var margin:=disc.RADIUS-arm.length()-Climber.FOOT_RADIUS
	var support:=smoothstep(Climber.FOOT_RADIUS*.1,Climber.FOOT_RADIUS*.65,margin)
	var moving:=arm.rotated(Vector3.UP,-disc.SPEED*.16)
	key_lead=.50*support*smoothstep(0.,Climber.FOOT_RADIUS,-moving.x)

func climb_step(next: int) -> Vector3:
	if not rescue_hints or not player.is_on_floor() or player.grab.active or player.grounded_ledge!=ledge:
		return Vector3.INF
	if player.ability in ["jet","double"] or player.hook.time_left>0.: return Vector3.INF
	return art.upper_face(ledge,player.position,next)

# Hold the same bearing target through takeoff, flight and practice review.
# At the back of the bollard the normal line clips the container corner.
# Aim tangent to the boot there, then intersect the real deck farther along.
func container_approach() -> Vector3:
	var top: Vector3=Islands.ROUTE[14]
	var target:=top+Vector3.BACK*.84
	var half:=Islands.CONTAINER_SIZE*.5
	var near_z:=top.z+half.z
	var run:=maxf(.01,top.x-half.x-bollard_origin.x)
	var clearance:=near_z+Climber.FOOT_RADIUS+.007
	var slope:=minf(-.001,(clearance-bollard_origin.z)/run)
	var depth:=bollard_origin.z+slope*(target.x-bollard_origin.x)
	if depth<=target.z: return target
	target.z=minf(near_z-.09,depth)
	target.x=clampf(bollard_origin.x+(target.z-bollard_origin.z)/slope,top.x,top.x+half.x-.15)
	return target

func approach_point(next: int) -> Vector3:
	if ledge==8 and next==9:return Islands.ROUTE[9]+Vector3.BACK*key_lead
	if ledge==13 and next==14:return container_approach()
	return art.stop_position(next)

# Horizontal vector shared by the compass and the deliberate recenter action.
# Reading a bearing must not rotate the camera or arm a grapple.
func to_target(next: int, step:=Vector3.INF) -> Vector3:
	if step!=Vector3.INF: return step-player.position
	var target:=art.aerial.global_position if aiming_at_aerial() else approach_point(next)
	if next==Islands.Branches.PENDULUM: target=art.branches.pendulum.low_point
	if next==Islands.Branches.LIFT: target=art.branches.lift.boarding_point()
	if ledge==Islands.Branches.TAPE and player.is_on_floor():
		var tape:=art.branches.tape
		if tape.cycle<0. and not tape.on_hook(player.position):
			target=tape.blade.to_global(Vector3.BACK*.14)
	var offset:=target-player.position
	if ledge==Islands.Branches.PENDULUM and player.is_on_floor():
		# Align for the outgoing crest even if the rider taps at the bottom.
		var bob:=art.branches.pendulum
		offset-=bob.bob_at(bob.ANGLE)-bob.position
	elif ledge==Islands.Branches.LIFT and player.is_on_floor():
		offset-=art.branches.lift.exit_dock-art.branches.lift.position
	return offset

func bearing(offset: Vector3) -> int:
	var screen:=Vector2(offset.x,offset.z).rotated(camera_yaw)
	if screen.is_zero_approx(): return 0
	return roundi(rad_to_deg(atan2(screen.x,-screen.y))/3.)*3

func face_target() -> void:
	var next:=art.destination(ledge,alternate)
	if next<0: return
	# Returning from the fan is also an explicit re-aim after the disc moved.
	if ledge==8 and next==9 and player.is_on_floor(): aim_from_record()
	frame_aerial=aiming_at_aerial()
	var offset:=to_target(next,climb_step(next))
	var direction := Vector2(offset.x,offset.z).normalized()
	if direction.is_zero_approx(): return
	recenter_camera = true
	camera_yaw = atan2(-direction.x,-direction.y)
	camera_pitch = deg_to_rad(26)
	if player.is_on_floor(): player.aim = direction

func boom_clearance(back: Vector3) -> float:
	camera_sweep.motion = back*camera_reach
	var space:=get_world_3d().direct_space_state
	var travel:=space.cast_motion(camera_sweep)
	var swept_distance := maxf(.42,travel[0]*camera_reach-.12) if travel[0]<1. else camera_reach
	# The eye sits higher than the swept column's origin. A shortened boom
	# can still see through an overhead girder, so check the actual sight lines.
	var distance:=swept_distance
	camera_ray.to=player.position+Vector3.UP*1.08+back*swept_distance
	for h: float in [.06,.12,.38,.65,.90,1.12,player.BODY_HEIGHT+.10]:
		camera_ray.from=player.position+Vector3.UP*h
		var hit:=space.intersect_ray(camera_ray)
		if not hit.is_empty():
			var fraction:=camera_ray.from.distance_to(hit.position)/camera_ray.from.distance_to(camera_ray.to)
			distance=minf(distance,maxf(.42,fraction*swept_distance-.16))
	# The scanned props are deliberately excluded from the expensive box
	# sweep. On a lower shelf the centre ray can just skim the rim while one
	# shoe disappears. Test the stance width only on those recessed surfaces.
	if distance>=FULL_BODY_DISTANCE and ledge in [7,10,12] and player.is_on_floor() and player.position.y<Islands.ROUTE[ledge].y-.28:
		var side:=Vector3(back.z,0,-back.x).normalized()*.22
		for sign_x: float in [-1.,1.]:
			camera_ray.from=player.position+Vector3.UP*.10+side*sign_x
			var hit:=space.intersect_ray(camera_ray)
			if not hit.is_empty():
				var fraction:=camera_ray.from.distance_to(hit.position)/camera_ray.from.distance_to(camera_ray.to)
				distance=minf(distance,maxf(.42,fraction*swept_distance-.16))
	return distance

func game_camera(delta: float, snap := false) -> void:
	const MIN_DISTANCE := 1.95
	const LOW := deg_to_rad(3.)
	const HIGH := deg_to_rad(78.)
	var pivot := player.position+Vector3.UP*1.08
	var horizontal := Vector3(sin(camera_yaw),0,cos(camera_yaw))
	var axis := horizontal.cross(Vector3.UP)
	# The column starts just above the sole and includes the head. Sweeping
	# its volume catches rails and board edges at any height in between.
	camera_sweep.transform.origin = player.position+Vector3.UP*(.09+player.BODY_HEIGHT*.5)
	var pitch := camera_pitch
	var back := horizontal.rotated(axis,pitch)
	var distance := boom_clearance(back)
	for limit: float in [HIGH,LOW]:
		var candidate_pitch := camera_pitch
		while distance < FULL_BODY_DISTANCE and not is_equal_approx(candidate_pitch,limit):
			candidate_pitch = move_toward(candidate_pitch,limit,deg_to_rad(8))
			var candidate := horizontal.rotated(axis,candidate_pitch)
			var clearance := boom_clearance(candidate)
			# Under a low ceiling there may be more room below the obstacle.
			if clearance >= FULL_BODY_DISTANCE or clearance > distance+.08:
				pitch = candidate_pitch
				back = candidate
				distance = clearance

	var offset := pitch-camera_pitch
	if not snap and not is_equal_approx(camera_pitch_offset,offset):
		var rate := 3.5 if absf(offset)>absf(camera_pitch_offset) else 1.4
		var eased := move_toward(camera_pitch_offset,offset,rate*delta)
		eased = clampf(eased,LOW-camera_pitch,HIGH-camera_pitch)
		var direction := horizontal.rotated(axis,camera_pitch+eased)
		var clearance := boom_clearance(direction)
		# Ease through open space. Cross a lip immediately if an intermediate
		# angle would push the eye into the climber.
		if clearance >= minf(MIN_DISTANCE,distance):
			offset = eased
			back = direction
			distance = clearance
	camera_pitch_offset = offset
	if snap or distance < camera_distance:
		camera_distance = distance
	else:
		var eased := lerpf(camera_distance,distance,1.-exp(-7.*delta))
		camera_distance = maxf(minf(distance,MIN_DISTANCE),eased)
	camera.position = pivot+back*camera_distance
	# Keep a small foot adjustment inside the frame without moving the view.
	# Use the centred collision-safe boom whenever the offset sightline closes.
	var feet := Vector2(player.position.x,player.position.z)
	var lag := Vector2.ZERO
	var lift:=0.
	if not snap and not recenter_camera and camera_distance >= camera_reach-.001 and not tracking_aerial():
		lag = (camera_anchor-feet).limit_length(CAMERA_FREE_STEP)
		# Let the runner rise into the frame and absorb the last few centimetres
		# on landing. Keep the manual aim and test the combined sightline once.
		var travel:=move_toward(player.velocity.y,0.,1.3)
		lift=lerpf(camera_lift,clampf(-travel*.068,-.31,.19),1.-exp(-16.*delta))
		if absf(lift)<.001: lift=0.
		var shift := Vector3(lag.x,lift,lag.y)
		if shift.length_squared()>.000001 and boom_clearance(back+shift/camera_reach)>=camera_reach:
			camera.position += shift
		else:
			lag = Vector2.ZERO
			lift=0.
	camera_lift=lift
	camera_anchor = feet+lag
	recenter_camera = false
	frame_climber(back,delta,snap)

func frame_climber(back: Vector3, delta: float, snap: bool) -> void:
	var framing := -back
	var pace:=Vector2(player.velocity.x,player.velocity.z).length()
	var widen:=smoothstep(Climber.WALK_SPEED,Climber.RUN_SPEED,pace)*3.4
	speed_view=0. if snap else lerpf(speed_view,widen,1.-exp(-8.*delta))
	var field_of_view := 59.+speed_view
	if camera_distance < FULL_BODY_DISTANCE:
		var feet := camera.position.direction_to(player.position)
		var head := camera.position.direction_to(player.position+Vector3.UP*(player.BODY_HEIGHT+.12))
		var middle := (feet+head).normalized()
		framing = framing.slerp(middle,1.-smoothstep(1.65,FULL_BODY_DISTANCE,camera_distance))
		var span := 2.*maxf(framing.angle_to(feet),framing.angle_to(head))
		field_of_view = clampf(rad_to_deg(span)+5.,59.,78.)
	if tracking_aerial():
		# Keep the marked antenna and takeoff edge in the same shot. Turning
		# the view by hand immediately returns control to the player.
		var forward:=Vector3(-sin(camera_yaw),0,-cos(camera_yaw))
		var low:=player.position-camera.position
		var high:=art.aerial.global_position+Vector3.UP*.30-camera.position
		var bottom:=atan2(low.y,low.dot(forward))
		var top:=atan2(high.y,high.dot(forward))
		if high.dot(forward)>0 and top>bottom:
			field_of_view=clampf(maxf(field_of_view,rad_to_deg(top-bottom)+12.),59.,78.)
			var half_angle:=deg_to_rad(field_of_view*.5-5.)
			var pitch:=clampf(asin(framing.y),minf(top-half_angle,bottom+half_angle),bottom+half_angle)
			framing=forward*cos(pitch)+Vector3.UP*sin(pitch)
	if snap or field_of_view > camera.fov:
		camera.fov = field_of_view
	else:
		camera.fov = move_toward(camera.fov,field_of_view,delta*60.)
	camera.look_at(camera.position+framing,Vector3.UP)

func set_night(enabled: bool) -> void:
	night=enabled
	env.sky.sky_material.set_shader_parameter("night",night)
	env.ambient_light_color=Color("8ab9ff") if night else Color("c4daec")
	env.ambient_light_energy=.59 if night else .505
	env.fog_light_color=Color("274067") if night else Color("f6c599")
	env.fog_density=.0018 if night else .0023
	art.set_night(night)
	if distance_focus: distance_focus.material_override.set_shader_parameter("night",night)
	player.costumes.kit.reflect_harbour(art.concrete.get_shader_parameter("reflection"))
	if web: web.nightScene(night)

func update_focus() -> void:
	var economy:=not distance_focus or quality.level==2
	if distance_focus:
		distance_focus.visible=not oil_paint.visible and not economy
	art.set_economy(economy)

func apply_quality() -> void:
	update_focus()
	if not adjust_rendering: return
	art.street_life.detail_level(quality.level)
	web.renderQuality(quality.mode,quality.level)

# Copy a frame before the WebGL back buffer is discarded. No readback or
# encoder runs during normal gameplay.
func draw_film_frame() -> void:
	if film.active and web:
		web.filmFrame(film.cursor,film.duration(),film.caption(),film.photograph)

func at_summit() -> bool:
	return phase=="won" and challenge==Challenge.NONE and ledge==Islands.ROUTE.size()-1

# The results camera only owns the live scene after capture of the real landing.
# Keep the feet on their actual contact point, even for a landing on the rim.
func frame_summit() -> void:
	var size:=get_viewport().get_visible_rect().size
	if size==summit_view or size.y<=0.: return
	if summit_view==Vector2.ZERO:
		player.celebrate(dispatch.arrival)
	summit_view=size
	var frame:=Vector3(.28,.5,.58)
	if web:
		var space: JavaScriptObject=web.summitFrame()
		frame=Vector3(space.x,space.y,space.height)
	compose_summit(frame,Vector3(.42,.23,1.).normalized())
	var face:=camera.global_position-player.global_position
	player.model.rotation=Vector3(0.,atan2(-face.x,-face.z),0.)

func compose_summit(frame:Vector3,axis:Vector3)->void:
	var size:=get_viewport().get_visible_rect().size
	camera.fov=36.
	camera.global_basis=Basis.looking_at(-axis)
	var half:=tan(deg_to_rad(camera.fov*.5))
	var distance:=1.35/(2.*half*frame.z)
	var centre:=player.global_position+Vector3.UP*.62
	# Project the centre of the body into the part of the viewport left by the ticket.
	var offset:=Vector3((1.-2.*frame.x)*half*size.aspect(),(2.*frame.y-1.)*half,1.)
	camera.global_position=centre+camera.global_basis*offset*distance

func _process(delta: float) -> void:
	if film.active:
		film.advance(delta)
		if native_label and film.decider: native_label.text="重播 · "+film.caption()+"    V 返回"
		art.branches.tape.clear_foreground(camera.position,player.model.global_position)
		return
	if adjust_rendering and phase=="playing" and quality.sample(delta):
		apply_quality()
	if phase == "intro":
		menu_time += delta
		pose_motion(Vector3(menu_time,0,0))
		intro_camera()
	elif at_summit():
		frame_summit()
	art.branches.tape.clear_foreground(camera.position,player.position)

func marker_bounds(marker: Node3D, span: float, viewport_size: Vector2) -> Rect2:
	if not marker.visible or camera.is_position_behind(marker.global_position): return Rect2()
	var bounds:=Rect2(camera.unproject_position(marker.global_position)/viewport_size,Vector2.ZERO)
	for x: float in [-.5,.5]:
		for z: float in [-.5,.5]:
			var corner:=marker.to_global(Vector3(x,0,z)*span)
			if camera.is_position_behind(corner): return Rect2()
			bounds=bounds.expand(camera.unproject_position(corner)/viewport_size)
	return bounds

func climber_screen_bounds(viewport_size: Vector2) -> Rect2:
	var foot:=player.global_position
	var head:=foot+Vector3.UP*(player.BODY_HEIGHT+.12)
	var radius:=player.FOOT_RADIUS+.06
	var side:=camera.global_basis.x*radius
	var depth:=side.cross(Vector3.UP)
	var bounds:=Rect2(camera.unproject_position(foot)/viewport_size,Vector2.ZERO)
	for centre: Vector3 in [foot,head]:
		for offset: Vector3 in [side+depth,side-depth,-side+depth,-side-depth]:
			var point:=centre+offset
			if camera.is_position_behind(point):return Rect2(0,0,1,1)
			bounds=bounds.expand(camera.unproject_position(point)/viewport_size)
	return bounds

func aiming_at_aerial() -> bool:
	return ledge==Islands.Branches.AWNING and player.ability=="hook"

func tracking_aerial() -> bool:
	return frame_aerial and ledge==Islands.Branches.AWNING and player.position.distance_squared_to(art.aerial.global_position)<25.

func flight_cue(stepping: bool) -> String:
	if phase!="playing": return ""
	if dispatch.finish_at>=0.: return dispatch.cue(ledge,elapsed)
	if stepping or player.grab.active or player.hook.time_left>0. or alternate or not rescue_message.is_empty():
		if dispatch.beat_end>elapsed: return "接拍　%.1f 秒"%dispatch.seconds_left(dispatch.beat_end,elapsed)
		return ""
	return dispatch.cue(ledge,elapsed)

func update_hud() -> void:
	# Keep the solar direction fixed for stable shadows. Higher rooftops
	# catch more of the amber light above the cool street canyon.
	var warmth:=smoothstep(5.,20.,player.position.y)
	art.street_life.wind.set_shader_parameter("breeze",smoothstep(3.,13.,player.position.y))
	light.light_color=Color("e7dddb").lerp(Color("c7d9ff"),warmth) if night else Color("ffdaa6").lerp(Color("ffc68f"),warmth)
	light.light_energy=.66+.055*warmth if night else .725+.045*warmth
	var next:=art.destination(ledge,alternate)
	if aiming_at_aerial(): next=3
	var step:=climb_step(next) if phase=="playing" else Vector3.INF
	var stepping:=step!=Vector3.INF
	var destination:="電視銅環" if aiming_at_aerial() else (art.stop_name(next) if next>=0 else "")
	var climb_tip:=""
	if stepping:
		destination=Islands.UPPER_FACES[ledge]
		climb_tip="輕推向前跳上"+destination
		if ledge==10 and step==Islands.ROUTE[10]:
			destination="相機頂"
			climb_tip="推盡向前跳上相機頂"
		elif ledge==10: climb_tip="輕推跳向鏡頭頂，半空放手"
		elif ledge==17: climb_tip="沿斜面行上紙盒頂"
		elif ledge==23: climb_tip="對住梯頂，輕推前逐級跳"
	var trial:=challenge in [Challenge.PRECISION,Challenge.DRILL]
	if trial and phase=="playing" and precision.next_target()<=precision.GOAL:
		precision.show_target(Islands.ROUTE[precision.next_target()],elapsed)
	else: precision.hide()
	landing_ring.visible = show_route_ring and phase == "playing" and next>=0 and not trial
	if landing_ring.visible and not stepping and art.branches.bodies.has(next):
		landing_ring.visible = art.branches.bodies[next].collision_layer!=0
	if landing_ring.visible:
		var target:=step if stepping else approach_point(next)
		landing_ring.scale=Vector3.ONE*(.6 if ledge==13 and next==14 else 1.)
		if ledge==8 and next==9 and key_lead>.30: landing_ring.scale=Vector3.ONE*.55
		# Leave the ring above raised fittings such as keys and tape reels.
		var visible_top: float = {6:.12,9:.095,14:.06,17:.055,24:.10}.get(next,.05)
		landing_ring.position = target+Vector3.UP*visible_top
	var height := maxf(0.0,player.position.y)
	var goal := practice_goal if practice_start else Islands.ROUTE.size()-1
	var remaining := 0.0 if phase=="won" else snappedf(snappedf(maxf(0.,Islands.ROUTE[goal].y-player.position.y),.01),.1)
	var checkpoint_name:=art.stop_name(highest_checkpoint) if highest_checkpoint>0 else ""
	var course:=to_target(next,step) if phase=="playing" and next>=0 else Vector3.ZERO
	var preview: String=Islands.Branches.PREVIEWS[Islands.Branches.FORKS[ledge]] if can_branch() and not alternate else ""
	var rider_hint:=""
	if phase=="playing" and player.is_on_floor() and not player.grab.active:
		rider_hint=art.branches.arcade.hint(ledge)
		if ledge==Islands.Branches.DISC: rider_hint=art.branches.disc.hint()
		if ledge==Islands.Branches.TAPE:
			rider_hint=art.branches.tape.rider_hint(player.position)
		elif player.grounded_ledge==Islands.Branches.FAN and not player.jet_armed:
			rider_hint=art.branches.fan.rider_hint(player.position,art.stop_name(next))
		# A corner landing on the peg can leave a metre more to run than
		# starting at the hinge. Leave the short jump and spring route alone.
		elif ledge==20 and player.grounded_ledge==20 and next==21 and not alternate \
				and rescue_hints and notice.is_empty() and rescue_message.is_empty() \
				and player.ability.is_empty() and course.slide(Vector3.UP).length_squared()>4.5*4.5:
			rider_hint="夾尾較遠 · 推盡加速跳"
	var approach:=""
	if phase=="playing" and alternate and not stepping and player.is_on_floor() and not player.grab.active:
		approach=art.branches.approach_hint(next,art.stop_name(art.destination(next,false)))
	var grip_action:=""
	if player.grab.active: grip_action="撐上" if player.grab.can_pull_up() else "攀爬中"
	var hand_prompt:=""
	if player.grab.active and player.grab.awaiting_pull:
		grip_action="扶邊"
		hand_prompt="✋ %s 推向邊緣捉實" % direction_arrow(player.grab.forward)
	var hook_hint:=""
	if player.ability=="hook":
		if player.hook.time_left>0: hook_hint="收索中"
		elif player.is_on_floor(): hook_hint="向銅環跳 · 再撳跳"
		elif player.hook.can_attach(player,camera): hook_hint="撳跳扣環"
		else: hook_hint="靠近並對準銅環"
	var brass:=art.material("80ffe0" if hook_hint=="撳跳扣環" or hook_hint=="收索中" else "e4a842")
	if art.aerial.material_override!=brass: art.aerial.material_override=brass
	var pace:=summit_times.pace_at(ledge,elapsed) if phase=="playing" and practice_start==0 and not resumed_ascent else ""
	var result: String = (summit_times.finish_summary if phase=="won" else summit_times.best_summary) if practice_start==0 else ""
	if practice_start and challenge==Challenge.NONE:
		var section_record := practice_times.record_line(practice_start)
		if phase=="won": result=practice_times.finish_summary
		elif segment_ghost.enabled and elapsed<practice_ghost.delta_until:
			pace=practice_ghost.delta_text
		else: pace=section_record
	if precision.drill:
		pace="瞄準金心 · 只計呢一跳"
		result=art.stop_name(practice_goal)+" · "+(("%d / 100 分" % precision.total()) if phase=="won" else "單跳特訓")
	elif trial:
		pace=precision.last_hit if not precision.last_hit.is_empty() else "金心 100 · 外圈 60 · 圈外 20"
		result=precision.report() if phase=="won" else "五跳挑戰 · %d / 500 分" % precision.total()
	elif challenge==Challenge.WEEKLY:
		pace="送到"+art.stop_name(practice_goal)
		result=weekly.result if phase=="won" else weekly.record_line()
	if resumed_ascent: result=resumed_summary
	var shown_best := practice_best if practice_start or resumed_ascent else best
	var practice_name := art.stop_name(practice_start) if practice_start else ""
	var resume_name := "%s · %.1f m" % [art.stop_name(resume_point.ledge),resume_point.foot.y] if not resume_point.is_empty() else ""
	if web:
		var practice_lines := {}
		if phase=="intro":
			for id: int in PRACTICE_STOPS:
				practice_lines[str(id)]=practice_times.record_line(id)
			practice_lines["ghosts"]={}
			for id: int in practice_ghost.records:
				practice_lines.ghosts[str(id)]=practice_ghost.records[id].keys()
		if phase in ["paused","won"]:
			web.filmReady(film.recent.size()>=2,film.moment if film.highlight.size()>=2 else "",film.available_stamps(),
				not film.finish_result.is_empty(),0 if film.postcard.is_empty() else (2 if ledge==10 else 1))
		if phase in ["intro","paused"]:
			var job:=weekly.job()
			web.delivery(job.label,art.stop_name(job.from),art.stop_name(job.goal),weekly.record_line(),weekly.stamps,job.stamp)
		var collection := JSON.stringify(art.lost_property.cards()) if phase in ["intro","paused"] else ""
		var message := notice if rider_hint.is_empty() else rider_hint
		if not rescue_message.is_empty() and not notice.begins_with("尋回失物"): message=rescue_message
		if not approach.is_empty(): message=approach
		if stepping and not notice.begins_with("尋回失物"): message=climb_tip
		if not hand_prompt.is_empty(): message=hand_prompt
		elif player.grab.active: message = "沿邊推可橫移，向外拉住放手" if player.grab.can_pull_up() else "爬緊上去"
		var show_pickups:=phase=="playing" and not player.spring_pad and not player.grab.active and player.hook.time_left<=0 and not tracking_aerial()
		var hint: Node3D=art.pickups.visible_hint(camera,player) if show_pickups else null
		var landing:=player.position+course
		var focus:=Vector2(-1,-1)
		var coins:=Rect2()
		if hint and next>=0 and not camera.is_position_behind(landing):
			focus=camera.unproject_position(landing)/get_viewport().get_visible_rect().size
		if hint: coins=dispatch.stamp_bounds(camera,get_viewport().get_visible_rect().size)
		web.update(phase,height,shown_best,mini(art.stage(ledge),goal),goal,sprint,elapsed,falls,player.jump_count,muted,message,destination,show_route_ring,show_landing_guide,can_branch(),art.stage(ledge)>=Islands.LAUNDRY_START,player.costumes.key,player.ability,player.ability_time,player.jet_armed,art.pickups.count,player.double_charges,art.pickups.ITEMS.size(),hook_hint,grip_action,"oil" if oil_paint.visible else "normal",summit_times.best_clock,result,pace,remaining,checkpoint_name,alternate,practice_unlocks,practice_name,segment_ghost.enabled,segment_ghost.best_ascent_cs>0,resume_name,resumed_ascent,JSON.stringify(practice_lines) if phase=="intro" else "",collection,manual_grip,rescue_hints,challenge==Challenge.WEEKLY,JSON.stringify(precision.marks) if challenge==Challenge.PRECISION else "",
			practice_start if precision.drill else 0,precision.chart() if trial and phase=="won" else "",
			airmail.count,airmail.remaining(elapsed),airmail.best,bearing(course),preview,aligned_on_stool,sprinted_from_table,focus.x,focus.y,stepping,
			flight_cue(stepping),dispatch.result,phase=="playing" and dispatch.finish_at>elapsed and dispatch.finish_at-elapsed<=3.,
			coins.position.x,coins.position.y,coins.end.x,coins.end.y,dispatch.rival(elapsed),
			JSON.stringify(summit_review) if not summit_review.is_empty() else "",
			dispatch.earned if dispatch.enabled and not dispatch.upper_only else -1,dispatch.duration(),dispatch.arrival,at_summit())
		if hint:
			var viewport_size:=get_viewport().get_visible_rect().size
			var centre:=camera.unproject_position(hint.global_position)/viewport_size
			var frame:=art.pickups.frame_bounds(camera,hint)
			var first:=frame.position/viewport_size
			var last:=frame.end/viewport_size
			var climber:=climber_screen_bounds(viewport_size)
			var mark:=marker_bounds(landing_guide,landing_guide.MARK_SIZE,viewport_size)
			var stamp:=marker_bounds(precision,precision.SIZE,viewport_size)
			var key: String=art.pickups.items.find_key(hint)
			var effect: String="飛爪\n扣銅環 · 一次" if key=="hook" else "%s\n%d 秒" % [art.pickups.LABELS[key],player.ABILITY_SECONDS[key]]
			if key=="double": effect+=" · 最多 %d 次" % player.MAX_DOUBLE_CHARGES
			web.pickupHint(centre.x,centre.y,effect,first.x,first.y,last.x,last.y,
				climber.position.x,climber.position.y,climber.end.x,climber.end.y,
				mark.position.x,mark.position.y,mark.end.x,mark.end.y,
				stamp.position.x,stamp.position.y,stamp.end.x,stamp.end.y)
		else: web.pickupHint(0,0,"")
	elif native_label:
		match phase:
			"intro": native_label.text = "ONLYJUMP   /   Lost Property\nEnter to climb    /    1–5 change character    ·    %s" % player.costumes.NAMES[player.costumes.key]
			"won": native_label.text = "Summit reached   ·   0.0 m to summit   ·   %d jumps    /    Enter to play again" % player.jump_count
			"paused": native_label.text = "Paused   /   P to resume   ·   R to restart\n1   Next object ring: %s    ·    2   Landing guide: %s\n3   Art style: %s" % [str(show_route_ring),str(show_landing_guide),"Oil paint" if oil_paint.visible else "Normal"]
			_: native_label.text = "%04.1f m    ·    %.1f m to %s    ·    Ledge %d / %d\nWASD move   ·   Drag or Q / E orbit   ·   F face target   ·   Space jump   ·   Shift sprint   ·   P pause" % [height,remaining,"section goal" if practice_start else "summit",art.stage(ledge),goal]
		if phase=="intro":
			native_label.text+="\nT   五跳挑戰 · 瞄準金心"
			native_label.text+="\nJ   每週委託 · %s → %s　%s" % [weekly.job().label,art.stop_name(weekly.job().goal),weekly.record_line()]
			if practice_unlocks: native_label.text+"\nG   練習影子 · "+("最快" if practice_ghost.mode=="fastest" else "零跌")
			if not resume_name.is_empty(): native_label.text+="\nC   繼續上次攀登 · "+resume_name
			for i in PRACTICE_STOPS.size():
				var id: int = PRACTICE_STOPS[i]
				if practice_unlocks & (1<<id):
					var record := practice_times.record_line(id)
					native_label.text+="\n%d  練習 · %s%s" % [i+6,art.stop_name(id)," · "+record if not record.is_empty() else ""]
		elif trial:
			if phase=="won":
				native_label.text="單跳特訓 · T 重賽五跳" if precision.drill else "五跳挑戰完成"
				native_label.text+="\n1–5 · 單跳特訓    Enter · 再試一次"
			elif phase=="playing" and precision.drill: native_label.text+="\n"+result
			elif phase=="playing": native_label.text+="\n五跳挑戰 · %d / 500 分" % precision.total()
		elif challenge==Challenge.WEEKLY:
			if phase=="won": native_label.text="委託完成 · Enter 再送一次"
			native_label.text+="\n每週委託 · "+str(weekly.job().label)
		elif practice_start:
			if phase=="won": native_label.text="練習完成 · Enter 再練一次"
			native_label.text+="\n區段練習 · "+practice_name
		elif resumed_ascent: native_label.text+="\n續玩攀登"
		if phase=="playing" and airmail.count: native_label.text+="\n連跳 ×%d"%airmail.count
		var cue:=flight_cue(stepping)
		if not cue.is_empty(): native_label.text+="\n"+cue
		if phase=="won" and dispatch.result: native_label.text+="\n"+dispatch.result
		if phase in ["paused","won"] and dispatch.enabled and not dispatch.upper_only:
			native_label.text+="\n今局船票 · %d / 4 · %d 秒"%[dispatch.count(),dispatch.duration()]
		if phase in ["paused","won"] and airmail.best: native_label.text+="\n最長連跳 ×%d"%airmail.best
		if phase in ["intro","paused"]: native_label.text+="\nN   "+("轉到黃昏" if night else "花燈夜港")
		if phase in ["paused","won"]:
			native_label.text+="\nBackspace · 主畫面    "
			native_label.text+="V · 精彩重播" if film.finish_result.is_empty() else "V · 衝線重播    H · 精彩重播"
			if not film.postcard.is_empty(): native_label.text+="    I · 古董相機留影"
		if native_save.status in ["error","blocked","conflict"]:
			native_label.text+="\n存檔未更新 · "+error_string(native_save.last_error) if native_save.status=="error" else "\n今局暫存 · 存檔受阻或已由另一個實例更新"
		elif native_save.status=="recovered": native_label.text+="\n已由可讀存檔恢復 · 原檔保留"
		elif native_save.status=="corrupt": native_label.text+="\n存檔無法讀取 · 原檔保留"

		if phase=="paused": native_label.text+="\n4 · 個人影子 "+("開" if segment_ghost.enabled else "關")
		if phase=="paused": native_label.text+="\n5 · 救場指引 %s    6 · 練習主動扶邊 %s" % ["開" if rescue_hints else "關","開" if manual_grip else "關"]
		if phase in ["intro","paused"]:
			for card: Array in art.lost_property.cards():
				native_label.text+="\n%s · %s" % ["已尋回 "+card[0] if card[2] else card[0],card[1]]
		if phase=="playing" and next>=0 and player.is_on_floor() and not player.grab.active:
			native_label.text+="\n%s %s" % [direction_arrow(course),climb_tip if stepping else destination]
			if not preview.is_empty(): native_label.text+="    Tab · "+preview
		if phase!="intro" and not checkpoint_name.is_empty():native_label.text+="\n已到達 Checkpoint · "+checkpoint_name
		if hook_hint!="" and phase=="playing": native_label.text+="\n飛爪 · "+hook_hint
		if not rescue_message.is_empty(): native_label.text+="\n"+rescue_message
		if not hand_prompt.is_empty(): native_label.text+="\n"+hand_prompt
		elif grip_action!="" and phase=="playing": native_label.text+="\n"+("Space · 撐上　沿邊推可橫移，向外拉住放手" if player.grab.can_pull_up() else grip_action)
		if not rider_hint.is_empty():native_label.text+="\n"+rider_hint
		if not approach.is_empty():native_label.text+="\n%s · %s" % [art.stop_name(next),approach]
		if phase in ["intro","paused","won"] and not result.is_empty(): native_label.text+="\n"+result
		if phase=="won" and not summit_review.is_empty():
			for i in Islands.CHECKPOINTS.size():
				var duration: int=summit_review.times[i]
				var finish: int=Islands.CHECKPOINTS[i]
				native_label.text+="\n"+art.stop_name(finish)+"　"+(summit_times.clock(duration) if duration>0 else "—")
			if summit_review.practice:
				native_label.text+="\nR · 練習最花時間嘅一段　"+art.stop_name(summit_review.practice)+"出發"
		if not pace.is_empty(): native_label.text+="\n"+pace
