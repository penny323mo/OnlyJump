extends Node3D

# A single ascent's optional race. The clock is the run clock, never wall
# time. Four actions can buy up to three seconds of waiting time.
const Stage=preload("res://game/islands.gd")
const Models=preload("res://game/dispatch_models.gd")
const BASE_SECONDS:=15
const PHRASE:=7.
const STAMPS:=1
const MUSIC:=2
const MOTOR:=4
const HARBOUR:=8
const FULL_SET:=STAMPS|MUSIC|MOTOR|HARBOUR
const BREACH:=2.15
const STAMP_SOUND:=preload("res://audio/stamp.wav")
const GROOVE_SOUND:=preload("res://audio/groove.wav")
const MOTOR_SOUND:=preload("res://audio/race.wav")
const WHALE_SOUND:=preload("res://audio/whale.wav")
const TICKET_SOUND:=preload("res://audio/ticket.wav")
const FERRY_SOUND:=preload("res://audio/ferry.wav")
const SHUTTER:=preload("res://audio/shutter.wav")
const TICK_SOUND:=preload("res://audio/tick.wav")
const CROSSING:=[
	preload("res://audio/crossing-0.wav"),preload("res://audio/crossing-1.wav"),
	preload("res://audio/crossing-2.wav"),preload("res://audio/crossing-3.wav"),
	preload("res://audio/crossing-4.wav"),preload("res://audio/crossing-5.wav")]
var enabled:=false
var muted:=false:
	set(value):
		muted=value
		if muted: voice.stop()
var upper_only:=false
var earned:=0
var ready_to_race:=false
var finish_at:=-1.
var result:=""
var arrival:=""
var launch_from:=-1
var raced:=false
var marks:=0
var beat_end:=-1.
var turntable:=false
var last_beat:=-1
var last_tick:=4
var race_stage:=18
var reward:=""
var reward_until:=0.
var miss_hint:=""
var missed_at:=-1
var miss_hint_until:=0.
var voice:=AudioStreamPlayer.new()
var stamps: Array[MeshInstance3D]=[]
var notes: Array[MeshInstance3D]=[]
var cars: Array[MeshInstance3D]=[]
var ship:=MeshInstance3D.new()
var propeller:=MeshInstance3D.new()
var whale: MeshInstance3D
var tail: MeshInstance3D
var key: MeshInstance3D
var pennant: MeshInstance3D
var snapshot_camera: MeshInstance3D
var print_card: MeshInstance3D
var photo_until:=-1.
# A highlight stores this value by reference. Replace the dictionary on
# each transition, including each catch. Playback only calls pose().
var event: Dictionary={}
var shown:=""

func build(paint: Material) -> void:
	var art:=Models.new()
	var coin:=art.stamp()
	for i in 3: stamps.append(model(coin,paint))
	for colour: Color in [Models.GOLD,Models.TEAL]:
		notes.append(model(art.note(colour),paint))
	for colour: Color in [Models.RED,Models.TEAL]:
		cars.append(model(art.speedster(colour),paint))
	ship.mesh=art.airship()
	ship.material_override=paint
	ship.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ship)
	ship.hide()
	propeller.mesh=art.propeller()
	propeller.material_override=paint
	propeller.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	propeller.position=Vector3(-1.585,0,0)
	ship.add_child(propeller)
	pennant=model(art.pennant(),paint,ship)
	pennant.position=Vector3(-.44,.56,0)
	whale=model(art.whale(),paint)
	tail=model(art.flukes(),paint,whale)
	tail.position=Vector3(-1.48,.12,0)
	key=model(art.winder(),paint,whale)
	key.position=Vector3(-.398,.728,0)
	snapshot_camera=model(art.instant_camera(),paint)
	print_card=model(art.instant_print(),paint,snapshot_camera)
	add_child(voice)

func model(mesh: Mesh, paint: Material, pivot: Node3D=null) -> MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.mesh=mesh
	part.material_override=paint
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if pivot:
		pivot.add_child(part)
	else:
		add_child(part)
		part.hide()
	return part

func reset(active: bool, last_section:=false) -> void:
	enabled=active
	upper_only=last_section
	earned=0
	finish_at=-1.
	result=""
	arrival=""
	ready_to_race=false
	last_tick=4
	race_stage=18
	reward=""
	reward_until=0.
	photo_until=-1.
	event={}
	cancel_attempt()
	voice.stop()
	pose(0.,event)

