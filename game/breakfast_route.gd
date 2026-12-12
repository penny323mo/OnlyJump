extends RefCounted

const Props = preload("res://game/props.gd")
const SpringPad = preload("res://game/spring_pad.gd")
const TOASTER := 116
const TOAST := 117
const BUTTER := 118
const SODA := 119
const SWITCH := 120
const SIGN := 121
const LANE := 122
const ROOM := 123
const VAN := 124
const BALLOON := 125
const DRYER := 126
const TOAST_LIFE := 7.
var bodies: Dictionary
var homes: Dictionary = {}
var toast_time := -1.
var sparks := Node3D.new()
var burst_time := -1.
var flip_time := -1.
var roll_time := -1.
var ball := Node3D.new()
var pins := Node3D.new()
var shutter := Node3D.new()
var van_clock := 0.
var lift_time := -1.

func build(art: Props, all: Dictionary, container: Vector3) -> void:
	bodies=all
	var toaster: StaticBody3D=bodies[TOASTER]
	var shell:=art.deck(toaster,Vector3(2.32,1.13,1.75),"de5142",.24)
	art.surface_scan(shell,preload("res://assets/surfaces/render.webp"),1.38,.43,.12)
	art.box(toaster,Vector3.DOWN*.06,Vector3(2.23,.13,1.67),"c4d3ce",.064)
	art.box(toaster,Vector3.DOWN*1.09,Vector3(2.21,.25,1.65),"254153",.11)
	for z: float in [-.36,.36]:
		art.box(toaster,Vector3(0,.014,z),Vector3(1.85,.032,.34),"233248",.016)
		art.box(toaster,Vector3(0,.034,z),Vector3(1.64,.012,.08),"ff982e")
	art.box(toaster,Vector3(1.15,-.58,0),Vector3(.08,.65,.17),"264459")
	art.box(toaster,Vector3(1.24,-.32,0),Vector3(.31,.18,.36),"ffc356")
	art.label(toaster,Vector3(0,-.59,.89),"RISE & SHINE",.22,"fff0c4")
	for id: int in [TOAST,BUTTER]:
		var bread: StaticBody3D=bodies[id]
		art.deck(bread,Vector3(1.66,.22,1.61),"bd5c24",.105)
		var crumb:=art.box(bread,Vector3(0,-.012,0),Vector3(1.48,.055,1.47),"ffcf77")
		art.surface_scan(crumb,preload("res://assets/surfaces/concrete.webp"),.61,.94,.58)
		for x: float in [-.37,.37]:
			art.cone(bread,Vector3(x,-.11,-.57),.22,.485,.485,"bd5c24",20)
			art.cone(bread,Vector3(x,0.,-.57),.03,.39,.39,"ffcf77",20)
		for i in 11:
			var pore:=Vector3(sin(i*8.2)*.61,.019,cos(i*5.)*.57)
			art.cone(bread,pore,.009,.039,.039,"d78f45",8)
		art.box(bread,Vector3(0,.035,0),Vector3(.47,.052,.42),"ffd428" if id==BUTTER else "df4935").rotation.y=.33
		art.batch_static_trim(bread)
	var soda: SpringPad=bodies[SODA]
	build_jet(art,soda,bodies[SWITCH].position,false)
	var button: StaticBody3D=bodies[SWITCH]
	art.deck(button,Vector3(2.55,.43,2.25),"152f43",.14)
	art.box(button,Vector3.DOWN*.26,Vector3(2.61,.09,2.31),"4fdccc")
	art.cone(button,Vector3.ZERO,.042,.89,.89,"e95736")
	art.rim(button,Vector3.UP*.035,.86,.07,"ffdc6b")
	art.label(button,Vector3.UP*.037,"ON",.48,"ffea9e",true)
	build_alley(art)
	build_rescue(art,container)
	for id: int in bodies:
		if id<TOASTER or id>DRYER: continue
		homes[id]=bodies[id].position
		# Keep silhouettes from the approach, and bring in lettering, pins
		# and trim nearer the fork. Range margin prevents repeated toggles.
		for part: GeometryInstance3D in bodies[id].find_children("*","GeometryInstance3D",true,false):
			var trim:=part is Label3D or part.get_aabb().size.length()<2.35
			part.visibility_range_end=16. if trim else 22.
			part.visibility_range_end_margin=1.5
			if trim: part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	reset()

