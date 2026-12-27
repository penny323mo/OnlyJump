extends "res://tests/route.gd"

var slot: String
var batch: String

class LandingStorage extends "res://game/native_save.gd":
	var offers := 0

	func offer(text: String) -> void:
		offers+=1
		super.offer(text)

class FaultStorage extends "res://game/native_save.gd":
	var fault := ""

	func write_checked(path: String, bytes: PackedByteArray) -> Error:
		if path==location+".candidate":
			if fault=="permission": return ERR_FILE_NO_PERMISSION
			if fault=="partial":
				var error:=super.write_checked(path,bytes.slice(0,bytes.size()/2))
				return ERR_FILE_CANT_WRITE if error==OK else error
		return super.write_checked(path,bytes)

	func publish_candidate() -> Error:
		return ERR_FILE_CANT_WRITE if fault=="publish" else super.publish_candidate()


func reopen() -> void:
	if is_instance_valid(game): game.free()
	game=Game.new()
	game.record_path=slot
	root.add_child(game)
	await frames(2)

func required(ok: bool, message: String) -> bool:
	if not ok:
		printerr("FAIL ",message)
		quit(1)
	return ok

func bookmark() -> Dictionary:
	return {"version":1,"ledge":6,"foot":Land.ROUTE[6],"aim":Vector2.UP,"yaw":0.,"pitch":.4,"reach":6.8,
		"alternate":false,"elapsed":30.,"falls":1,"jumps":8,"checkpoint":6,"picked":PackedStringArray(),
		"ability":"","seconds":0.,"charges":0}

func historical() -> ConfigFile:
	var fixture:=ConfigFile.new()
	fixture.set_value("run","best_height",13.7)
	fixture.set_value("run","fastest_ascent",{"splits":{6:3000,12:4200,24:6000},"jumps":25,"falls":3})
	fixture.set_value("run","practice_unlocks",(1<<6)|(1<<12)|(1<<18))
	fixture.set_value("run","segment_ghost",{"version":1,"ascent_cs":6500,"samples":PackedVector4Array([Vector4(0,4,0,0),Vector4(1,5,0,1)])})
	fixture.set_value("run","muted",true)
	fixture.set_value("practice","times",{6:{"fastest":2100,"clean":2600},12:{"fastest":1900,"clean":0},18:{"fastest":750,"clean":810}})
	fixture.set_value("controls","character","dino")
	fixture.set_value("controls","route_ring",true)
	fixture.set_value("controls","landing_guide",false)
	fixture.set_value("controls","segment_ghost",false)
	fixture.set_value("display","art_style","oil")
	fixture.set_value("resume","foothold",bookmark())
	fixture.set_value("resume","best_cs",7200)
	return fixture

func read_save() -> ConfigFile:
	var data:=ConfigFile.new()
	data.load(slot)
	return data

func same_domains(before: ConfigFile, exceptions := []) -> bool:
	var current:=read_save()
	for section in before.get_sections():
		for key in before.get_section_keys(section):
			if "%s/%s" % [section,key] in exceptions: continue
			if not required(current.get_value(section,key,null)==before.get_value(section,key),"preserve "+section+"/"+key): return false
	return true

func legacy() -> bool:
	for mode in ["best","best_ledge"]:
		slot=batch.path_join(mode+".cfg")
		var fixture:=ConfigFile.new()
		fixture.set_value("run",mode,Land.PREVIOUS_HEIGHTS[7] if mode=="best" else 7)
		fixture.set_value("controls","character","dino")
		fixture.set_value("run","muted",true)
		if not required(fixture.save(slot)==OK,"write historical fixture"): return false
		for cycle in 3:
			await reopen()
			if not required(is_equal_approx(game.best,Land.ROUTE[7].y) and game.muted and game.player.costumes.key=="dino","legacy landmark and settings"): return false
			game.save_record()
	return true