func count() -> int:
	return (earned&1)+((earned>>1)&1)+((earned>>2)&1)+((earned>>3)&1)

func bonus() -> int:
	return mini(3,count())

func duration() -> int:
	return BASE_SECONDS+bonus()

func rival(time: float) -> float:
	if finish_at<0. or time>finish_at or not result.is_empty(): return -1.
	return clampf(1.-(finish_at-time)/duration(),0.,1.)

func cancel_attempt() -> void:
	miss_hint=""
	marks=0
	beat_end=-1.
	turntable=false
	launch_from=-1
	raced=false
	if not event.is_empty() and event.kind!="ship": event={}

func stamp_at(i: int) -> Vector3:
	var a: Vector3=Stage.ROUTE[2]
	var b: Vector3=Stage.ROUTE[3]
	# From a head-on camera the far two stamps would otherwise coincide.
	# Keep a direct line through the three pickup radii.
	var p: Vector3=a.lerp(b,.37+.215*i)+(b-a).cross(Vector3.UP).normalized()*[-.16,.28,-.28][i]
	p.y=a.y+[1.32,1.94,1.52][i]
	return p

func stamp_bounds(camera: Camera3D, size: Vector2) -> Rect2:
	var area:=Rect2()
	if event.get("kind")!="stamps":return area
	var diagonal: Vector3=(camera.global_basis.x+camera.global_basis.y)*.273
	for coin in stamps:
		if not coin.visible or camera.is_position_behind(coin.position): continue
		var centre:=camera.unproject_position(coin.position)/size
		var extent: Vector2=(camera.unproject_position(coin.position+diagonal)/size-centre).abs()
		var box:=Rect2(centre-extent,extent*2.)
		area=area.merge(box) if area.has_area() else box
	return area

func sound(stream: AudioStream, pitch: float, level: float) -> void:
	if muted: return
	if voice.stream!=stream: voice.stream=stream
	voice.volume_db=level
	voice.pitch_scale=pitch
	voice.play()

func award(bit: int, label: String, time: float) -> void:
	if earned&bit or finish_at>=0.: return
	earned|=bit
	reward=label+(" · 齊章金旗" if earned==FULL_SET else " · 飛船 +1 秒")
	reward_until=time+1.65
	if bit==HARBOUR:sound(WHALE_SOUND,1.,-15.)
	else:sound(TICKET_SOUND,1.,-14.)

func jump(id: int, time: float, foot: Vector3, ground: bool, fast: bool) -> void:
	if not enabled or finish_at>=0.: return
	miss_hint=""
	raced=false
	if not ground:
		launch_from=-1
		if not event.is_empty() and event.kind=="cars": event={}
		return
	if id==18 and ready_to_race:
		finish_at=time+duration()
		last_tick=duration()
		event={"kind":"ship","at":time,"limit":finish_at,"full":earned==FULL_SET}
		sound(FERRY_SOUND,1.,-15.)
		return
	if upper_only: return
	launch_from=id
	if id==11 and fast and not (earned&MOTOR):
		raced=true
		event={"kind":"cars","at":time,"foot":foot}
		sound(MOTOR_SOUND,1.,-12.)

func miss(id: int, time: float, tip: String) -> void:
	missed_at=id
	miss_hint=tip
	miss_hint_until=time+2.