func build_jet(art: Props, body: SpringPad, target: Vector3, dryer: bool) -> void:
	body.destination=target
	body.trigger_radius=.58
	body.add_child(body.plate)
	body.add_child(body.hit)
	body.add_child(body.flex)
	var cap:=CylinderShape3D.new()
	cap.height=.11
	cap.radius=.90
	body.hit.shape=cap
	body.set_depth(0.)
	art.cone(body.plate,Vector3.DOWN*.055,.11,.9,.9,"c4d2c3")
	art.rim(body.plate,Vector3.UP*.014,.88,.056,"ffeda2")
	art.cone(body.plate,Vector3.UP*.008,.032,.53,.53,"124959")
	art.rim(body.plate,Vector3.UP*.031,.58,.065,"ffba30")
	if dryer:
		art.cone(body,Vector3.DOWN*.89,1.31,.74,.91,"ee705d")
		art.cone(body,Vector3.DOWN*1.62,.18,.71,.75,"24384b")
		art.box(body,Vector3(.72,-1.54,0),Vector3(.51,1.82,.46),"ea705a",.19).rotation.z=.25
		art.box(body,Vector3(.98,-1.54,0),Vector3(.13,.37,.24),"5b3446")
		for i in 7:
			var x:=(i-3)*.13
			art.box(body.plate,Vector3(x,.033,0),Vector3(.046,.027,2.*sqrt(.26-x*x)),"9ae3ee")
		art.batch_static_trim(body.plate)
		return
	var tin:=art.cone(body,Vector3.DOWN*1.25,1.86,.975,.975,"16a392")
	art.surface_scan(tin,preload("res://assets/surfaces/render.webp"),1.56,.42,.12)
	art.cone(body,Vector3.DOWN*.26,.25,.965,.84,"d2d8bc")
	for y: float in [-.33,-2.17]:
		art.cone(body,Vector3.UP*y,.17,.975,.975,"f3bf4f")
	art.cone(body,Vector3.DOWN*2.32,.19,.81,.96,"bdcec1")
	for i in 4:
		var axis:=Vector3.BACK.rotated(Vector3.UP,i*PI*.5)
		art.label(body,axis*.99+Vector3.DOWN*1.24,"POP!",.36,"fff1ab").rotation.y=i*PI*.5
	art.rim(body.plate,Vector3.UP*.056,.23,.093,"b4c8bf").scale.x=.68
	body.add_child(sparks)
	for i in 10:
		var p:=Vector3(.47,0,0).rotated(Vector3.UP,TAU*i/10.)
		art.cone(sparks,p+Vector3.UP*(i%3)*.16,.29,.042,.014,"a1ffed",7)
	art.batch_static_trim(sparks)
	art.batch_static_trim(body)

func set_live(body: StaticBody3D, live: bool) -> void:
	body.visible=live
	body.collision_layer=1 if live else 0

func reset() -> void:
	van_clock=0.
	lift_time=-1.
	bodies[VAN].position=homes[VAN]
	bodies[BALLOON].position=homes[BALLOON]
	flip_time=-1.
	roll_time=-1.
	bodies[SIGN].rotation.x=PI*.5
	bodies[SIGN].collision_layer=0
	bodies[ROOM].collision_layer=0
	set_alley_pose()
	toast_time=-1.
	for id: int in [TOAST,BUTTER]:
		var slice: StaticBody3D=bodies[id]
		slice.position=homes[id]
		slice.rotation=Vector3.ZERO
		set_live(slice,false)
	burst_time=-1.
	sparks.hide()

