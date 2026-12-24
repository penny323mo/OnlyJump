extends RefCounted

const Arcade = preload("res://game/breakfast_route.gd")
var arcade := Arcade.new()
const Props = preload("res://game/props.gd")
const SpringPad = preload("res://game/spring_pad.gd")
const PendulumClock = preload("res://game/pendulum_clock.gd")
const SpiritLevel = preload("res://game/spirit_level.gd")
const LaundryLift = preload("res://game/laundry_lift.gd")
const TapeMeasure = preload("res://game/tape_measure.gd")
const ToyTrack = preload("res://game/toy_track.gd")
const RooftopFan = preload("res://game/rooftop_fan.gd")
const CollapsingProp = preload("res://game/collapsing_prop.gd")
const BED := 100
const DRAWER := 101
const POLE := 102
const LIFT := 103
const BOARD := 104
const SHEET := 105
const COIL := 106
const FAN := 107
const AWNING := 108
const PENDULUM := 109
const CLOCK_CASE := 110
const LEVEL := 111
const TAPE := 112
const TRACK := 113
const CARGO_NET := 114
const CARGO_PALLET := 115
const DISC := 127
const CONSOLE := 128
const GameDisc = preload("res://game/game_disc.gd")
var disc: GameDisc
# Each branch lists its position, equivalent main-route stage and next stop.
const STOPS := {
	DISC: ["霓虹遊戲光碟",Vector3(2.95,1.32,-5.68),2,6],
	CONSOLE: ["白翼遊戲機",Vector3(5.16,2.86,-5.90),2,DISC],
	Arcade.VAN: ["牛奶貨車",Vector3(5.5,8.12,-29.82),11,Arcade.BALLOON],
	Arcade.BALLOON: ["氣球吊環",Vector3(12.57,8.83,-28.35),12,Arcade.DRYER],
	Arcade.DRYER: ["巨型風筒",Vector3(12.38,11.05,-24.54),13,14],
	Arcade.TOASTER: ["雙槽多士爐",Vector3(3.62,10.55,-25.77),12,Arcade.TOAST],
	Arcade.TOAST: ["果醬多士",Vector3(5.55,11.06,-28.67),12,Arcade.BUTTER],
	Arcade.BUTTER: ["牛油多士",Vector3(8.08,11.55,-28.98),13,Arcade.SODA],
	Arcade.SODA: ["薄荷汽水",Vector3(10.62,11.86,-26.78),13,Arcade.SWITCH],
	Arcade.SWITCH: ["霓虹開關",Vector3(14.89,12.46,-25.28),14,Arcade.SIGN],
	Arcade.SIGN: ["翻轉霓虹招牌",Vector3(16.27,12.82,-22.63),14,Arcade.LANE],
	Arcade.LANE: ["迷你保齡球道",Vector3(16.17,13.23,-19.46),15,Arcade.ROOM],
	Arcade.ROOM: ["金鴨放映室",Vector3(13.34,13.37,-16.91),15,16],
	CARGO_NET: ["吊貨網",Vector3(9.92,11.34,-15.30),14,15],
	CARGO_PALLET: ["吊貨棧板",Vector3(8.26,11.30,-18.08),13,14],
	TRACK: ["玩具飛車滑道",Vector3(6.05,8.95,-25.30),10,11],
	TAPE: ["發條捲尺",Vector3(.04,5.49,-7.80),7,9],
	FAN: ["天台大風扇",Vector3(-.75,7.32,-21.55),9,10],
	BED: ["迷你彈床",Vector3(-4.14,.67,-2.98),1,3],
	DRAWER: ["鬆脫抽屜",Vector3(-2.44,3.78,-8.77),5,6],
	AWNING: ["士多布篷",Vector3(-3.34,1.03,-9.64),1,2],
	PENDULUM: ["掛鐘銅擺",Vector3(4.45,11.72,-17.50),14,16],
	CLOCK_CASE: ["舊掛鐘頂",Vector3(4.45,16.17,-18.37),17,18],
	LEVEL: ["翹翹水平尺",Vector3(.70,9.31,-19.66),11,13],
	POLE: ["斜晾衫桿",Vector3(-2.16,16.87,-13.24),19,21],
	LIFT: ["走索吊籃",Vector3(-.35,17.05,-7.42),20,22],
	BOARD: ["裂紋木板",Vector3(-6.94,19.32,-6.78),22,24],
	SHEET: ["接人被單",Vector3(-6.94,17.32,-7.04),20,21],
	COIL: ["斜頭彈簧",Vector3(-4.35,18.02,-5.58),21,23],
}
const FORKS := {0:BED,1:DISC,4:DRAWER,6:TAPE,8:FAN,10:LEVEL,12:Arcade.TOASTER,13:PENDULUM,18:POLE,19:LIFT,20:COIL,21:BOARD,CARGO_NET:CARGO_PALLET}
# Name the move before a turn. The live timing still comes from approach_hint.
const PREVIEWS := {
	BED:"踩彈床",DISC:"搭碟",DRAWER:"抽屜會跌",TAPE:"拉捲尺",FAN:"轉扇",
	LEVEL:"壓尺",Arcade.TOASTER:"彈多士",PENDULUM:"搭擺鐘",POLE:"走窄桿",
	LIFT:"搭吊籃",COIL:"踩彈簧",BOARD:"木板會跌",CARGO_PALLET:"繞棧板",
}
const RESCUES := [CARGO_NET,TRACK,SHEET,AWNING,Arcade.VAN]
const APPROACH_HINTS := {
	DISC: "踩入金圈起飛 · 停定跳去%s",
	Arcade.TOASTER: "踩爐彈出兩塊多士 · 跳去%s",
	CARGO_PALLET: "繞低一層 · 經窄木棧板返%s",
	BED: "跳過兩站 · 踩中細金圈，彈上%s",
	TAPE: "跳過兩站 · 踩銀色尺頭，見紅段跳去%s",
	FAN: "扇葉會轉 · 雙箭嘴亮起就助跑跳去%s",
	LEVEL: "跳過兩站 · 壓低近端，跑到紅刻度跳去%s",
	PENDULUM: "跳過兩站 · 低位上銅擺，擺高跳去%s",
	POLE: "窄桿捷徑 · 沿斜桿行到高端跳去%s",
	LIFT: "搭吊籃過街 · 等近站踏板放平，對岸跳去%s",
	COIL: "跳過兩站 · 跳落斜面金圈，彈上%s",
}
const LIFT_END := Vector3(-8.20,18.20,-4.83)
const DROP_AFTER := {DRAWER:1.6,BOARD:1.15}
var bodies := {}
var springs: Array[SpringPad] = []
var pendulum: PendulumClock
var level: SpiritLevel
var lift: LaundryLift
var tape: TapeMeasure
var timers := {}
var clock := 0.0
var fan: RooftopFan

