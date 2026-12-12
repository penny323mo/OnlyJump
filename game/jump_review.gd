extends RefCounted

# A practice-only flight trace. The display uses the horizontal plane, with
# the intended stop straight ahead. Its centre is a reference, not its rim.
const WINDOW := 2.0
const MAX_SAMPLES := 121
var target_id := -1
var origin: Vector3
var initial_target: Vector3
var heading: Vector2
var launch_speed: Vector3
var forecast: Vector2
var samples: Array = []
var clock := 0.
var closest := INF
var offset: Vector2
var target_shift := 0.

func clear() -> void:
	target_id=-1
	samples.clear()

func horizontal(point: Vector3) -> Vector2:
	var diff:=Vector2(point.x-origin.x,point.z-origin.z)
	return Vector2(heading.cross(diff),heading.dot(diff))

func begin(id: int, foot: Vector3, target: Vector3, speed: Vector3, gravity: float) -> void:
	clear()
	target_id=id
	origin=foot
	initial_target=target
	launch_speed=speed
	heading=Vector2(target.x-foot.x,target.z-foot.z).normalized()
	if heading.is_zero_approx(): heading=Vector2.UP
	clock=0.
	closest=INF
	target_shift=0.
	# Baseline at takeoff without later steering. Fall back to the apex
	# when the target height cannot be reached with this initial impulse.
	var disc:=speed.y*speed.y+2.*gravity*(foot.y-target.y)
	var duration:=maxf(0.,(speed.y+sqrt(maxf(0.,disc)))/gravity)
	forecast=horizontal(foot+speed*duration)
	record(foot,target,0.)

func record(foot: Vector3, target: Vector3, delta: float) -> void:
	if target_id<0: return
	clock+=delta
	var pos:=horizontal(foot)
	var aim:=horizontal(target)
	var descending: bool=not samples.is_empty() and foot.y-origin.y<=samples.back()[5]
	if descending and absf(foot.y-target.y)<closest:
		closest=absf(foot.y-target.y)
		offset=pos-aim
		target_shift=target.distance_to(initial_target)
	samples.append([clock,pos.x,pos.y,aim.x,aim.y,foot.y-origin.y])
	while samples.size()>MAX_SAMPLES or clock-samples.front()[0]>WINDOW: samples.pop_front()

func result(name: String) -> Dictionary:
	if samples.size()<3 or not is_finite(closest): return {}
	var hint: String
	if forecast.y<-.2 and offset.y < -horizontal(initial_target).y:
		hint="起跳方向相反，撳「對準目標」再向前跳"
	elif target_shift>.30:
		hint="錯過移動平台，等佢靠近先起跳"
	elif closest>.25:
		hint="未到目標高度，試下企穩再跳"
	elif absf(offset.x)>absf(offset.y):
		hint="偏右，向左修正" if offset.x>0. else "偏左，向右修正"
	elif offset.y>0.:
		hint="跳過龍，試下提早收勢"
	else:
		hint="距離不足，試下多行一步先跳"
	return {"name":name,"hint":hint,"gap":offset.length(),"speed":launch_speed.length(),
		"forecast":[forecast.x,forecast.y],"samples":samples.duplicate()}
