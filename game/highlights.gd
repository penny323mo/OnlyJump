extends RefCounted

# The rolling clip contains poses, never rendered frames, controls or save data.
# Playback is a visual layer on a paused scene. No physics body is rewound.
const WINDOW := 8.
const STEP := 1./20.
const MAX_SAMPLES := 161
const Arcade = preload("res://game/breakfast_route.gd")
const Branches = preload("res://game/branch_routes.gd")
var recent: Array[Dictionary]=[]
var highlight: Array[Dictionary]=[]
var clip: Array[Dictionary]=[]
var active:=false
var cursor:=0.
var speed:=1.
var cinema:=true
var title:=""
var moment:=""
var until:=-1.
var last_spring:=-10.
var takeoff:=Vector3.INF
var live: Dictionary
var saved_parts: Dictionary
var paused_nodes: Dictionary
var movers: Array[Node3D]=[]
var pose_motion: Callable
var airmail: Node3D
var cast: Node
var lens: Camera3D
var sample_index:=0
var shot_axis:=Vector3.BACK
var shot_side:=1.
var shot_ray:=PhysicsRayQueryParameters3D.new()

func configure(player: Node, camera: Camera3D, art: Node, apply_motion: Callable, formation: Node3D) -> void:
	airmail=formation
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
	recent.clear()
	highlight.clear()
	moment=""
	until=-1.
	last_spring=-10.
	takeoff=Vector3.INF

func mark(label: String, time: float) -> void:
	moment=label
	highlight=recent.duplicate()
	until=time+1.5

func jump(time: float, boosted: bool, id: int) -> void:
	takeoff=cast.position
	if id==Branches.DISC: mark("霓虹光碟飛越",time)
	if boosted:
		var label:="汽水噴射" if id==Arcade.SODA else ("風筒救場" if id==Arcade.DRYER else "彈跳飛越")
		mark("連環彈射" if time-last_spring<3. else label,time)
		last_spring=time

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
		"scarf":cast.costumes.scarf_motion,"planes":airmail.launch}

func capture(time: float) -> void:
	if recent and time-recent.back().time<STEP-.0001: return
	var frame:=snapshot(time)
	recent.append(frame)
	if recent.size()>MAX_SAMPLES: recent.pop_front()
	if time<=until:
		highlight.append(frame)
		if highlight.size()>MAX_SAMPLES: highlight.pop_front()
	for buffer: Array in [recent,highlight]:
		while buffer.size()>1 and buffer.back().time-buffer.front().time>WINDOW+.0001: buffer.pop_front()

func duration() -> float:
	return clip.back().time-clip.front().time if clip.size()>1 else 0.

func begin(pick: String, rate: float, orbit: bool, hide_nodes: Array) -> bool:
	close()
	var best:=pick=="highlight" and highlight.size()>=2
	clip=(highlight if best else recent).duplicate()
	if clip.size()<2: return false
	title=moment if best else "最近一段"
	speed=.5 if rate==.5 else 1.
	cinema=orbit
	cursor=0.
	sample_index=0
	live=snapshot(airmail.clock)
	live.stance=cast.stance.active
	live.animation=cast.animations.active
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
	return true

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
	airmail.pose(lerpf(a.time,b.time,blend),a.planes if blend<1. else b.planes)
	cast.exhaust.visible=a.jet
	cast.flames.visible=a.flame
	for i in a.bones.size(): cast.rig.set_bone_pose(i,a.bones[i].interpolate_with(b.bones[i],blend))
	lens.global_transform=a.camera.interpolate_with(b.camera,blend)
	lens.fov=lerpf(a.fov,b.fov,blend)
	if cinema and active: track_runner(cast.model.global_position)
	for i in movers.size():
		var mover:=movers[i]
		mover.visible=bool(a.visible & (1<<i))
		var pose: Transform3D=a.surfaces[i].interpolate_with(b.surfaces[i],blend)
		for node in mover.get_children():
			if saved_parts.has(node): node.global_transform=pose*saved_parts[node]

func close() -> void:
	if not active: return
	active=false
	show_frame(live,live,0.)
	for node: Node3D in saved_parts: node.transform=saved_parts[node]
	for part: Node3D in paused_nodes: part.visible=paused_nodes[part]
	cast.stance.active=live.stance
	cast.animations.active=live.animation
	saved_parts.clear()
	paused_nodes.clear()
	live.clear()
	clip.clear()
