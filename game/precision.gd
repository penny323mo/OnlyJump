extends MeshInstance3D

const START := 1
const GOAL := 6
const GOLD := .28
const SEA := .58
const SIZE := 1.38
const BADGE := preload("res://game/postmark.gdshader")
var marks: Array[int]=[]
var best:=0
var last_hit:=""

func _init() -> void:
	hide()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func reset() -> void:
	marks.clear()
	last_hit=""
	hide()

func total() -> int:
	var points:=0
	for mark in marks: points+=mark
	return points

# The next unscored main-route object owns the stamp. Returning to an old
# landing cannot improve it. A detour only costs marks once it rejoins higher.
func land(id: int, foot: Vector3, centre: Vector3) -> int:
	if id<=START+marks.size() or id>GOAL:return 0
	while marks.size()<id-START-1: marks.append(0)
	var radius:=Vector2(foot.x-centre.x,foot.z-centre.z).length()
	var points:=100 if radius<=GOLD else (60 if radius<=SEA else 20)
	marks.append(points)
	last_hit="%s +%d · %d cm" % ["正中" if points==100 else ("外圈" if points==60 else "圈外"),points,roundi(radius*100.)]
	return points

func finish() -> void:
	while marks.size()<GOAL-START: marks.append(0)
	best=maxi(best,total())
	hide()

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
	position=centre+Vector3.UP*(.09 if START+marks.size()+1==GOAL else .045)
	material_override.set_shader_parameter("pulse",sin(elapsed*4.)*.5+.5)
	show()
