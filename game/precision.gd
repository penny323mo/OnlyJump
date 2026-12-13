extends MeshInstance3D

const START := 1
const GOAL := 6
const GOLD := .28
const SEA := .58
const SIZE := 1.38
const BADGE := preload("res://game/postmark.gdshader")
var marks: Array[int]=[]
var offsets: Array=[]
var drill:=0
var best:=0
var last_hit:=""

func _init() -> void:
	hide()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func reset(target:=0) -> void:
	drill=target
	marks.clear()
	offsets.clear()
	last_hit=""
	hide()

func total() -> int:
	var points:=0
	for mark in marks: points+=mark
	return points

# The next unscored main-route object owns the stamp. Returning to an old
# landing cannot improve it. A detour only costs marks once it rejoins higher.
func skip() -> void:
	marks.append(0)
	offsets.append(null)

func next_target() -> int:
	return drill if drill else START+marks.size()+1

func land(id: int, foot: Vector3, route: Array) -> int:
	if drill:
		if id!=drill or not marks.is_empty(): return 0
	elif id<next_target() or id>GOAL: return 0
	while next_target()<id: skip()
	var centre: Vector3=route[id]
	var gap: Vector3=centre-route[id-1]
	# The chart faces down the intended route, even after orbiting, taking
	# a shortcut or landing on the same object a second time.
	var forward:=Vector2(gap.x,gap.z).normalized()
	var delta:=Vector2(foot.x-centre.x,foot.z-centre.z)
	offsets.append([delta.dot(Vector2(-forward.y,forward.x))*100.,delta.dot(forward)*100.])
	var radius:=delta.length()
	var points:=100 if radius<=GOLD else (60 if radius<=SEA else 20)
	marks.append(points)
	last_hit="%s +%d · %d cm" % ["正中" if points==100 else ("外圈" if points==60 else "圈外"),points,roundi(radius*100.)]
	return points

func finish() -> void:
	if drill:
		if marks.is_empty(): skip()
	else:
		while marks.size()<GOAL-START: skip()
		best=maxi(best,total())
	hide()

func chart() -> String:
	return JSON.stringify({"offsets":offsets,"marks":marks,"gold":GOLD*100.,"sea":SEA*100.})

func report() -> String:
	var grade:="五連正中" if total()==500 else ("金章" if total()>=400 else ("銀章" if total()>=300 else "銅章"))
	return "%s · %d / 500 分\n正中 %d 次 · 本次最高 %d 分" % [grade,total(),marks.count(100),best]

func show_target(centre: Vector3, elapsed: float) -> void:
	# Allocate one unlit surface only after opting in. Its painted rings and
	# contact scoring share the same radii, independent of camera zoom.
	if not mesh:
		var plane:=PlaneMesh.new()
		plane.size=Vector2.ONE*SIZE
		mesh=plane
		var ink:=ShaderMaterial.new()
		ink.shader=BADGE
		ink.set_shader_parameter("radii",Vector2(GOLD,SEA)/SIZE)
		material_override=ink
	position=centre+Vector3.UP*(.09 if next_target()==GOAL else .045)
	material_override.set_shader_parameter("pulse",sin(elapsed*4.)*.5+.5)
	show()