func approach_hint(id: int, exit_name: String) -> String:
	if id==DISC and disc.time>=0.:return "等光碟返位 · 搭去%s" % exit_name
	if DROP_AFTER.has(id):
		if bodies[id].collision_layer==0:
			return "等%s返位 · 再去%s" % [STOPS[id][0],exit_name]
		var warning:="%s 秒後跌落" % str(DROP_AFTER[id])
		if timers.has(id):
			warning="餘 %.2f 秒" % maxf(0.,DROP_AFTER[id]-timers[id])
		var below:=" · 下方有被單" if id==BOARD else ""
		return "%s · 跳去%s%s" % [warning,exit_name,below]
	if id==LIFT and lift.position.is_equal_approx(lift.entry) and is_zero_approx(lift.plate.rotation.x):
		return "踏板已放平 · 搭到對面跳去%s" % exit_name
	return APPROACH_HINTS[id] % exit_name

func build(art: Props, main: Array) -> void:
	for id: int in STOPS:
		var b: StaticBody3D
		if id==DISC:
			disc=GameDisc.new()
			b=disc
		elif id in [Arcade.VAN,Arcade.BALLOON]:
			b=AnimatableBody3D.new()
		elif id in [BED,COIL,Arcade.SODA,Arcade.DRYER]:
			b=SpringPad.new()
		elif id in DROP_AFTER:
			b=CollapsingProp.new()
		elif id==TRACK:
			b=ToyTrack.new()
		elif id==TAPE:
			tape=TapeMeasure.new()
			b=tape
		elif id==PENDULUM:
			pendulum=PendulumClock.new()
			b=pendulum
		elif id==LEVEL:
			level=SpiritLevel.new()
			b=level
		elif id==LIFT:
			lift=LaundryLift.new()
			b=lift
		elif id==FAN:
			fan=RooftopFan.new()
			b=fan
		else:
			b=StaticBody3D.new()
		if id in [Arcade.SODA,Arcade.DRYER]: springs.append(b as SpringPad)
		if b is AnimatableBody3D:
			b.sync_to_physics=false
			b.set_meta("mobile_surface",true)
		bodies[id]=b
		b.set_meta("ledge",id)
		art.add_child(b)
		b.position=STOPS[id][1]
		match id:
			DISC: disc.build(art)
			CONSOLE: GameDisc.console(art,b)
			CARGO_NET:
				build_cargo_net(art,b)
			CARGO_PALLET:
				art.deck(b,Vector3(1.32,.15,1.55),"a47b52",.035)
				for x: float in [-.47,-.23,0.,.23,.47]:
					art.box(b,Vector3(x,-.006,0),Vector3(.205,.028,1.53),"c39b67",.012)
				for z: float in [-.62,.62]:
					art.box(b,Vector3(0,-.18,z),Vector3(1.28,.13,.18),"805e45")
				art.batch_static_trim(b)
			TRACK:
				(b as ToyTrack).build(art)
			TAPE:
				tape.build(art,main[STOPS[id][3]])
			LEVEL:
				level.build(art)
			BED,COIL:
				var spring:=b as SpringPad
				spring.build(art,main[STOPS[id][3]],id==BED)
				springs.append(spring)
			AWNING:
				build_awning(art,b)
			FAN:
				fan.build(art,main[STOPS[id][3]])
			POLE:
				var axis := Vector3(-1,.21,.24).normalized()
				var collar := art.cone(b,Vector3.DOWN*.26,5.40,.27,.27,"4b939b",24)
				collar.quaternion=Quaternion(Vector3.UP,axis)
				var hit := CollisionShape3D.new()
				var shape := CylinderShape3D.new()
				shape.radius=.27
				shape.height=5.40
				hit.shape=shape
				b.add_child(hit)
				hit.transform=collar.transform
				for offset: float in [-2.45,-.30,1.95]:
					var band:=art.cone(b,collar.position+axis*offset,.13,.285,.285,"e1b34e",24)
					band.quaternion=collar.quaternion
			DRAWER,BOARD:
				(b as CollapsingProp).build(art,id==DRAWER)
			LIFT:
				lift.build(art,LIFT_END)
			SHEET:
				var sheet:=art.deck(b,Vector3(2.64,.085,2.72),"347ba0")
				art.surface_scan(sheet,preload("res://assets/surfaces/linen.webp"),1.22,.97,.47)
				sheet.material_override.set_shader_parameter("gingham",true)
				for side: float in [-1,1]:
					art.box(b,Vector3(side*1.19,.003,0),Vector3(.085,.012,2.71),"e5d8bd")
	(bodies[BOARD] as CollapsingProp).catch_surface=bodies[SHEET]
	pendulum.build(art,bodies[CLOCK_CASE])
	arcade.build(art,bodies,main[14])

