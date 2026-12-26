extends RefCounted

# The rolling clip contains poses, never rendered frames, controls or save data.
# Playback is a visual layer on a paused scene. No physics body is rewound.
const WINDOW := 8.
const STEP := 1./20.
const MAX_SAMPLES := 161
const Flight=preload("res://game/sky_dispatch.gd")
# Seconds before and after each confirmed landing. Capture the full phrase
# on the keyboard, and leave enough time for the whale to dive again.
const STAMP_WINDOWS:={
	Flight.STAMPS:Vector2(1.60,.50),Flight.MUSIC:Vector2(7.05,.55),
	Flight.MOTOR:Vector2(1.25,.65),Flight.HARBOUR:Vector2(1.25,2.25)}
const Arcade = preload("res://game/breakfast_route.gd")
const Branches = preload("res://game/branch_routes.gd")
var recent: Array[Dictionary]=[]
var postcard: Dictionary={}
var photograph:=false
var photo_from:=Vector3.INF
var takeoff_at:=INF
var photo_heading:=Vector3.FORWARD
var highlight: Array[Dictionary]=[]
var stamp_clips: Dictionary={}
var recording_until:=-1.
var clip: Array[Dictionary]=[]
var active:=false
var cursor:=0.
var speed:=1.
var cinema:=true
var title:=""
var moment:=""
const FINISH_RUN_IN:=5.
const FINISH_HOLD:=.8
var finish_result:=""
var print_clock:=""
var decider:=false
var featured:=false
var until:=-1.
var last_spring:=-10.
var takeoff:=Vector3.INF
var live: Dictionary
var saved_parts: Dictionary
var paused_nodes: Dictionary
var movers: Array[Node3D]=[]
var pose_motion: Callable
var airmail: Node3D
var dispatch: Node3D
var cast: Node
var lens: Camera3D
var sample_index:=0
var shot_axis:=Vector3.BACK
var shot_side:=1.
var shot_ray:=PhysicsRayQueryParameters3D.new()

func configure(player: Node, camera: Camera3D, art: Node, apply_motion: Callable, formation: Node3D, delivery: Node3D) -> void:
	airmail=formation
	dispatch=delivery
	cast=player
	pose_motion=apply_motion
	shot_ray.exclude=[cast.get_rid()]
	lens=camera
	var b=art.branches
	movers.assign([art.platter,b.fan,b.lift,b.lift.plate,b.level,b.pendulum,b.tape.blade,b.disc,
		b.bodies[b.DRAWER],b.bodies[b.BOARD],b.bodies[Arcade.VAN],b.bodies[Arcade.BALLOON],
		b.bodies[Arcade.TOAST],b.bodies[Arcade.BUTTER],b.bodies[Arcade.SIGN],b.arcade.ball,
		b.arcade.shutter,b.arcade.pins,b.arcade.sparks])
	for spring in b.springs: movers.append(spring.plate)

func reset() -> void:
	close()
	postcard={}
	photo_from=Vector3.INF
	takeoff_at=INF
	recent.clear()
	highlight.clear()
	stamp_clips.clear()
	recording_until=-1.
	moment=""
	finish_result=""
	until=-1.
	last_spring=-10.
	takeoff=Vector3.INF

func mark(label: String, time: float) -> void:
	moment=label
	highlight=recent.duplicate()
	until=time+1.5

func keep_stamp(bit: int, label: String, time: float) -> void:
	if not STAMP_WINDOWS.has(bit) or stamp_clips.has(bit): return
	var window: Vector2=STAMP_WINDOWS[bit]
	var start:=recent.size()
	while start>0 and recent[start-1].time>=time-window.x: start-=1
	# Sample dictionaries are immutable. Slicing copies references, not bones,
	# carrier transforms or scene nodes. There is no second sampling pass.
	# A pause may arrive between samples. The whale also surfaces after
	# touchdown, so wait for the breach before offering that replay.
	var ready_at:=time+(.55 if bit==Flight.HARBOUR else 0.)
	stamp_clips[bit]={"label":label,"frames":recent.slice(start),"end":time+window.y,"ready_at":ready_at}
	recording_until=maxf(recording_until,time+window.y)

func available_stamps() -> int:
	var available:=0
	for bit: int in stamp_clips:
		var stamp: Dictionary=stamp_clips[bit]
		if stamp.frames.size()>=2 and stamp.frames.back().time>=stamp.ready_at: available|=bit
	return available