func cross_domains() -> bool:
	var before:=historical()
	if not required(before.save(slot)==OK,"seed pre-collection schema"): return false
	await reopen()
	if not required(game.art.lost_property.collected==0,"missing collection starts empty"): return false
	game.save_record()
	if not same_domains(before): return false
	game.start_run(0,true)
	game.player.reset_at(game.art.lost_property.markers[1].global_position+Vector3.UP*.25)
	await frames(22)
	if not required(game.art.lost_property.collected==2 and game.resumed_ascent,"collect on resumed route"): return false
	var safe:=game.resume_point.duplicate(true)
	game.player.reset_at(game.player.position+Vector3.UP)
	game.interrupt_run()
	await reopen()
	if not required(game.art.lost_property.collected==2 and not safe.is_empty() and game.resume_point==safe,"permanent bit survives rollback to the same last safe foothold"): return false
	if not same_domains(before,["resume/foothold"]): return false
	var saved:=game.resume_point.duplicate(true)
	for id: int in [6,12,18]:
		game.start_run(id)
		game.player.reset_at(game.art.lost_property.markers[0].global_position+Vector3.UP*.25)
		await frames(18)
		game.player.reset_at(Vector3.DOWN*10.)
		await frames(4)
		if not required(game.falls>0,"practice fall fixture"): return false
		game.start_run(id)
		game.toggle_pause()
		game.web_command(["segment_ghost",true])
		game.toggle_pause()
		game.elapsed=5.
		game.on_landing(game.practice_goal,0.)
		await reopen()
		if not required(game.resume_point==saved and game.art.lost_property.collected==2 and
			game.practice_times.records[id]=={"fastest":500,"clean":500},"practice cannot change the ascent"): return false
		if not same_domains(before,["resume/foothold","practice/times","controls/segment_ghost"]): return false
	game.web_command(["mute"])
	await reopen()
	if not required(not game.muted and game.resume_point==saved and game.art.lost_property.collected==2,"settings preserves save"): return false
	game.start_run()
	await reopen()
	return required(game.resume_point.is_empty() and game.art.lost_property.collected==2,"restart clears bookmark only")

func completion() -> bool:
	for i in 6:
		await reopen()
		game.muted=true
		var existing:=game.summit_times.best.duplicate(true)
		var old_trace:=game.segment_ghost.trace()
		game.start_run()
		game.resume_point=bookmark()
		game.save_record()
		if i in [0,3]:
			game.segment_ghost.enter_segment(5.,Land.ROUTE[6],true)
			game.segment_ghost.exit_segment(6.,Land.ROUTE[9])
		game.elapsed=[65.,64.,62.,63.,62.,70.][i]
		game.player.jump_count=30+i
		game.falls=i
		game.player.reset_at(Land.ROUTE[24])
		game.on_landing(24,0.)
		var expected:=game.summit_times.best.duplicate(true)
		var trace:=game.segment_ghost.trace()
		var height:=game.best
		await reopen()
		if not required(game.summit_times.best==expected and game.resume_point.is_empty() and game.segment_ghost.trace()==trace,
			"immediate reopen after official finish "+str(i)): return false
		if i==0 and not required(is_equal_approx(height,20.7) and is_equal_approx(game.best,height),"official height is in completion"): return false
		if i in [3,4,5] and not required(expected==existing,"slower/tied finish preserves best"): return false
		if i==3 and not required(trace.ascent_cs==6300 and trace!=old_trace,"slower official can improve eligible ghost"): return false
		if i in [1,2,4,5] and not required(trace==old_trace,"faster no-trace and other noneligible finishes preserve ghost"): return false
	var official:=game.summit_times.best.duplicate(true)
	var saved_ghost:=game.segment_ghost.trace()
	game.resume_point=bookmark()
	game.muted=true
	game.save_record()
	game.start_run(0,true)
	game.elapsed=55.
	game.on_landing(24,0.)
	await reopen()
	return required(game.resume_point.is_empty() and game.resumed_best_cs==5500 and
		game.summit_times.best==official and game.segment_ghost.trace()==saved_ghost,"resumed finish is independent")

func invalid_data() -> bool:
	var fixture:=historical()
	fixture.set_value("run","best_height","broken")
	fixture.set_value("run","best_ledge",7)
	fixture.set_value("run","fastest_ascent",{"splits":{24:1000000001},"jumps":4,"falls":0})
	fixture.set_value("controls","route_ring","true")
	fixture.set_value("discovery","lost_property",-1)
	fixture.set_value("run","segment_ghost",{"version":1,"ascent_cs":8000,"samples":PackedVector4Array([Vector4.ZERO,Vector4(NAN,0,0,1)])})
	fixture.set_value("practice","times",{6:{"fastest":100,"clean":50},12:{"fastest":"bad"}})
	var bad:=bookmark()
	bad.elapsed=INF
	fixture.set_value("resume","foothold",bad)
	fixture.save(slot)
	await reopen()
	if not required(is_equal_approx(game.best,Land.ROUTE[7].y) and not game.show_route_ring and game.muted and
		game.player.costumes.key=="dino" and game.resume_point.is_empty() and game.segment_ghost.trace().is_empty() and
		game.summit_times.best.is_empty() and game.art.lost_property.collected==0 and
		game.practice_times.records=={6:{"fastest":100,"clean":0}} and game.resumed_best_cs==7200,"validate malformed domains independently"): return false
	var future:=historical()
	future.set_value("save","version",99)
	future.save(slot)
	var raw:=FileAccess.get_file_as_bytes(slot)
	await reopen()
	game.web_command(["mute"])
	return required(FileAccess.get_file_as_bytes(slot)==raw,"future snapshot is untouched")

