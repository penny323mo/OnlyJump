extends RefCounted

const Times = preload("res://game/summit_times.gd")
const MAX_TIME_CS := 1_000_000_000
var records := {}
var finish_summary := ""

func load_records(value: Variant, stops: Array) -> void:
	records.clear()
	if not value is Dictionary: return
	for id: int in stops:
		var entry: Variant = value.get(id)
		if not entry is Dictionary: continue
		var fastest: Variant = entry.get("fastest")
		if not fastest is int or fastest<=0 or fastest>MAX_TIME_CS: continue
		var clean: Variant = entry.get("clean",0)
		if not clean is int or clean<fastest or clean>MAX_TIME_CS: clean=0
		records[id]={"fastest":fastest,"clean":clean}

func record_line(id: int) -> String:
	if not records.has(id): return ""
	var entry: Dictionary = records[id]
	var line := "最快 "+Times.clock(entry.fastest)
	if entry.clean>0: line+=" · 零跌 "+Times.clock(entry.clean)
	return line

func finish(id: int, elapsed: float, falls: int) -> bool:
	var time := clampi(roundi(elapsed*100.),1,MAX_TIME_CS)
	var previous: Dictionary = records.get(id,{"fastest":0,"clean":0})
	var fastest: int = previous.fastest
	var clean: int = previous.clean
	var faster := fastest==0 or time<fastest
	var cleaner := falls==0 and (clean==0 or time<clean)
	if faster or cleaner:
		records[id]={"fastest":time if faster else fastest,"clean":time if cleaner else clean}
	var title := "今次"
	if fastest==0: title="首次完成"
	elif faster: title="新區段紀錄"
	elif cleaner: title="新零跌紀錄"
	elif time==fastest: title="追平區段紀錄"
	finish_summary=title+" "+Times.clock(time)+"\n"+record_line(id)
	return faster or cleaner
