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
var cast: Node
var lens: Camera3D
var sample_index:=0

func configure(player: Node, camera: Camera3D, art: Node, apply_motion: Callable) -> void:
	cast=player
	pose_motion=apply_motion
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
		"scarf":cast.costumes.scarf_motion}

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
	live=snapshot(0.)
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

func show_frame(a: Dictionary, b: Dictionary, blend: float) -> void:
	var model: Transform3D=a.body
	# A street reset is a cut, not a flight across the map.
	if model.origin.distance_squared_to(b.body.origin)>9.: blend=0. if blend<.5 else 1.
	cast.model.global_transform=model.interpolate_with(b.body,blend)
	cast.stunt_pivot.transform=a.turn.interpolate_with(b.turn,blend)
	pose_motion.call(a.scarf.lerp(b.scarf,blend))
	cast.exhaust.visible=a.jet
	cast.flames.visible=a.flame
	for i in a.bones.size(): cast.rig.set_bone_pose(i,a.bones[i].interpolate_with(b.bones[i],blend))
	lens.global_transform=a.camera.interpolate_with(b.camera,blend)
	lens.fov=lerpf(a.fov,b.fov,blend)
	if cinema and active:
		var focus: Vector3=cast.model.global_position+Vector3.UP*.62
		var ray:=(lens.global_position-focus).normalized()
		var arm:=ray.rotated(Vector3.UP,lerpf(-.43,.43,cursor/duration()))*4.55+Vector3.UP*.34
		var query:=PhysicsRayQueryParameters3D.create(focus,focus+arm)
		query.exclude=[cast.get_rid()]
		var block:=lens.get_world_3d().direct_space_state.intersect_ray(query)
		if block.is_empty() or focus.distance_to(block.position)>1.8:
			lens.global_position=focus+arm if block.is_empty() else block.position-arm.normalized()*.24
		lens.look_at(focus)
		lens.fov=51.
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
