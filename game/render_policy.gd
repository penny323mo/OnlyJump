extends RefCounted

const MODES := ["auto","full","economy"]
var mode:="auto"
var level:=0
var seconds:=0.
var frames:=0
var slow:=0
var fast:=0
var cooldown:=0.

func reset_window() -> void:
	seconds=0.
	frames=0
	slow=0
	fast=0

func select(value: Variant) -> void:
	if not value is String or value not in MODES: return
	mode=value
	level=2 if mode=="economy" else 0
	cooldown=0.
	reset_window()

# Sample rendered frames, never physics ticks. Skip background gaps and
# require several full windows in the same direction before resizing.
func sample(delta: float) -> bool:
	if mode!="auto" or delta<=0. or not is_finite(delta): return false
	if delta>.25:
		reset_window()
		return false
	if cooldown>0.:
		cooldown-=delta
		return false
	seconds+=delta
	frames+=1
	if seconds<1.: return false
	var average:=seconds/frames
	slow=slow+1 if average>.027 else 0
	fast=fast+1 if average<.019 else 0
	seconds=0.
	frames=0
	if slow>=3 and level<2: level+=1
	elif fast>=10 and level>0: level-=1
	else: return false
	cooldown=8.
	reset_window()
	return true
