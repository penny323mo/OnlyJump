extends RefCounted

const B = preload("res://game/branch_routes.gd")
const Format = preload("res://game/save_file.gd")
const Times = preload("res://game/summit_times.gd")
# Stamp IDs belong to these routes permanently, independent of collection bits.
const JOBS := [
	{"from":B.AWNING,"goal":6,"label":"電車票急送","stamp":0},
	{"from":B.CARGO_NET,"goal":18,"label":"碼頭鎖匙","stamp":1},
	{"from":B.SHEET,"goal":24,"label":"晴空明信片","stamp":2},
]
var active:=false
var week:=0
var saved_week:=-1
var stamps:=0
var best_cs:=0
var clean_cs:=0
var result:=""

func _init() -> void:
	refresh()

func refresh(unix_time:=Time.get_unix_time_from_system()) -> void:
	# 1970-01-05 was Monday. Pin the job at entry, even across midnight.
	week=floori((unix_time+8*3600-4*86400)/604800.)

func job() -> Dictionary:
	return JOBS[posmod(week,JOBS.size())]

func read(data: ConfigFile) -> void:
	var bits: Variant=data.get_value("weekly","stamps",0)
	if Format.integer_between(bits,0,0x7fffffffffffffff): stamps=bits
	var date: Variant=data.get_value("weekly","week",-1)
	var time: Variant=data.get_value("weekly","best_cs",0)
	var clean: Variant=data.get_value("weekly","clean_cs",0)
	if not Format.integer_between(date,0,100000) or not Format.integer_between(time,1,Format.MAX_TIME_CS): return
	saved_week=date
	best_cs=time
	if Format.integer_between(clean,best_cs,Format.MAX_TIME_CS): clean_cs=clean

func write(data: ConfigFile) -> void:
	if stamps: data.set_value("weekly","stamps",stamps)
	if saved_week<0:return
	data.set_value("weekly","week",saved_week)
	data.set_value("weekly","best_cs",best_cs)
	data.set_value("weekly","clean_cs",clean_cs)

func record_line() -> String:
	if saved_week!=week: return "本週未完成"
	return "最快 "+Times.clock(best_cs)+(" · 零跌 "+Times.clock(clean_cs) if clean_cs else "")

func finish(elapsed: float, falls: int) -> bool:
	var time:=clampi(roundi(elapsed*100.),1,Format.MAX_TIME_CS)
	var bit:=1<<int(job().stamp)
	var changed:=(stamps & bit)==0
	result="委託完成 · "+Times.clock(time)
	if changed: result+=" · 新貼紙"
	stamps|=bit
	if week>saved_week:
		saved_week=week
		best_cs=0
		clean_cs=0
	if week==saved_week:
		if best_cs==0 or time<best_cs:
			best_cs=time
			changed=true
		if falls==0 and (clean_cs==0 or time<clean_cs):
			clean_cs=time
			changed=true
		result+="\n"+record_line()
	return changed