func land(id: int) -> void:
	if id==BALLOON and lift_time<0.: lift_time=0.
	if id==TOASTER and toast_time<0.: toast_time=0.
	if id==SWITCH and flip_time<0.: flip_time=0.
	if id==SODA and bodies[id].loading: burst_time=0.

func advance(delta: float, occupied: int, foot: Vector3) -> void:
	van_clock=fposmod(van_clock+delta,8.)
	var drive:=smoothstep(.44,3.4,van_clock)-smoothstep(4.68,7.62,van_clock)
	bodies[VAN].position.x=homes[VAN].x+4.84*drive
	if lift_time>=0.:
		lift_time+=delta
		var rise:=smoothstep(.12,1.58,lift_time)-smoothstep(4.3,5.77,lift_time)
		bodies[BALLOON].position.y=homes[BALLOON].y+1.86*rise
		if lift_time>=5.8: lift_time=-1.
	if flip_time>=0. and flip_time<.6:
		flip_time+=delta
		bodies[SIGN].rotation.x=PI*.5*(1.-smoothstep(0.,.6,flip_time))
		if flip_time>=.6: bodies[SIGN].collision_layer=1
	if occupied==LANE and roll_time<0. and flip_time>=.6:
		var distance: Vector3=ball.global_position-foot
		if distance.slide(Vector3.UP).length()<.61: roll_time=0.
	if roll_time>=0. and roll_time<1.25:
		roll_time+=delta
		set_alley_pose()
		if roll_time>=1.2: bodies[ROOM].collision_layer=1
	if burst_time>=0.:
		burst_time+=delta
		sparks.visible=burst_time>.12 and burst_time<.67
		sparks.position.y=maxf(0.,burst_time-.12)*3.
		if burst_time>.68: burst_time=-1.
	if toast_time<0.: return
	toast_time+=delta
	for id: int in [TOAST,BUTTER]:
		var slice: StaticBody3D=bodies[id]
		var t:=toast_time-(id-TOAST)*.13
		var target: Vector3=homes[id]
		if t<.61:
			var u:=clampf(t/.61,0.,1.)
			slice.visible=t>=0.
			slice.position=(bodies[TOASTER].position+Vector3(.72,0,(id-TOAST)*.72-.36)).lerp(target,u)+Vector3.UP*(6.*u*(1.-u))
			slice.rotation.z=(1.-u)*1.48
		elif t<TOAST_LIFE:
			set_live(slice,true)
			slice.position=target
			slice.rotation.z=.055*sin(t*25.) if t>TOAST_LIFE-1. else 0.
		else:
			slice.collision_layer=0
			slice.rotation.z=(t-TOAST_LIFE)*5.
			slice.position.y=target.y-8.*(t-TOAST_LIFE)**2
	if toast_time>TOAST_LIFE+.85:
		for id: int in [TOAST,BUTTER]:
			set_live(bodies[id],false)
			bodies[id].position=homes[id]
		toast_time=-1.

func hint(id: int) -> String:
	if id in [TOASTER,TOAST,BUTTER]:
		if toast_time<0.: return "跳起再踩多士爐出爐"
		if toast_time<.75: return "等多士放平再跳"
		if id==BUTTER: return "踩中汽水拉環，噴上開關"
		return "多士餘 %.1f 秒 · 跳去%s" % [maxf(0.,TOAST_LIFE-toast_time),"果醬" if id==TOASTER else "牛油"]
	if id==VAN: return "貨車靠近氣球先起跳"
	if id==BALLOON:
		if lift_time<0.: return "再跳一下，抓實吊環"
		return "升到高位先跳" if lift_time<1.58 else "跳落風筒金圈 · 餘 %.1f 秒" % maxf(0.,4.3-lift_time)
	if id==DRYER: return "踩中出風口，吹返貨櫃"
	if id==SWITCH: return "招牌放平就可以跳" if flip_time<.6 else "過霓虹招牌，去保齡球道"
	if id==SIGN: return "行近藍球，撞開放映室"
	if id==LANE:
		if flip_time<.6: return "先踩霓虹開關通電"
		if roll_time<0.: return "行向藍色保齡球開門"
		return "全中！跳入金鴨放映室" if roll_time>=1.2 else "等閘門升起"
	if id==ROOM: return "搵到金鴨！跳返吊臂鋼樑"
	if id==SODA: return "跳落金圈，氣泡送你上開關"
	return ""