func stable_bits() -> bool:
	for mask in 8:
		var fixture:=historical()
		fixture.set_value("discovery","lost_property",mask|(1<<21))
		fixture.save(slot)
		await reopen()
		var cards:=game.art.lost_property.cards()
		if not required(cards[0][2]==bool(mask&1) and cards[1][2]==bool(mask&2) and cards[2][2]==bool(mask&4),"legacy identities for "+str(mask)): return false
		var lost:=game.art.lost_property
		var display := lost.cards([["future","",0,Vector3.ZERO,21],lost.ITEMS[2],lost.ITEMS[0],lost.ITEMS[1]])
		if not required(display[0][2] and display[1]==cards[2] and display[2]==cards[0] and display[3]==cards[1],"new IDs and reordered display retain identity"): return false
		game.save_record()
		if not required(read_save().get_value("discovery","lost_property",0)==(mask|(1<<21)),"retain unknown future bit"): return false
	return true

func failed_write() -> bool:
	slot=batch.path_join("missing/save.cfg")
	await reopen()
	game.muted=true
	game.save_record()
	if not required(not FileAccess.file_exists(slot),"missing parent exercises write failure"): return false
	if not required(DirAccess.make_dir_recursive_absolute(slot.get_base_dir())==OK,"restore the filesystem"): return false
	game.interrupt_run()
	return required(read_save().get_value("run","muted",false),"retry pending mutation on interruption")

func recovery() -> bool:
	var before:=historical()
	before.save(slot)
	await reopen()
	game.web_command(["mute"])
	var preserved:=FileAccess.get_file_as_bytes(slot+".previous")
	if not required(not preserved.is_empty(),"a recoverable previous revision exists"): return false
	var corrupt:="[run]\nbest_height=(\n".to_utf8_buffer()
	var file:=FileAccess.open(slot,FileAccess.WRITE)
	file.store_buffer(corrupt)
	file.close()
	await reopen()
	if not required(game.muted and game.resume_point==bookmark() and game.native_save.status=="recovered" and
		FileAccess.get_file_as_bytes(slot)==corrupt,"truncated original remains before recovery commit"): return false
	game.web_command(["mute"])
	var archives:=DirAccess.get_files_at(batch)
	var found:=false
	for name: String in archives:
		if name.begins_with("summit.cfg.corrupt-") and FileAccess.get_file_as_bytes(batch.path_join(name))==corrupt: found=true
	if not required(found and FileAccess.get_file_as_bytes(slot+".previous")==preserved,
		"recovery preserves corrupt bytes and previous valid data"): return false
	return same_domains(before,["run/muted"])

func native_conflict() -> bool:
	historical().save(slot)
	await reopen()
	var stale:=Game.new()
	stale.record_path=slot
	root.add_child(stale)
	await frames(2)
	game.art.lost_property.load_collected(2)
	game.start_run()
	var winner:=FileAccess.get_file_as_bytes(slot)
	stale.web_command(["mute"])
	var status: String=stale.native_save.status
	stale.free()
	return required(status=="conflict" and FileAccess.get_file_as_bytes(slot)==winner and
		not read_save().has_section_key("resume","foothold"),"stale native settings cannot resurrect abandoned bookmark")

func fault_stages() -> bool:
	var before:=historical()
	var expected:=before.encode_to_text().to_utf8_buffer()
	if not required(before.save(slot)==OK,"seed last known valid before injection"): return false
	before.set_value("save","version",1)
	before.set_value("run","muted",false)
	var replacement:=before.encode_to_text()
	var store:=FaultStorage.new(slot)
	store.load_snapshot()
	for fault in ["permission","partial","publish"]:
		store.fault=fault
		store.offer(replacement)
		if not required(store.status=="error" and store.pending==replacement and
			FileAccess.get_file_as_bytes(slot)==expected,"failed "+fault+" keeps last valid and dirty state"): return false
		if fault=="publish" and not required(FileAccess.get_file_as_bytes(slot+".previous")==expected,
			"previous known valid is safe before publication"): return false
	store.fault=""
	store.retry()
	return required(store.status=="saved" and store.pending.is_empty() and
		FileAccess.get_file_as_string(slot)==replacement,"bounded retry publishes exactly one complete new snapshot")

