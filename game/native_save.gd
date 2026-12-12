extends RefCounted

const Format = preload("res://game/save_file.gd")
var location: String
var expected := ""
var status := "ready"
var last_error := OK
var pending := ""
var acknowledged := ""

func _init(path: String) -> void:
	location=ProjectSettings.globalize_path(path)

func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		if DirAccess.dir_exists_absolute(path):
			return {"present":true,"error":ERR_FILE_CANT_OPEN,"bytes":PackedByteArray()}
		return {"present":false,"error":OK,"bytes":PackedByteArray()}
	var file := FileAccess.open(path,FileAccess.READ)
	if not file: return {"present":true,"error":FileAccess.get_open_error(),"bytes":PackedByteArray()}
	var length := file.get_length()
	var bytes := file.get_buffer(length)
	var error := OK if bytes.size()==length else ERR_FILE_CANT_READ
	return {"present":true,"error":error,"bytes":bytes}

func fingerprint(source: Dictionary) -> String:
	if not source.present: return "missing"
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	if not source.bytes.is_empty(): hash.update(source.bytes)
	return hash.finish().hex_encode()

func load_snapshot() -> ConfigFile:
	var primary := read_file(location)
	var backup := read_file(location+".previous")
	expected=fingerprint(primary)+":"+fingerprint(backup)
	if primary.error!=OK or backup.error!=OK:
		status="blocked"
		return ConfigFile.new()
	var choice := Format.load_data(primary.bytes.get_string_from_utf8(),backup.bytes.get_string_from_utf8(),primary.present)
	match choice.status:
		"unsupported": status="blocked"
		"recovered","corrupt": status=choice.status
	return choice.data

func offer(text: String) -> void:
	if status in ["blocked","conflict"]: return
	if text==acknowledged:
		pending=""
		status="saved"
		return
	pending=text
	retry()

func retry() -> void:
	if pending.is_empty() or status in ["blocked","conflict"]: return
	var lock:=location+".lock"
	var lock_error:=DirAccess.make_dir_absolute(lock)
	if lock_error!=OK:
		last_error=lock_error
		status="error"
		return
	last_error=replace_snapshot(pending)
	var release_error:=DirAccess.remove_absolute(lock)
	if last_error==OK:
		acknowledged=pending
		pending=""
		status="saved"
		if release_error!=OK:
			last_error=release_error
			status="blocked"
	elif last_error==ERR_ALREADY_IN_USE:
		status="conflict"
	else:
		status="error"

func replace_snapshot(text: String) -> Error:
	var primary := read_file(location)
	var backup := read_file(location+".previous")
	if primary.error!=OK: return primary.error
	if backup.error!=OK: return backup.error
	if expected!=fingerprint(primary)+":"+fingerprint(backup): return ERR_ALREADY_IN_USE
	var candidate:=text.to_utf8_buffer()
	var result:=write_checked(location+".candidate",candidate)
	if result!=OK: return result
	if Format.inspect(text).status!="valid": return ERR_INVALID_DATA

	if primary.present:
		var condition: String=Format.inspect(primary.bytes.get_string_from_utf8()).status
		if condition=="unsupported": return ERR_ALREADY_IN_USE
		if condition in ["corrupt","partial"]:
			# Create a separately verified copy before replacing unreadable data.
			var archive:=location+".corrupt-"+fingerprint(primary)
			result=preserve(archive,primary.bytes)
			if result!=OK: return result
		else:
			result=preserve(location+".previous",primary.bytes,true)
			if result!=OK: return result
			backup=primary
			expected=fingerprint(primary)+":"+fingerprint(backup)

	result=publish_candidate()
	if result==OK:
		expected=fingerprint({"present":true,"bytes":candidate})+":"+fingerprint(backup)
	return result

func publish_candidate() -> Error:
	return DirAccess.rename_absolute(location+".candidate",location)

func preserve(destination: String, bytes: PackedByteArray, replace := false) -> Error:
	var existing:=read_file(destination)
	if existing.error!=OK: return existing.error
	if existing.present and existing.bytes==bytes: return OK
	if existing.present and not replace: return ERR_ALREADY_IN_USE
	var staging:=destination+".candidate"
	var error:=write_checked(staging,bytes)
	return DirAccess.rename_absolute(staging,destination) if error==OK else error

func write_checked(path: String, bytes: PackedByteArray) -> Error:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if not file: return FileAccess.get_open_error()
	if not file.store_buffer(bytes): return file.get_error()
	file.flush()
	var error:=file.get_error()
	file.close()
	if error!=OK: return error
	var verified:=read_file(path)
	if verified.error!=OK: return verified.error
	return OK if verified.present and verified.bytes==bytes else ERR_FILE_CANT_WRITE