func build_cargo_net(art: Props, body: StaticBody3D) -> void:
	const WIDTH := 3.16
	const LENGTH := 2.84
	body.rotation.x=deg_to_rad(29.)
	var shape := BoxShape3D.new()
	shape.size=Vector3(WIDTH,.07,LENGTH)
	var floor_shape := CollisionShape3D.new()
	floor_shape.shape=shape
	floor_shape.position.y=-.035
	body.add_child(floor_shape)
	# The load-bearing net is one continuous slope with small woven openings.
	for i in 15:
		var x := lerpf(-WIDTH*.5,WIDTH*.5,float(i)/14.)
		art.tube(body,Vector3(x,-.024,-LENGTH*.5),Vector3(x,-.024,LENGTH*.5),.022,"4d7164")
	for i in 11:
		var z := lerpf(-LENGTH*.5,LENGTH*.5,float(i)/10.)
		art.tube(body,Vector3(-WIDTH*.5,-.024,z),Vector3(WIDTH*.5,-.024,z),.026,"4d7164")
	for x: float in [-WIDTH*.5,WIDTH*.5]:
		art.tube(body,Vector3(x,0.,-LENGTH*.5),Vector3(x,0.,LENGTH*.5),.047,"d6a450")
		for z: float in [-LENGTH*.5,LENGTH*.5]:
			var corner := Vector3(x,0.,z)
			var anchor := Vector3(9.92+x*.87,12.60,-14.90)
			art.tube(body,corner,body.to_local(anchor),.024,"ad884c")
	for z: float in [-LENGTH*.5,LENGTH*.5]:
		art.tube(body,Vector3(-WIDTH*.5,0.,z),Vector3(WIDTH*.5,0.,z),.047,"d6a450")
	art.batch_static_trim(body)