func jump(time: float, boosted: bool, id: int) -> void:
	# A mid-air flip starts another impulse, not a new ascent from the ground.
	# Keep the latest impulse separately for the existing long-jump highlight.
	if not takeoff.is_finite():
		photo_from=cast.position
		takeoff_at=time
	takeoff=cast.position
	if id==Branches.DISC: mark("霓虹光碟飛越",time)
	if boosted:
		var label:="汽水噴射" if id==Arcade.SODA else ("風筒救場" if id==Arcade.DRYER else "彈跳飛越")
		mark("連環彈射" if time-last_spring<3. else label,time)
		last_spring=time

func remember_postcard() -> bool:
	if not postcard.is_empty() or not takeoff.is_finite(): return false
	# Retain a single immutable pose from the existing rolling film.
	var top:=photo_from.y+.10
	for i in range(recent.size()-1,-1,-1):
		var frame:=recent[i]
		if frame.time<takeoff_at: break
		if frame.body.origin.y>top:
			postcard=frame
			top=frame.body.origin.y
	if postcard.is_empty(): return false
	var travel: Vector3=(postcard.body.origin-photo_from).slide(Vector3.UP)
	if travel.length_squared()<.001: travel=-postcard.camera.basis.z.slide(Vector3.UP)
	photo_heading=travel.normalized()
	return true

func grip(time: float) -> void:
	# A pull-up often lands far from takeoff. Keep the hand catch as the event.
	takeoff=Vector3.INF
	mark("險位扶邊",time)

func land(time: float, id: int) -> void:
	if id==Arcade.ROOM: mark("金鴨密室",time)
	elif id==Arcade.VAN: mark("貨車救場",time)
	elif takeoff.is_finite() and time-last_spring>1.6 and (cast.position-takeoff).slide(Vector3.UP).length()>=3.65:
		mark("極限飛躍",time)
	takeoff=Vector3.INF

func snapshot(time: float) -> Dictionary:
	var bones: Array[Transform3D]=[]
	var rig: Skeleton3D=cast.rig
	for i in rig.get_bone_count(): bones.append(rig.get_bone_pose(i))
	var surfaces: Array[Transform3D]=[]
	var visible:=0
	for i in movers.size():
		surfaces.append(movers[i].global_transform)
		if movers[i].visible: visible|=1<<i
	return {"time":time,"body":cast.model.global_transform,"turn":cast.stunt_pivot.transform,
		"bones":bones,"camera":lens.global_transform,"fov":lens.fov,"surfaces":surfaces,
		"visible":visible,"jet":cast.exhaust.visible,"flame":cast.flames.visible,
		"scarf":cast.costumes.scarf_motion,"reach":cast.costumes.extension,"planes":airmail.launch,"delivery":dispatch.event}

func capture(time: float, outcome: String="") -> void:
	if outcome.is_empty():
		if recent and time-recent.back().time<STEP-.0001: return
	else:
		# Keep the real touchdown even if it falls between two 20 Hz poses.
		if recent and time<=recent.back().time: return
		finish_result=outcome
	var frame:=snapshot(time)
	recent.append(frame)
	if time<=recording_until:
		for bit: int in stamp_clips:
			var stamp: Dictionary=stamp_clips[bit]
			if time<=stamp.end and stamp.frames.size()<MAX_SAMPLES: stamp.frames.append(frame)
	if recent.size()>MAX_SAMPLES: recent.pop_front()
	if time<=until:
		highlight.append(frame)
		if highlight.size()>MAX_SAMPLES: highlight.pop_front()
	for buffer: Array in [recent,highlight]:
		while buffer.size()>1 and buffer.back().time-buffer.front().time>WINDOW+.0001: buffer.pop_front()

func duration() -> float:
	if clip.size()<2: return 0.
	return clip.back().time-clip.front().time+(FINISH_HOLD if decider else 0.)

func caption() -> String:
	if photograph:return print_clock
	if not decider: return title
	if cursor>=duration()-FINISH_HOLD: return finish_result
	var left: float=dispatch.finish_at-clip[0].time-cursor
	return "追尾班飛船 · %.1f 秒"%(ceilf(left*10.)*.1) if left>0. else "飛船已開 · 登頂衝刺"