func policy() -> bool:
	await reopen()
	game.muted=true
	game.resume_point=bookmark()
	game.start_run(0,true)
	game.elapsed=40.
	game.on_landing(12,0.)
	if not required(game.practice_unlocks==0 and game.summit_times.arrivals.is_empty(),"current resumed policy preserves ranking and leaves practice locked"): return false
	game.start_run()
	game.elapsed=41.
	game.on_landing(6,0.)
	game.start_run(6)
	game.elapsed=43.
	game.on_landing(12,0.)
	return required(game.practice_unlocks==(1<<6) and game.summit_times.best.is_empty(),"fresh official can unlock; practice cannot")

func seed_text(path: String, text: String) -> void:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text)
	file.close()

func sealed_saves() -> bool:
	var fixture:=historical()
	fixture.set_value("discovery","lost_property",7)
	var old:="[save]\nversion=1\n"+fixture.encode_to_text()
	seed_text(slot+".previous",old)
	var partial:="[save]\nversion=1\n[run]\nbest_height=13.7\n"
	seed_text(slot,partial)
	await reopen()
	if not required(game.native_save.status=="recovered" and game.art.lost_property.collected==7 and game.resume_point==bookmark(),"recover complete v1 instead of rotating parseable fragment"): return false
	game.web_command(["mute"])
	if not required(FileAccess.get_file_as_string(slot+".previous")==old,"never rotate fragment onto backup"): return false
	var complete:=FileAccess.get_file_as_string(slot)
	for damaged in [complete.left(complete.find("[resume]")),complete.replace("lost_property=7","lost_property=1")]:
		seed_text(slot,damaged)
		await reopen()
		if not required(game.native_save.status=="recovered" and game.art.lost_property.collected==7,"detect truncation and changed bytes"): return false
		game.web_command(["mute"])
	game.start_run()
	for i in 2:
		await reopen()
		if not required(game.resume_point.is_empty() and game.art.lost_property.collected==7 and game.summit_times.best.jumps==25,"no resurrection after abandonment"): return false
		game.web_command(["mute"])
	return true

func headers() -> bool:
	var old:=historical().encode_to_text()
	seed_text(slot+".previous",old)
	for header in ["[save]\nversion=99","[save]\nversion=\"1\"","[save]\nversion=(", "[save]\n", "[save]\nversion=99\nversion=1", "[save"]:
		var future: String=header+"\n[run]\nbest_height=(\n"
		seed_text(slot,future)
		await reopen()
		game.web_command(["mute"])
		if not required(game.native_save.status=="blocked" and FileAccess.get_file_as_string(slot)==future and FileAccess.get_file_as_string(slot+".previous")==old,"malformed/future header stays read only even with bad tail"): return false
	return true

func support() -> bool:
	for kind in ["midair","other","unearned","duplicate","lift","platter","valid","incline"]:
		var fixture:=historical()
		var point:=bookmark()
		match kind:
			"midair": point.foot.y+=4.
			"other": point.ledge=7
			"unearned":
				point.ability="double"
				point.seconds=15.
				point.charges=3
			"duplicate": point.picked=PackedStringArray(["jet","jet"])
			"lift":
				point.ledge=Land.Branches.LIFT
				point.foot=game.art.stop_position(point.ledge)
			"platter":
				point.ledge=8
				point.foot=Land.ROUTE[8]
			"incline":
				game.start_run()
				game.player.reset_at(Land.ROUTE[17]+Vector3.BACK*.08+Vector3.UP*.12)
				await frames(45)
				point.ledge=17
				point.foot=game.player.position
		fixture.set_value("resume","foothold",point)
		fixture.save(slot)
		await reopen()
		await frames(3)
		if not required(game.resume_point.is_empty()==(kind not in ["valid","incline"]) and game.summit_times.best.jumps==25 and game.muted,"restored support and power validation "+kind): return false
	return true

