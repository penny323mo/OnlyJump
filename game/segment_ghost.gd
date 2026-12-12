extends MeshInstance3D

const START := 6
const FINISH := 9
const SAMPLE_INTERVAL := 1.0/12.0
const MAX_SECONDS := 90.
const SaveFormat = preload("res://game/save_file.gd")
const MAX_SAMPLES := 1082
const VERSION := 1

var enabled := true
var started := false
var capture_start := -1.
var playback_start := -1.
var complete := false
var samples := PackedVector4Array()
var reference := PackedVector4Array()
var best_ascent_cs := 0
var cursor := 0

func _ready() -> void:
	var silhouette := CapsuleMesh.new()
	silhouette.height=.92
	silhouette.radius=.20
	silhouette.radial_segments=12
	silhouette.rings=4
	mesh=silhouette
	var tint := StandardMaterial3D.new()
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.albedo_color=Color(.42,1.,.88,.42)
	material_override=tint
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func load_trace(value: Variant) -> void:
	if not value is Dictionary or not SaveFormat.integer_between(value.get("version"),VERSION,VERSION): return
	var points: Variant = value.get("samples")
	var clock: Variant = value.get("ascent_cs")
	if not SaveFormat.integer_between(clock,1,SaveFormat.MAX_TIME_CS) or not points is PackedVector4Array: return
	if points.size()<2 or points.size()>MAX_SAMPLES or points[0].w!=0.: return
	var previous := -1.
	for p: Vector4 in points:
		if not p.is_finite() or p.w<=previous or p.w>MAX_SECONDS: return
		previous=p.w
	if float(clock)*.01<previous-.01: return
	reference=points
	best_ascent_cs=clock

func trace() -> Dictionary:
	return {"version":VERSION,"samples":reference,"ascent_cs":best_ascent_cs} if not reference.is_empty() else {}

func reset_run() -> void:
	started=false
	capture_start=-1.
	playback_start=-1.
	cursor=0
	complete=false
	samples.clear()
	hide()

func enter_segment(clock: float, foot: Vector3, record: bool) -> void:
	if started: return
	started=true
	playback_start=clock
	if record:
		capture_start=clock
		samples.append(Vector4(foot.x,foot.y,foot.z,0.))

func exit_segment(clock: float, foot: Vector3) -> void:
	if capture_start>=0.:
		var time := clock-capture_start
		if time<=MAX_SECONDS and time>samples[-1].w:
			samples.append(Vector4(foot.x,foot.y,foot.z,time))
		complete=samples.size()>1 and time<=MAX_SECONDS
	capture_start=-1.
	playback_start=-1.
	hide()

func street_fall() -> void:
	if capture_start>=0.:
		samples.clear()
		capture_start=-1.
	playback_start=-1.
	hide()

func finish_ascent(clock: float) -> void:
	var ascent_cs := roundi(clock*100.)
	if complete and ascent_cs>0 and float(ascent_cs)*.01>=samples[-1].w-.01 and (best_ascent_cs==0 or ascent_cs<best_ascent_cs):
		reference=samples.duplicate()
		best_ascent_cs=ascent_cs
	hide()

func advance(clock: float, foot: Vector3) -> void:
	if capture_start>=0.:
		var time := clock-capture_start
		if time>MAX_SECONDS:
			samples.clear()
			capture_start=-1.
		elif time>=samples[-1].w+SAMPLE_INTERVAL:
			samples.append(Vector4(foot.x,foot.y,foot.z,time))
	if not enabled or playback_start<0. or reference.is_empty():
		hide()
		return
	play_trace(reference,clock-playback_start,foot)

func play_trace(points: PackedVector4Array, time: float, foot: Vector3, breaks:=PackedInt32Array()) -> void:
	if not enabled or time>=points[-1].w:
		hide()
		return
	while cursor+1<points.size()-1 and points[cursor+1].w<=time:
		cursor+=1
	if cursor+1 in breaks:
		hide()
		return
	var first := points[cursor]
	var second := points[cursor+1]
	var weight := inverse_lerp(first.w,second.w,time)
	var ghost_foot := Vector3(first.x,first.y,first.z).lerp(Vector3(second.x,second.y,second.z),weight)
	global_position=ghost_foot+Vector3.UP*.46
	# Two nearly overlapping runners are hard to read on a phone.
	visible=ghost_foot.distance_squared_to(foot)>.65*.65