func begin(pick: String, rate: float, orbit: bool, hide_nodes: Array, summit_clock:="") -> bool:
	close()
	if pick=="summit":
		if summit_clock.is_empty():return false
		# Hold the selected runner's live pose. Never replace the last
		# touchdown in the rolling film or the stop-ten exposure.
		var portrait:=snapshot(airmail.clock)
		clip.assign([portrait,portrait])
		title="登頂留影"
		print_clock=summit_clock
	elif pick=="postcard":
		if postcard.is_empty(): return false
		clip.assign([postcard,postcard])
		title="古董相機留影"
		print_clock="%02d:%02d"%[floori(postcard.time/60.),int(postcard.time)%60]
	elif pick=="finish":
		if finish_result.is_empty() or recent.size()<2: return false
		var start:=recent.size()-2
		while start>0 and recent.back().time-recent[start-1].time<=FINISH_RUN_IN: start-=1
		clip=recent.slice(start)
		title="尾班飛船衝線"
	elif pick.begins_with("stamp-"):
		var bit:=pick.trim_prefix("stamp-").to_int()
		if pick!="stamp-"+str(bit) or not stamp_clips.has(bit) or not (available_stamps() & bit): return false
		clip=stamp_clips[bit].frames.duplicate()
		title=stamp_clips[bit].label
	else:
		var best:=pick=="highlight" and highlight.size()>=2
		clip=(highlight if best else recent).duplicate()
		title=moment if best else "最近一段"
	if clip.size()<2: return false
	decider=pick=="finish"
	featured=decider or pick.begins_with("stamp-")
	speed=.5 if rate==.5 else 1.
	photograph=pick in ["postcard","summit"]
	cinema=orbit and not photograph
	cursor=0.
	sample_index=0
	live=snapshot(airmail.clock)
	# Restore local scales exactly after interpolating the recorded poses.
	var scales:=PackedVector3Array()
	for i in live.bones.size(): scales.append(cast.rig.get_bone_pose_scale(i))
	live.scales=scales
	live.stance=cast.stance.active
	live.animation=cast.animations.active
	live.portrait=cast.costumes.portrait
	cast.costumes.set_portrait(photograph)
	cast.animations.active=false
	cast.stance.active=false
	for part: Node3D in hide_nodes:
		paused_nodes[part]=part.visible
		part.hide()
	# Only move render nodes relative to the real carriers. The solver's
	# contact transform and velocity must be unchanged on return to play.
	for mover in movers:
		for child in mover.get_children():
			if child is Node3D and not child is CollisionObject3D and not child is CollisionShape3D and not child in movers:
				saved_parts[child]=child.transform
	# A fixed direction for the whole clip keeps thumb swipes and align taps
	# out of the cinematic shot. Keep the recorded camera for original playback.
	if cinema: plan_shot()
	active=true
	show_frame(clip[0],clip[1],0.)
	if pick=="postcard":frame_postcard(orbit)
	return true

func frame_postcard(left: bool) -> void:
	var foot: Vector3=cast.model.global_position
	var focus:=foot+Vector3.UP*.66
	var chosen:=Vector3.ZERO
	shot_ray.collide_with_areas=true
	for yaw: float in [.73,1.12,.27,1.54,2.04,2.5]:
		var arm:=photo_heading.rotated(Vector3.UP,yaw if left else -yaw)*3.14+Vector3.UP*.29
		var reach:=clear_fraction(foot,arm)
		if arm.length()*reach>chosen.length(): chosen=arm*reach
		if reach>=1.: break
	shot_ray.collide_with_areas=false
	if chosen.is_zero_approx(): return
	lens.global_position=focus+chosen
	lens.look_at(focus)
	# The web print crops the central square on both wide and tall devices.
	var aspect:=lens.get_viewport().get_visible_rect().size.aspect()
	lens.fov=rad_to_deg(2.*atan(tan(deg_to_rad(21.5))/minf(1.,aspect)))

func advance(delta: float) -> void:
	if not active or cursor>=duration(): return
	cursor=minf(duration(),cursor+delta*speed)
	var t: float=clip[0].time+cursor
	while sample_index+2<clip.size() and clip[sample_index+1].time<t: sample_index+=1
	var a:=clip[sample_index]
	var b:=clip[sample_index+1]
	show_frame(a,b,clampf((t-a.time)/(b.time-a.time),0.,1.))

func plan_shot() -> void:
	shot_axis=clip[0].camera.basis.z.slide(Vector3.UP).normalized()
	# Start across the first run-up. A last-second turn towards the next
	# object shouldn't put the camera *inside* the first landing.
	for i in range(1,clip.size()):
		var travel: Vector3=clip[i].body.origin-clip[i-1].body.origin
		if travel.length_squared()>9.: break
		var flat:=travel.slide(Vector3.UP)
		if flat.length()>.105:
			shot_axis=-flat.normalized()
			break
	# Check the recorded path at 5 Hz once, before playing. Prefer a single
	# clear arc to cutting back and forth between two sides of a building.
	var best:=-1.
	for side: float in [1.,-1.,.55,-.55]:
		var score:=0.
		for i in range(0,clip.size(),4):
			var sweep:=smoothstep(clip[0].time,clip.back().time,clip[i].time)
			var distance:=clear_fraction(clip[i].body.origin,boom(sweep,side))
			if distance==0.: break
			score+=distance
		if score>best:
			best=score
			shot_side=side
		if score>=ceilf(clip.size()/4.): break