func land(id: int, time: float, foot:=Vector3.INF) -> void:
	if not enabled: return
	miss_hint=""
	if finish_at>=0.:
		# Alternate paths use IDs above 100. Entering a branch alone
		# is not the same as reaching the washer or ladder.
		if id in [21,22,23]:race_stage=maxi(race_stage,id)
		if id==24 and result.is_empty():
			voice.stop()
			var margin:=finish_at-time
			# Sound and the printed pass use the same unrounded decision as the clock.
			arrival="late" if margin<0. else ("gold" if earned==FULL_SET else "aboard")
			var hundredths:=roundi(absf(margin)*100.)
			var difference:="<0.01 秒" if hundredths==0 else "%.2f 秒"%(hundredths/100.)
			if margin==0.: result="準時趕上尾班飛船"
			else: result=("趕上尾班飛船 · 早 " if margin>0. else "尾班飛船 · 遲 ")+difference
			if earned==FULL_SET:result+=" · 齊章金旗"
		return
	if id==18:
		cancel_attempt()
		ready_to_race=true
		event={"kind":"ship","at":time,"limit":-1.,"full":earned==FULL_SET}
		return
	if ready_to_race:
		ready_to_race=false
		event={}
	if upper_only: return
	if id==3 and launch_from==2 and not (earned&STAMPS):
		if marks in [3,5,6,7]:award(STAMPS,"集齊郵章",time)
		else:miss(id,time,"郵章 0/2 · 向章心跳" if marks==0 else "郵章 1/2 · 仲差一枚")
	if id==12 and launch_from==11 and raced:
		award(MOTOR,"飛車入彎",time)
	if id==16 and launch_from==15 and not (earned&HARBOUR) and foot.is_finite():
		var offset:=foot-Stage.ROUTE[16]
		if absf(offset.x)<=Stage.LANE_HALF_WIDTH and absf(offset.z)<=Stage.LANE_HALF_DEPTH:
			award(HARBOUR,"鋼樑鯨躍",time)
			event={"kind":"whale","at":time}
		else:
			# Distance to the closest point of the paint, including corners.
			# Right along the approach from the reel points towards negative X.
			var edge:=Vector2(maxf(0.,absf(offset.x)-Stage.LANE_HALF_WIDTH),maxf(0.,absf(offset.z)-Stage.LANE_HALF_DEPTH))
			var advice:="收短助跑" if offset.z>0. else "加多一步"
			if edge.x>edge.y: advice="向右修正" if offset.x>0. else "向左修正"
			miss(id,time,"差 %d cm · "%maxi(1,ceili(edge.length()*100.-.0002))+advice)
	raced=false
	launch_from=-1
	marks=0
	if event.get("kind")=="stamps" or (event.get("kind")=="cars" and id!=12): event={}
	if beat_end>=0.:
		if id==8 and time<=beat_end:
			turntable=true
			event={"kind":"notes","at":beat_end-PHRASE,"origin":Stage.ROUTE[8]}
		elif id!=7 or turntable:
			if id==9 and turntable and time<=beat_end: award(MUSIC,"踩中尾拍",time)
			beat_end=-1.
			turntable=false
			event={}
	match id:
		2:
			if not (earned&STAMPS): event={"kind":"stamps","at":time,"marks":0}
		7:
			if not (earned&MUSIC) and beat_end<0.:
				beat_end=time+PHRASE
				last_beat=-1
				event={"kind":"notes","at":time,"origin":Stage.ROUTE[7]+Stage.SPEAKER_TOP}

func snap(time: float, foot: Vector3, yaw: float, reach: float, free_stage: bool) -> void:
	if not enabled or upper_only or finish_at>=0.: return
	photo_until=time+2.8
	if not free_stage or not event.is_empty(): return
	event={"kind":"camera","at":time,"foot":foot,"yaw":yaw,"reach":reach}
	sound(SHUTTER,1.,-13.)

func advance(time: float, foot: Vector3) -> void:
	if not event.is_empty():
		match event.kind:
			"camera":
				if time-event.at>1.82: event={}
			"stamps":
				if launch_from==2:
					for i in 3:
						if marks&(1<<i): continue
						var gap:=stamp_at(i)-foot
						if gap.y<-.19 or gap.y>1.36 or gap.x*gap.x+gap.z*gap.z>.25: continue
						marks|=1<<i
						event={"kind":"stamps","at":event.at,"marks":marks}
						sound(STAMP_SOUND,[1.,1.122,1.334][i],-14.)
			"cars":
				if time-event.at>1.22: event={}
			"whale":
				if time-event.at>BREACH:event={}
			"notes":
				if time>beat_end: cancel_attempt()
				else:
					var beat:=floori((time-event.at)*2.)
					if beat>last_beat:
						last_beat=beat
						sound(GROOVE_SOUND,[1.,1.,1.335,1.5][beat%4],-14. if turntable else -17.)
			"ship":
				if finish_at>=0. and result.is_empty():
					var tick:=ceili(finish_at-time)
					if tick<last_tick and tick>0:
						last_tick=tick
						if tick<=3:
							sound(TICK_SOUND,1.+.12*(3-tick),-12.)
						elif foot.y>=Stage.ROUTE[18].y-.7:
							# Alternate two half-bars on the game clock. Let a fast
							# ascent reach the last phrase before the time warning.
							var part:=2 if race_stage>=23 or tick<=6 else (1 if race_stage>=21 or tick<=10 else 0)
							var answer:=(duration()-tick-1)%2
							sound(CROSSING[part*2+answer],1.,-18.+part)
					if time>finish_at+2.: event={}
	if not event.is_empty() or not shown.is_empty(): pose(time,event)

