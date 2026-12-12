extends RefCounted

# Per-section time and trace are saved in the same snapshot. A shorter run
# with a fall can replace "fastest" without touching "clean", and vice versa.
const Format = preload("res://game/save_file.gd")
const MODES := ["fastest","clean"]
const VERSION := 1
const INTERVAL := .10
const MAX_SECONDS := 120.
const MAX_POINTS := 1250
var mode := "fastest"
var records := {}
var selected := {}
var samples := PackedVector4Array()
var splits := {}
var breaks := PackedInt32Array()
var delta_text := ""
var delta_until := 0.

func valid(entry: Variant, time_cs: int) -> bool:
	if not entry is Dictionary or time_cs<=0 or time_cs>MAX_SECONDS*100: return false
	if not Format.integer_between(entry.get("version"),VERSION,VERSION) or not Format.integer_between(entry.get("time_cs"),time_cs,time_cs): return false
	var points: Variant=entry.get("samples")
	var stamps: Variant=entry.get("splits")
	var cuts: Variant=entry.get("breaks")
	if not points is PackedVector4Array or points.size()<2 or points.size()>MAX_POINTS: return false
	if not stamps is Dictionary or stamps.size()>64 or not cuts is PackedInt32Array or cuts.size()>=points.size(): return false
	var previous:=-1.
	for point: Vector4 in points:
		if not point.is_finite() or point.w<=previous or point.w>MAX_SECONDS or absf(point.x)>500 or absf(point.y)>500 or absf(point.z)>500: return false
		previous=point.w
	if points[0].w!=0. or roundi(previous*100.)!=time_cs: return false
	var last:=0
	for cut: int in cuts:
		if cut<=last or cut>=points.size(): return false
		last=cut
	for id: Variant in stamps:
		if not Format.integer_between(id,0,255) or not Format.integer_between(stamps[id],0,time_cs): return false
	return true

func load_records(value: Variant, times: Dictionary) -> void:
	records.clear()
	if not value is Dictionary: return
	for id: int in times:
		var pair: Variant=value.get(id)
		if not pair is Dictionary: continue
		for key: String in MODES:
			if valid(pair.get(key),times[id][key]):
				if not records.has(id): records[id]={}
				records[id][key]=pair[key]

func begin(id: int, foot: Vector3) -> void:
	selected=records.get(id,{}).get(mode,{}) if id else {}
	delta_text=""
	delta_until=0.
	samples=PackedVector4Array()
	splits={}
	breaks=PackedInt32Array()
	if id: samples.append(Vector4(foot.x,foot.y,foot.z,0.))

func record(clock: float, foot: Vector3, cut := false, finish := false) -> void:
	if samples.is_empty(): return
	if clock>MAX_SECONDS or samples.size()>=MAX_POINTS:
		samples.clear()
		return
	var point:=Vector4(foot.x,foot.y,foot.z,clock)
	if cut or finish:
		# A street reset can coincide with a regular sample.
		if samples.size()>1 and is_equal_approx(samples[-1].w,point.w):
			samples.remove_at(samples.size()-1)
		if cut:
			breaks.append(samples.size())
			delta_text=""
	elif clock<samples[-1].w+INTERVAL: return
	samples.append(point)

func land(id: int, clock: float) -> void:
	if splits.has(id): return
	var now:=roundi(clock*100.)
	splits[id]=now
	if selected.is_empty() or not selected.splits.has(id): return
	var diff: int=now-selected.splits[id]
	var title:="最快" if mode=="fastest" else "零跌"
	var gap:="快" if diff<0 else "慢"
	delta_text=title+"影子 · "+("同步" if diff==0 else "%s %.2f 秒" % [gap,absi(diff)*.01])
	delta_until=clock+2.5

func finish(id: int, clock: float, foot: Vector3, old: Dictionary, times: Dictionary) -> void:
	record(clock,foot,false,true)
	var trace:={"version":VERSION,"time_cs":roundi(clock*100.),"samples":samples,"splits":splits,"breaks":breaks}
	var pair: Dictionary=records.get(id,{})
	for key: String in MODES:
		if times[key]==old.get(key,0): continue
		if valid(trace,times[key]): pair[key]=trace
		else: pair.erase(key)
	if pair.is_empty(): records.erase(id)
	else: records[id]=pair