func boom(sweep: float, side: float) -> Vector3:
	var axis:=shot_axis.rotated(Vector3.UP,side*lerpf(1.38,.66,sweep))
	return axis*3.68+Vector3.UP*(.68+1.01*sweep)

func clear_fraction(foot: Vector3, offset: Vector3) -> float:
	var focus:=foot+Vector3.UP*.66
	var space:=lens.get_world_3d().direct_space_state
	var fraction:=1.
	for h: float in [.66,.08,1.36]:
		shot_ray.from=foot+Vector3.UP*h
		shot_ray.to=focus+offset*fraction
		var block:=space.intersect_ray(shot_ray)
		if block.is_empty(): continue
		fraction*=(shot_ray.from.distance_to(block.position)-.17)/shot_ray.from.distance_to(shot_ray.to)
		if fraction*offset.length()<2.38: return 0.
	if fraction<1.:
		# A sloped obstruction can still hide a boot after shortening the arm.
		shot_ray.to=focus+offset*fraction
		for h: float in [.08,.66,1.36]:
			shot_ray.from=foot+Vector3.UP*h
			if not space.intersect_ray(shot_ray).is_empty(): return 0.
	return fraction

func track_runner(foot: Vector3) -> void:
	var sweep:=smoothstep(0.,1.,cursor/duration())
	var offset:=boom(sweep,shot_side)
	var fraction:=clear_fraction(foot,offset)
	if fraction==0.:
		# A moving object may close the last gap between sampled frames.
		# Stay on the recorded view after that cut, even if the gap reopens.
		cinema=false
		return
	var focus:=foot+Vector3.UP*.66
	var lead:=minf(.64,.58*lens.get_viewport().get_visible_rect().size.aspect())
	lens.global_position=focus+offset*fraction
	# Give a flyby headroom in the replay only. Never steer the live view.
	lens.look_at(focus-shot_axis*lead*fraction+Vector3.UP*.36*airmail.framing)
	lens.fov=46.+3.*sweep+10.*airmail.framing

func show_frame(a: Dictionary, b: Dictionary, blend: float) -> void:
	var model: Transform3D=a.body
	# A street reset is a cut, not a flight across the map.
	if model.origin.distance_squared_to(b.body.origin)>9.: blend=0. if blend<.5 else 1.
	cast.model.global_transform=model.interpolate_with(b.body,blend)
	cast.stunt_pivot.transform=a.turn.interpolate_with(b.turn,blend)
	var motion: Vector3=a.scarf.lerp(b.scarf,blend)
	pose_motion.call(motion)
	cast.costumes.set_reach(lerpf(a.reach,b.reach,blend))
	airmail.pose(lerpf(a.time,b.time,blend),a.planes if blend<1. else b.planes)
	dispatch.pose(lerpf(a.time,b.time,blend),a.delivery if blend<1. else b.delivery)
	cast.exhaust.visible=a.jet
	cast.flames.visible=a.flame
	for i in a.bones.size(): cast.rig.set_bone_pose(i,a.bones[i].interpolate_with(b.bones[i],blend))
	lens.global_transform=a.camera.interpolate_with(b.camera,blend)
	lens.fov=lerpf(a.fov,b.fov,blend)
	if cinema and active: track_runner(cast.model.global_position)
	elif active and featured:
		# Keep some room beside the player for the cars and whale on a tall phone.
		var aspect:=lens.get_viewport().get_visible_rect().size.aspect()
		if aspect<.82: lens.fov=maxf(lens.fov,minf(94.,rad_to_deg(2.*atan(.43/aspect))))
	for i in movers.size():
		var mover:=movers[i]
		mover.visible=bool(a.visible & (1<<i))
		var pose: Transform3D=a.surfaces[i].interpolate_with(b.surfaces[i],blend)
		for node in mover.get_children():
			if saved_parts.has(node): node.global_transform=pose*saved_parts[node]

func close() -> void:
	if not active: return
	active=false
	photograph=false
	print_clock=""
	decider=false
	featured=false
	show_frame(live,live,0.)
	for i in live.scales.size(): cast.rig.set_bone_pose_scale(i,live.scales[i])
	for node: Node3D in saved_parts: node.transform=saved_parts[node]
	for part: Node3D in paused_nodes: part.visible=paused_nodes[part]
	cast.stance.active=live.stance
	cast.animations.active=live.animation
	cast.costumes.set_portrait(live.portrait)
	saved_parts.clear()
	paused_nodes.clear()
	live.clear()
	clip.clear()