func seconds_left(deadline: float, time: float) -> float:
	return ceili((deadline-time)*10.)/10.

func cue(id: int, time: float) -> String:
	if not enabled: return ""
	if finish_at>=0.:
		if time>finish_at: return "飛船開咗 · 仍可登頂" if time-finish_at<2. else ""
		return "追飛船　%.1f 秒"%seconds_left(finish_at,time)
	if ready_to_race: return "起跳追飛船 · %d 秒"%duration()
	if upper_only: return ""
	if id==10 and time<photo_until: return "古董相機留影 · 暫停睇相"
	if id==missed_at and time<miss_hint_until and not miss_hint.is_empty(): return miss_hint
	if time<reward_until: return reward
	if id==2 and not (earned&STAMPS):
		return "穿過兩枚郵章 → 電視" if marks==0 else ("郵章已齊 · 落電視" if marks in [3,5,6,7] else "仲差一枚郵章")
	if beat_end>time:
		return ("接拍去琴鍵" if turntable else "黑膠 → 琴鍵")+"　%.1f 秒"%seconds_left(beat_end,time)
	if id==11 and not (earned&MOTOR): return "加速跳去跑車" if launch_from!=11 else ""
	if id==15 and not (earned&HARBOUR):return "跳中鋼樑黃格"
	return ""

func at_berth(time: float, portrait: bool) -> void:
	# The same craft as the last six jumps, moored over the harbour.
	# This is a title pose only. Never create a film or race event here.
	if shown!="berth":
		shown="berth"
		ship.show()
		pennant.hide()
	# Leave sky between the gondola and the suspension tower. In portrait
	# keep the tail clear of the wordmark even at the top of the bob.
	var dock:=Vector3(-1.98,3.44,-8.24) if portrait else Vector3(-5.27,6.92,-5.28)
	var heading:=.36 if portrait else .68
	ship.position=dock+Vector3.RIGHT.rotated(Vector3.UP,heading)*(.62*sin(.27*time))
	ship.position.y+=.135*sin(time*1.24)
	ship.rotation=Vector3(.04*cos(time),heading+.34+.15*sin(.47*time),.067+.046*sin(.83*time))
	propeller.rotation=Vector3(-time*8.,PI*.5,0.)

