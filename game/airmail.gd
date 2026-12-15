extends Node3D

# A run-local rhythm reward. No collision bodies, physics impulses or save data.
const Paper=preload("res://game/paper_plane.gd")
const WINDOW:=2.5
const DURATION:=Paper.LIFE+.14+.32
var count:=0
var best:=0
var framing:=0.
var deadline:=0.
var clock:=0.
var departure:=INF
var takeoff_left:=0.
var planes: Array[MeshInstance3D]=[]
var trails:=ShaderMaterial.new()
var ribbon:=MeshInstance3D.new()
var wakes: Array[ArrayMesh]=[]
# Events are replaced, never mutated. Film samples can share the same launch.
var launch: Dictionary={}

func _ready() -> void:
	hide()
	for i in 3:
		var plane:=MeshInstance3D.new()
		plane.mesh=Paper.fold(i)
		plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		planes.append(plane)
		add_child(plane)
	trails.shader=preload("res://game/airmail_trail.gdshader")
	wakes.assign([Paper.ribbons(false),Paper.ribbons(true)])
	ribbon.mesh=wakes[0]
	ribbon.material_override=trails
	ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ribbon)

func reset() -> void:
	cancel()
	best=0
	clock=0.
	framing=0.
	launch={}
	hide()

func cancel() -> void:
	count=0
	departure=INF

func remaining(time: float) -> float:
	if count==0: return 0.
	return takeoff_left if is_finite(departure) else clampf((deadline-time)/WINDOW,0.,1.)

func takeoff(time: float, height: float) -> void:
	if time>deadline: count=0
	takeoff_left=remaining(time)
	departure=height

func land(time: float, foot: Vector3, yaw: float, forward: bool) -> bool:
	# Walking across seams, spawn, a pull-up or a jump back onto the same
	# object cannot charge the next stamp. A shortcut counts as one jump.
	if not forward or foot.y<departure+.12:
		cancel()
		return false
	departure=INF
	count+=1
	best=maxi(best,count)
	deadline=time+WINDOW
	if count%3!=0: return false
	launch={"time":time,"foot":foot,"yaw":yaw,"gold":count>=6}
	return true

func advance(time: float) -> void:
	clock=time
	if time>deadline and not is_finite(departure): count=0
	if not launch.is_empty() and time>=launch.time+DURATION: launch={}
	pose(time,launch)

func pose(time: float, event: Dictionary) -> void:
	var age: float=time-event.time if not event.is_empty() else -1.
	framing=smoothstep(0.,.37,age)*(1.-smoothstep(.65,1.32,age))
	visible=age>=0. and age<DURATION
	if not visible: return
	position=event.foot
	rotation.y=event.yaw
	var portrait:=get_viewport().get_visible_rect().size.aspect()<1.
	ribbon.mesh=wakes[int(portrait)]
	trails.set_shader_parameter("age",age)
	trails.set_shader_parameter("gold",event.gold)
	for i in planes.size():
		var plane:=planes[i]
		var t: float=age-Paper.DELAY[i]
		plane.visible=t>=0. and t<Paper.LIFE and (i!=2 or event.gold)
		if not plane.visible: continue
		var scale_factor:=smoothstep(0.,.11,t)*(1.-smoothstep(.87,Paper.LIFE,t))
		plane.transform=Paper.frame(i,t,portrait).scaled_local(Vector3.ONE*maxf(.001,scale_factor))
