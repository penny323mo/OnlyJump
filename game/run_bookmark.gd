extends RefCounted

const VERSION := 1
const MAX_CLOCK := 10_000_000.

static func valid(value: Variant) -> bool:
	if not value is Dictionary or not value.get("version") is int or value.version!=VERSION: return false
	for key in ["ledge","falls","jumps","checkpoint","charges"]:
		var count: Variant = value.get(key)
		if not count is int or count<0 or count>10_000_000: return false
	for key in ["elapsed","yaw","pitch","reach","seconds"]:
		var number: Variant = value.get(key)
		if not (number is float or number is int) or not is_finite(number): return false
	if value.elapsed<=0. or value.elapsed>MAX_CLOCK or value.seconds<0. or value.seconds>15.: return false
	var foot: Variant = value.get("foot")
	var aim: Variant = value.get("aim")
	if not foot is Vector3 or not foot.is_finite() or not aim is Vector2 or not aim.is_finite() or aim.length_squared()>1.01: return false
	if absf(value.yaw)>TAU or not value.pitch>=0. or value.pitch>PI/2. or value.reach<0. or value.reach>100.: return false
	var picked: Variant = value.get("picked")
	var ability: Variant = value.get("ability")
	if not picked is PackedStringArray or ability not in ["","double","jet","glide","hook"]: return false
	if ability=="double" and (value.charges==0 or value.seconds<=0.): return false
	if ability!="double" and value.charges!=0: return false
	if ability=="glide" and (value.seconds<=0. or value.seconds>6.): return false
	if ability=="jet" and (value.seconds<=0. or value.seconds>3.): return false
	if ability in ["","hook"] and value.seconds!=0.: return false
	if picked.size()>4 or (ability!="" and not picked.has(ability)): return false
	for item: String in picked:
		if picked.count(item)!=1 or item not in ["double","jet","glide","hook"]: return false
	return value.get("alternate") is bool