func pose(time: float, shot: Dictionary) -> void:
	var kind: String=shot.get("kind","")
	if kind!=shown:
		for node in stamps: node.visible=kind=="stamps"
		for node in notes: node.visible=kind=="notes"
		for node in cars: node.visible=kind=="cars"
		ship.visible=kind=="ship"
		whale.visible=kind=="whale"
		snapshot_camera.visible=kind=="camera"
		shown=kind
	if kind.is_empty():return
	var age: float=maxf(0.,time-shot.at)
	match kind:
		"camera":
			# Leave room for both the lens and the hanging paper at phone widths.
			var span: float=shot.reach*.51*get_viewport().get_visible_rect().size.aspect()
			var size:=clampf((span-.12)*.60,.32,1.)
			var pop:=smoothstep(0.,.21,age)*(1.-smoothstep(1.47,1.82,age))
			var feed:=smoothstep(.18,.67,age)
			var at:=Vector3(minf(1.58,span*.68),1.61+.42*pop+.09*sin(age*5.),-.47)
			snapshot_camera.position=shot.foot+at.rotated(Vector3.UP,shot.yaw)
			snapshot_camera.rotation=Vector3(-.26,shot.yaw-.13,.12*sin(4.*age)-.08)
			snapshot_camera.scale=Vector3.ONE*maxf(.01,pop*size)
			print_card.position=Vector3(0,-.323,.30)
			print_card.scale=Vector3(1.,maxf(.01,feed),1.)
			print_card.rotation=Vector3(-.24-.15*sin(age*8.),0,-.09*feed)
		"stamps":
			for i in 3:
				var coin:=stamps[i]
				coin.visible=(shot.marks&(1<<i))==0 and age>.055*i
				if coin.visible:
					coin.position=stamp_at(i)+Vector3.UP*.064*sin(4.*age+i)
					coin.rotation=Vector3(-.22,1.32+.68*sin(age*3.8+i*.44),.12*sin(age*4.))
					coin.scale=Vector3.ONE*maxf(.01,smoothstep(.055*i,.055*i+.16,age))
		"notes":
			for i in 2:
				var note:=notes[i]
				var pulse:=fposmod(age+.25*i,.5)*2.
				var side:=i*2.-1.
				note.position=shot.origin+Vector3(side*(1.13+pulse*.27),.48+1.11*pulse,.07)
				note.rotation=Vector3(-.28,sin(age*1.7)*.44,side*(.35-.48*pulse))
				note.scale=Vector3.ONE*maxf(.01,smoothstep(0.,.22,pulse)*(1.-smoothstep(.75,1.,pulse)))
		"cars":
			var run: Vector3=Stage.ROUTE[12]-shot.foot
			var heading:=run.slide(Vector3.UP).normalized()
			var right:=heading.cross(Vector3.UP)
			for i in 2:
				var car:=cars[i]
				var side:=i*2.-1.
				var t:=maxf(0.,age-i*.108)
				var progress:=t*1.53-.24
				var arc:=4.*t*(1.-t)
				var lane:=1.02+.43*arc+2.*smoothstep(.65,1.15,t)
				car.position=shot.foot+run*progress+right*(lane*side)+Vector3.UP*(.38+arc*1.38)
				car.rotation=Vector3(-.17*side*arc,atan2(-heading.z,heading.x),.48-.87*t)
				car.scale=Vector3.ONE*maxf(.001,.92*smoothstep(0.,.14,t)*(1.-smoothstep(.74,1.09,t)))
				car.visible=t<1.09
		"whale":
			# A wind-up toy breaches in its own lane, well beyond the beam.
			# The arc, body pitch, key and tail are a pure pose for film seeks.
			var t:=clampf(age/BREACH,0.,1.)
			var right:=Vector3(-.923,0,-.385)
			var up:=4.*t*(1.-t)
			var start:=Vector3(7.39,9.83,-10.33)
			whale.position=start+right*lerpf(-5.3,5.3,t)+Vector3.UP*5.3*up
			whale.rotation=Vector3(-.14-.32*sin(PI*t),atan2(-right.z,right.x),atan(2.-4.*t))
			whale.scale=Vector3.ONE*maxf(.005,.96*smoothstep(0.,.21,t)*(1.-smoothstep(.76,1.,t)))
			tail.rotation.z=.48*sin(age*8.3)+.18*(t-.5)
			key.rotation.y=age*4.1
		"ship":
			pennant.visible=shot.get("full",false)
			pennant.rotation.y=.33*sin(time*8.)
			var progress: float=0. if shot.limit<0. else age/(shot.limit-shot.at)
			var point:=flight_path(progress)
			var nose:=flight_path(progress+.003)-point
			ship.position=point+Vector3.UP*(.135*sin(time*2.))
			ship.rotation=Vector3(.065*cos(time*1.5),atan2(-nose.z,nose.x),.04*sin(time))
			propeller.rotation=Vector3(-time*15.,PI*.5,0.)

# A separate, curving lane outside the last six objects. The pilot never
# intersects a physical landing or changes the player's view or velocity.
const LANE:=[Vector3(-4.15,17.66,-14.58),Vector3(-7.02,18.48,-15.21),Vector3(-11.4,19.36,-14.03),
	Vector3(-15.6,20.15,-10.71),Vector3(-15.18,20.94,-3.96),Vector3(-10.28,21.46,3.51),
	Vector3(-6.88,22.17,3.56),Vector3(-3.11,23.05,1.59)]
func flight_path(t: float) -> Vector3:
	var leg:=clampi(floori(t*6.),0,LANE.size()-2)
	return LANE[leg].cubic_interpolate(LANE[leg+1],LANE[maxi(leg-1,0)],LANE[mini(leg+2,LANE.size()-1)],t*6.-leg)