func build_awning(art: Props, body: StaticBody3D) -> void:
	const WIDTH := 2.98
	const DEPTH := 2.34
	const PANELS := 7
	const STEPS := 8
	body.rotation.x=deg_to_rad(12)
	var hit:=CollisionShape3D.new()
	var surface:=BoxShape3D.new()
	surface.size=Vector3(WIDTH,.06,DEPTH)
	hit.shape=surface
	hit.position.y=-surface.size.y*.5
	body.add_child(hit)
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://game/parasol_canvas.gdshader")
	fabric.set_shader_parameter("linen",preload("res://assets/surfaces/linen.webp"))
	fabric.set_shader_parameter("awning",true)
	cloth.set_material(fabric)
	# Keep the upper face flat and curve only the valance below the lip.
	for i in PANELS:
		var left:=Vector3(WIDTH*(float(i)/PANELS-.5),0,DEPTH*.5)
		var right:=left+Vector3.RIGHT*(WIDTH/PANELS)
		var back:=Vector3.FORWARD*DEPTH
		cloth.set_color(Color("d84332" if i%2==0 else "fff1cb").srgb_to_linear())
		cloth.set_normal(Vector3.UP)
		for p: Vector3 in [left,left+back,right,right,left+back,right+back]:
			cloth.set_uv(Vector2(1. if p.x>left.x else 0.,0.))
			cloth.add_vertex(p)
		cloth.set_normal(Vector3.BACK)
		for j in STEPS:
			for corner: int in [0,1,2,1,3,2]:
				var t:=float(j+(corner&1))/STEPS
				var drop:=.098+.142*sin(PI*t)
				cloth.set_uv(Vector2(t,drop if corner<2 else 0.))
				cloth.add_vertex(left.lerp(right,t)+Vector3.DOWN*(drop if corner>=2 else 0.))
	var skin:=MeshInstance3D.new()
	skin.name="ScallopedCanvas"
	skin.mesh=cloth.commit()
	body.add_child(skin)
	art.tube(body,Vector3(-WIDTH*.52,-.06,-DEPTH*.5),Vector3(WIDTH*.52,-.06,-DEPTH*.5),.065,"477777")
	for x: float in [-WIDTH*.45,WIDTH*.45]:
		var hinge:=Vector3(x,-.42,-DEPTH*.5)
		art.tube(body,hinge,Vector3(x,-.055,DEPTH*.47),.034,"477777")
		art.tube(body,hinge,Vector3(x,-.055,-DEPTH*.5),.034,"477777")

func target(id: int) -> Vector3:
	var body: StaticBody3D=bodies[id]
	if id==LEVEL: return level.to_global(SpiritLevel.ENTRY)
	if id==FAN:
		var from_disc:=Vector3(2.84,0,3.68).normalized()
		var best_tip:=Vector3.ZERO
		var closest:=-2.
		for wing in RooftopFan.WINGS:
			var tip:=Vector3.RIGHT.rotated(Vector3.UP,body.rotation.y+wing*TAU/RooftopFan.WINGS)
			if tip.dot(from_disc)>closest:
				closest=tip.dot(from_disc)
				best_tip=tip
		return body.position+best_tip*1.35
	if id==POLE: return body.position+Vector3(1.92,-.40,-.46)
	return body.position

func reset() -> void:
	disc.reset()
	arcade.reset()
	tape.reset()
	pendulum.reset()
	level.reset()
	for spring in springs: spring.reset()
	clock=0
	fan.set_angle(0.)
	timers.clear()
	for id: int in DROP_AFTER:
		(bodies[id] as CollapsingProp).reset()
	lift.advance(0.)

func land(id: int) -> void:
	arcade.land(id)
	if DROP_AFTER.has(id) and not timers.has(id): timers[id]=0.

func advance(delta: float, occupied: int, foot: Vector3) -> void:
	disc.advance(delta,occupied==DISC,foot)
	arcade.advance(delta,occupied,foot)
	tape.advance(delta,occupied==TAPE,foot)
	pendulum.advance(delta)
	level.advance(delta,occupied==LEVEL,foot)
	for spring in springs: spring.advance(delta)
	fan.set_angle(fan.angle+delta*RooftopFan.TURN_SPEED)
	clock=fmod(clock+delta,LaundryLift.PERIOD)
	lift.advance(clock)
	for id: int in timers.keys():
		var t: float=timers[id]+delta
		var body: CollapsingProp=bodies[id]
		var limit: float=DROP_AFTER[id]
		if t<limit+4.:
			body.advance(t,limit)
			timers[id]=t
		else:
			body.reset()
			timers.erase(id)
