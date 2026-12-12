extends RefCounted

const VERSION := 2
const MAX_HEIGHT := 1000.0
const MAX_TIME_CS := 1_000_000_000
const MAX_COUNTER := 10_000_000

# Hash the exact ConfigFile payload. Re-encoding parsed floats or dictionaries
# would make validity depend on the engine version doing the reading.
static func encode(data: ConfigFile) -> String:
	var payload:=data.encode_to_text()
	return '[save]\nversion=%d\nsha256="%s"\n\n%s' % [VERSION,payload.sha256_text(),payload]

static func version_header(text: String) -> int:
	# Do this before parsing. A damaged field later in a future save must
	# never downgrade that save to a recoverable snapshot of our version.
	var in_save:=false
	var seen:=false
	var version:=0
	for raw: String in text.split("\n"):
		var line:=raw.get_slice(";",0).strip_edges().trim_prefix("\ufeff")
		if line.begins_with("["):
			in_save=line=="[save]"
			if not in_save and line.begins_with("[save"): return -1
			if in_save:
				if seen: return -1
				seen=true
		elif in_save and line.get_slice("=",0).strip_edges()=="version":
			var value:=line.get_slice("=",1).strip_edges()
			if version!=0 or value not in ["1","2"] or line.count("=")!=1: return -1
			version=int(value)
	if seen and version==0: return -1
	return version

static func inspect(text: String) -> Dictionary:
	var config:=ConfigFile.new()
	var version:=version_header(text)
	var corrupt:={"status":"corrupt","data":ConfigFile.new()}
	var unsupported:={"status":"unsupported","data":ConfigFile.new()}
	if version<0: return unsupported
	if version==VERSION:
		var boundary:=text.find("\n\n")
		if boundary<0: return corrupt
		var payload:=text.substr(boundary+2)
		if text.left(boundary)!='[save]\nversion=%d\nsha256="%s"' % [VERSION,payload.sha256_text()]: return corrupt
	if text.is_empty() or config.parse(text)!=OK or config.get_sections().is_empty(): return corrupt
	if config.has_section("save"):
		var parsed: Variant=config.get_value("save","version",0)
		if not parsed is int or parsed!=version or version==0: return unsupported
		# These fields were unconditional in every v1 writer. Optional
		# bookmarks, times and individual domain values are validated separately.
		for key in ["run/best_height","run/practice_unlocks","run/muted","controls/character",
				"controls/route_ring","controls/landing_guide","controls/segment_ghost","display/art_style"]:
			if not config.has_section_key(key.get_slice("/",0),key.get_slice("/",1)):
				return {"status":"partial","data":config}
	return {"status":"valid","data":config}

static func height(data: ConfigFile, route: Array, previous: Array) -> float:
	var current: Variant=data.get_value("run","best_height",-1.)
	if number_between(current,0.,MAX_HEIGHT): return float(current)
	var landmark: Variant=data.get_value("run","best_ledge","")
	if landmark is int: return route[clampi(landmark,0,route.size()-1)].y
	var old: Variant=data.get_value("run","best",-1.)
	var result:=0.
	if number_between(old,0.,MAX_HEIGHT):
		for i in previous.size():
			if old+.001>=previous[i]: result=route[i].y
	return result

static func number_between(value: Variant, minimum: float, maximum: float) -> bool:
	return (value is int or value is float) and is_finite(value) and value>=minimum and value<=maximum

static func integer_between(value: Variant, minimum: int, maximum: int) -> bool:
	return value is int and value>=minimum and value<=maximum

static func read_bool(data: ConfigFile, section: String, key: String, default: bool) -> bool:
	var value: Variant=data.get_value(section,key,default)
	return value if value is bool else default

static func load_data(current: String, previous: String, has_current: bool) -> Dictionary:
	var first := inspect(current) if has_current else {"status":"missing","data":ConfigFile.new()}
	if first.status in ["valid","unsupported"]: return first
	if not previous.is_empty():
		var backup := inspect(previous)
		if backup.status=="unsupported": return backup
		if backup.status=="valid":
			return {"status":"recovered","data":backup.data}
	if first.status=="partial": return {"status":"unsupported","data":first.data}
	return first