func orb(art: Props, parent: Node3D, at: Vector3, radius: float, tint: String) -> MeshInstance3D:
	var mesh:=SphereMesh.new()
	mesh.radius=radius
	mesh.height=radius*2.
	mesh.radial_segments=16
	mesh.rings=8
	return art.piece(parent,mesh,at,tint)

func build_alley(art: Props) -> void:
	var sign_body: StaticBody3D=bodies[SIGN]
	art.deck(sign_body,Vector3(2.74,.18,1.83),"1b2443")
	for y: float in [.014,-.195]:
		for z: float in [-.82,.82]:
			art.box(sign_body,Vector3(0,y,z),Vector3(2.63,.048,.055),"f181ae")
		for x: float in [-1.28,1.28]:
			art.box(sign_body,Vector3(x,y,0),Vector3(.055,.048,1.63),"78f2dc")
	art.label(sign_body,Vector3.UP*.036,"BOWL",.58,"ffda70",true).rotation.y=PI
	art.label(sign_body,Vector3.DOWN*.207,"BOWL",.58,"ffda70").rotation=Vector3(PI*.5,PI,0.)
	var lane: StaticBody3D=bodies[LANE]
	var room: StaticBody3D=bodies[ROOM]
	var lane_axis:=lane.position.direction_to(room.position).slide(Vector3.UP).normalized()
	lane.rotation.y=atan2(lane_axis.x,lane_axis.z)
	art.deck(lane,Vector3(2.36,.33,3.02),"d78e47")
	for i in 9:
		art.box(lane,Vector3((i-4)*.224,0,0),Vector3(.217,.023,2.98),"c68a51" if i%2==0 else "f1bc6b")
	for row: int in [-1,1]:
		for i in 5:
			art.cone(lane,Vector3((i-2)*.31,.015,row*.68-.11*abs(i-2)),.012,.044,.044,"774737",8)
	for x: float in [-1.09,1.09]:
		art.box(lane,Vector3(x,.012,0),Vector3(.16,.061,3.05),"343960")
	lane.add_child(ball)
	orb(art,ball,Vector3.ZERO,.29,"1364ab")
	for hole: Vector3 in [Vector3(-.08,.23,-.15),Vector3(.07,.23,-.15),Vector3(.0,.15,-.24)]:
		orb(art,ball,hole,.042,"122748")
	room.rotation.y=lane.rotation.y
	var floorboards:=art.deck(room,Vector3(2.71,.25,2.47),"704840")
	art.surface_scan(floorboards,preload("res://assets/surfaces/walnut.webp"),1.7,.67,.31)
	room.add_child(shutter)
	room.add_child(pins)
	for i in 5:
		art.box(shutter,Vector3(0,i*.36,0),Vector3(2.68,.36,.11),"36717a" if i%2==0 else "315863")
	for x: float in [-.32,0.,.32]:
		art.cone(pins,Vector3(x,.23,0),.46,.136,.072,"fff3d9")
		art.cone(pins,Vector3(x,.45,0),.09,.084,.084,"d34238")
		orb(art,pins,Vector3(x,.57,0),.102,"ffecdc")
	for x: float in [-1.31,1.31]:
		art.box(room,Vector3(x,1.,-1.18),Vector3(.095,2.08,.095),"ffac54")
	art.box(room,Vector3(0,1.12,1.17),Vector3(2.67,2.24,.12),"1d3453")
	art.box(room,Vector3(0,1.21,1.09),Vector3(2.43,1.73,.05),"854672")
	for i in 10:
		orb(art,room,Vector3((i-4.5)*.25,2.16,1.08),.052,"ffda87")
	orb(art,room,Vector3(0.,1.02,.81),.49,"fcb738").scale=Vector3(1.4,.74,.55)
	orb(art,room,Vector3(.37,1.43,.80),.31,"ffda49")
	orb(art,room,Vector3(.47,1.51,.522),.052,"152938")
	art.box(room,Vector3(.67,1.38,.71),Vector3(.34,.11,.29),"f57929")
	art.batch_static_trim(room)
	art.batch_static_trim(sign_body)
	art.batch_static_trim(lane)

