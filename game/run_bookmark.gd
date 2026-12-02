extends RefCounted

const VERSION := 1
const MAX_CLOCK := 10_000_000.

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.get("version")!=VERSION: return false
	for key in ["ledge","falls","jumps","checkpoint","charges"]:
		var count: Variant = value.get(key)
		if not count is int or count<0 or count>10_000_000: return false
	for key in ["elapsed","yaw","pitch","reach","seconds"]:
		var number: Variant = value.get(key)
		if not (number is float or number is int) or not is_finite(number): return false
	if value.elapsed<=0. or value.elapsed>MAX_CLOCK or value.seconds<0. or value.seconds>15.: return false
	var foot: Variant = value.get("foot")
	var aim: Variant = value.get("aim")
	if not foot is Vector3 or not foot.is_finite() or not aim is Vector2 or not aim.is_finite(): return false
	var picked: Variant = value.get("picked")
	var ability: Variant = value.get("ability")
	if not picked is PackedStringArray or ability not in ["","double","jet","glide","hook"]: return false
	if ability=="double" and (value.charges==0 or value.seconds<=0.): return false
	if ability!="double" and value.charges!=0: return false
	if ability=="glide" and (value.seconds<=0. or value.seconds>6.): return false
	return value.get("alternate") is bool
