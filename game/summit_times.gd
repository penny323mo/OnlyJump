extends RefCounted

const SaveFormat = preload("res://game/save_file.gd")

var summit: int
var best: Dictionary = {}
var arrivals: Dictionary = {}
var best_clock := ""
var best_summary := ""
var finish_summary := ""
var split_line := ""
var split_stop := -1

func _init(summit_id: int) -> void:
	summit=summit_id

static func clock(centiseconds: int) -> String:
	@warning_ignore("integer_division")
	return "%02d:%02d.%02d" % [centiseconds/6000,centiseconds/100%60,centiseconds%100]

func use_best(record: Dictionary) -> void:
	best=record
	best_clock=clock(record.splits[summit])
	best_summary="最快登頂 %s · %d 次起跳 · %d 次跌落" % [best_clock,record.jumps,record.falls]

func load_best(value: Variant, branches: Dictionary) -> void:
	if not value is Dictionary: return
	var splits: Variant=value.get("splits")
	if not splits is Dictionary or not SaveFormat.integer_between(splits.get(summit),1,SaveFormat.MAX_TIME_CS): return
	for key: String in ["jumps","falls"]:
		if not SaveFormat.integer_between(value.get(key),0,SaveFormat.MAX_COUNTER): return
	var valid_splits := {}
	for id: Variant in splits:
		if id is int and (id>0 and id<=summit or branches.has(id)) and SaveFormat.integer_between(splits[id],1,splits[summit]):
			valid_splits[id]=splits[id]
	use_best({"splits":valid_splits,"jumps":value.jumps,"falls":value.falls})

func start_run() -> void:
	arrivals={}
	finish_summary=""
	split_line=""
	split_stop=-1

func review(stops: Array, unlocks: int) -> Dictionary:
	# Use this run, never PB splits. An out-of-order or skipped stop breaks
	# the pair on both sides so we never count the same time twice.
	if not arrivals.has(summit): return {}
	var times: Array=[]
	var previous:=0
	var latest:=0
	var origin:=0
	var practice:=0
	var longest:=0
	for stop: int in stops:
		var stamp: int=arrivals.get(stop,-1)
		if stamp<=latest: stamp=-1
		var duration:=stamp-previous if previous>=0 and stamp>previous else -1
		times.append(duration)
		if origin>0 and (unlocks & (1<<origin)) and duration>longest:
			practice=origin
			longest=duration
		latest=maxi(latest,stamp)
		previous=stamp
		origin=stop
	return {"times":times,"practice":practice}

func land(id: int, elapsed: float, jumps: int, falls: int) -> void:
	split_line=""
	if id<=0 or arrivals.has(id): return
	var time:=roundi(elapsed*100)
	arrivals[id]=time
	split_stop=id
	var reference: Dictionary=best.get("splits",{})
	var delta: int=time-reference.get(id,time)
	var difference:="%.2f 秒" % (absi(delta)/100.0)
	if id!=summit:
		if reference.has(id):
			split_line="同紀錄持平" if delta==0 else ("比紀錄快 " if delta<0 else "比紀錄慢 ")+difference
		return
	if best.is_empty():
		finish_summary="首次登頂 · "+clock(time)
	elif delta<0:
		finish_summary="新紀錄 %s · 快咗 %s" % [clock(time),difference]
	elif delta==0:
		finish_summary="追平紀錄 · "+clock(time)
	else:
		finish_summary="今次 %s · 慢咗 %s\n%s" % [clock(time),difference,best_summary]
	if best.is_empty() or delta<0:
		use_best({"splits":arrivals.duplicate(),"jumps":jumps,"falls":falls})

func pace_at(id: int, elapsed: float) -> String:
	if id==split_stop and not split_line.is_empty() and elapsed<arrivals[id]/100.0+3.0:
		return split_line
	return ""