func set_alley_pose() -> void:
	var t:=clampf(roll_time,0.,1.25)
	var distance:=minf(t/.69,1.)*1.94
	ball.position=Vector3(0,.31+.18*sin(distance*PI/1.94),.84+distance)
	ball.rotation.x=distance/.29
	ball.visible=t<.88
	var impact:=smoothstep(.63,.93,t)
	pins.position=Vector3(0.,.08+.3*sin(impact*PI),-1.15+.45*impact)
	pins.rotation.x=impact*1.55
	pins.visible=t<.95
	shutter.position=Vector3(0,.18+2.*smoothstep(.67,1.2,t),-1.03)
	shutter.visible=t<1.2

func build_rescue(art: Props, container: Vector3) -> void:
	var van: AnimatableBody3D=bodies[VAN]
	var trailer:=art.deck(van,Vector3(3.05,1.51,1.84),"eee2b6",.12)
	art.surface_scan(trailer,preload("res://assets/surfaces/render.webp"),2.15,.65,.18)
	art.box(van,Vector3.DOWN*1.4,Vector3(3.09,.31,1.87),"176c86")
	art.box(van,Vector3(1.97,-.98,0),Vector3(1.,1.23,1.74),"46a69e",.18)
	art.box(van,Vector3(2.18,-.79,0),Vector3(.67,.48,1.78),"263854",.075)
	art.box(van,Vector3(.43,-1.55,0),Vector3(4.24,.29,1.76),"283446")
	for side: float in [-1.,1.]:
		art.label(van,Vector3(0,-.69,.934*side),"MILK  07",.41,"235472").rotation.y=0. if side>0. else PI
		for x: float in [-.97,1.78]:
			var hub:=Vector3(x,-1.59,.83*side)
			art.cone(van,hub,.31,.43,.43,"273744").rotation.x=PI*.5
			art.cone(van,hub,.34,.20,.20,"f2c77f").rotation.x=PI*.5
		art.box(van,Vector3(2.46,-1.26,side*.57),Vector3(.09,.22,.28),"ffce56")
	art.label(van,Vector3.UP*.017,"MILK",.48,"136d85",true)
	for z: float in [-.78,.78]:
		art.box(van,Vector3(0,.003,z),Vector3(2.98,.02,.13),"50b2ad")
	art.batch_static_trim(van)
	var ring: AnimatableBody3D=bodies[BALLOON]
	art.deck(ring,Vector3(1.51,.14,1.35),"bb6242")
	art.rim(ring,Vector3.UP*.012,.66,.068,"feb945")
	for z: float in [-.55,.55]:
		art.tube(ring,Vector3(.65,0,z),Vector3(1.03,1.8,0),.024,"e3bb7b")
	orb(art,ring,Vector3(1.03,2.61,0),.78,"f24547").scale.y=1.16
	orb(art,ring,Vector3(.74,2.95,.62),.105,"ffdab5")
	art.cone(ring,Vector3(1.03,1.77,0),.21,.16,.044,"ffc546")
	art.rim(ring,Vector3(1.03,2.61,0),.81,.067,"ffcc48")
	build_jet(art,bodies[DRYER],container,true)