func landing_save() -> bool:
	await reopen()
	var storage:=LandingStorage.new(slot)
	storage.load_snapshot()
	game.native_save=storage
	game.start_run()
	game.player.reset_at(Land.ROUTE[6]+Vector3.UP*.15)
	for tick in 45:
		await frames(1)
		if game.ledge==6: break
	print("Checkpoint offers on first contact: ",storage.offers)
	if not required(game.ledge==6 and storage.offers==1 and storage.status=="saved","one save on checkpoint contact"): return false
	var data:=read_save()
	if not required(data.get_value("run","practice_unlocks",0)&(1<<6)!=0 and
			data.get_value("resume","foothold",{}).get("ledge")==6 and
			data.get_value("run","best_height",0.)==snappedf(game.player.position.y,.1),"checkpoint snapshot includes unlock, foothold and height"): return false
	await frames(12)
	if not required(storage.offers==1,"no trailing write after checkpoint"): return false
	await reopen()
	game.start_run(0,true)
	await frames(10)
	return required(game.ledge==6 and game.resumed_ascent and game.highest_checkpoint==6,"checkpoint reopens for resume")

func running_save() -> bool:
	await reopen()
	game.start_run()
	await frames(12)
	if not await leap(1): return false
	if not required(game.resume_point.is_empty(),"running contact is not a safe stop"): return false
	await frames(15)
	if not required(game.resume_point.get("ledge")==1 and game.native_save.status=="saved","save at first stop before periodic autosave"): return false
	var safe:=game.resume_point.duplicate(true)
	game.web_command(["jump"])
	await frames(10)
	if not required(not game.player.is_on_floor() and game.resume_point==safe,"takeoff preserves previous stop"): return false
	game.player.reset_at(Land.ROUTE[8]+Vector3.UP*.15)
	await frames(45)
	if not required(game.ledge==8 and game.resume_point==safe,"turntable does not replace a safe stop"): return false
	await reopen()
	if not required(game.resume_point==safe,"reopen keeps last safe stop"): return false
	game.start_run(0,true)
	await frames(10)
	return required(game.ledge==1 and game.resumed_ascent,"cold resume at first stop")

func platter_save() -> bool:
	await reopen()
	game.start_run()
	var hub:=game.art.platter.global_position
	game.player.reset_at(hub+Vector3.UP*.3)
	await frames(16)
	if not required(game.player.standing_platform==game.art.platter and game.resume_point.is_empty(),"vinyl is not a foothold"): return false
	game.web_command(["stick",.72,0])
	for tick in 65:
		await frames(1)
		if not required(game.player.is_on_floor() and game.ledge==8,"same ledge across bevel"): return false
		if game.player.position.x-hub.x>1.68: break
	game.web_command(["stick",0,0])
	await frames(12)
	if not required(game.player.position.x-hub.x>1.68 and game.player.is_on_floor() and
			game.player.standing_platform==null and game.ledge==8 and game.elapsed<2.,"stopped on stationary wood before periodic save"): return false
	if not required(game.resume_point.get("ledge")==8 and game.native_save.status=="saved","first safe stop after leaving vinyl"): return false
	await reopen()
	if not required(game.resume_point.get("ledge")==8,"reopen the cabinet foothold"): return false
	game.start_run(0,true)
	await frames(10)
	return required(game.resumed_ascent and game.ledge==8 and game.player.standing_platform==null and
			game.player.position.x-hub.x>1.68,"resume on wood, never on vinyl")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	if not required(args.size()==2 and args[1].is_absolute_path(),"pass scenario and an absolute isolated folder"): return
	batch=args[1]
	if not required(DirAccess.make_dir_recursive_absolute(batch)==OK,"make isolated folder"): return
	slot=batch.path_join("summit.cfg")
	var ok:=false
	match args[0]:
		"landing": ok=await landing_save()
		"running": ok=await running_save()
		"platter": ok=await platter_save()
		"support": ok=await support()
		"sealed": ok=await sealed_saves()
		"headers": ok=await headers()
		"legacy": ok=await legacy()
		"cross": ok=await cross_domains()
		"completion": ok=await completion()
		"invalid": ok=await invalid_data()
		"identity": ok=await stable_bits()
		"retry": ok=await failed_write()
		"recovery": ok=await recovery()
		"conflict": ok=await native_conflict()
		"policy": ok=await policy()
		"fault": ok=fault_stages()
	if not ok: quit(1); return
	print("PASS save integrity ",args[0])
	if is_instance_valid(game): game.free()
	quit()
