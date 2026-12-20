extends "res://game/painted_trim.gd"

# One static surface per prop. Small printed marks use plain quads on a
# shallow box. Reserve round edges for large fittings seen in silhouette.
const BRASS:="eaae4a"
const SEA:="16626a"
const CREAM:="fff1c9"
const INK:="172e3c"
const RED:="ca4b29"
var tile:=BoxMesh.new()

func _init(art: Node) -> void:
	super(art)
	drum.radial_segments=12 # Fasteners occupy just a few pixels on a phone.

func plate(p: Vector3, size: Vector3, ink: String, axes:=Basis.IDENTITY) -> void:
	add(tile,p,axes*Basis.from_scale(size),ink,0.)

func seam(body: Node3D) -> void:
	# Corded piping, tacks and a small woven maker's tag on the front.
	for side: float in [-1.,1.]:
		rod(Vector3(-1.427,-.26,side*1.158),Vector3(1.427,-.26,side*1.158),.022,"8ed6aa")
		rod(Vector3(side*1.556,-.26,-1.035),Vector3(side*1.556,-.26,1.035),.022,"8ed6aa")
		for i in 9:
			rod(Vector3((i-4)*.31,-.354,1.118*side),Vector3((i-4)*.31,-.354,1.141*side),.025,BRASS)
	plate(Vector3(.946,-.293,1.177),Vector3(.323,.228,.023),CREAM)
	for i in 3:
		plate(Vector3(.846+i*.064,-.296,1.191),Vector3(.039,.191,.009),[SEA,RED,BRASS][i])
	attach(body,"Seam")

func drum_face(body: Node3D) -> void:
	# Radial joinery and the winding spindle face the approaching runner.
	var axle:=Vector3(1.32,-1.08,0.)
	var down:=Basis(Vector3.BACK,-PI*.5)
	var collar:=TorusMesh.new()
	collar.rings=24
	collar.ring_segments=5
	collar.inner_radius=.354
	collar.outer_radius=.447
	add(collar,axle,down,INK,0.)
	collar.inner_radius=1.075
	collar.outer_radius=1.131
	add(collar,axle,down,"79482e",0.)
	rod(axle+Vector3.RIGHT*.031,axle+Vector3.RIGHT*.077,.172,INK)
	rod(axle+Vector3.RIGHT*.076,axle+Vector3.RIGHT*.089,.095,"040f1b")
	for i in 8:
		var spin:=Basis(Vector3.RIGHT,i*PI*.25)
		plate(axle+spin*Vector3(0,.758,0),Vector3(.015,.633,.028),"945e3c",spin)
		var stud:=axle+spin*Vector3(.006,.916,.251)
		rod(stud,stud+Vector3.RIGHT*.041,.064,"5a5046")
		plate(stud+Vector3.RIGHT*.044,Vector3(.009,.054,.076),"adada0",spin)
	var slip:=axle+Vector3(.009,.637,-.184)
	var twist:=Basis(Vector3.RIGHT,.23)
	plate(slip,Vector3(.029,.245,.479),CREAM,twist)
	for i in 6:
		plate(slip+twist*Vector3(.017,0,(i-2.5)*.053),Vector3(.008,.145,.021),INK,twist)
	attach(body,"Drum")

func beam_splice(body: Node3D) -> void:
	for s: float in [-1.,1.]:
		plate(Vector3(0,-.175,s*.312),Vector3(4.27,.076,.047),"813d32")
		plate(Vector3(0,-.531,s*.106),Vector3(1.105,.595,.061),"894734")
		for x: float in [-1.,1.]:
			plate(Vector3(1.317*x,-.533,.186*s),Vector3(.116,.75,.233),"a7462a")
			for h: float in [-.358,-.689]:
				var stud:=Vector3(x*.39,h,.141*s)
				rod(stud,stud+Vector3.BACK*.043*s,.059,"475561")
		# Two channels beneath the top flange, not new walkable rails.
		plate(Vector3(0,-.819,s*.114),Vector3(.57,.048,.07),BRASS)
	attach(body,"Splice")

func paper_tube(body: Node3D) -> void:
	# Match both printed panels to the slope of the triangular carton.
	var slope:=atan(props.PARCEL_DEPTH/props.PARCEL_SPAN)
	var tape: float=(props.PARCEL_SPAN-props.PARCEL_EDGE)/cos(slope)
	for s: float in [-1.,1.]:
		var axes:=Basis(Vector3.RIGHT,s*slope)
		var front:=Vector3(0,-props.PARCEL_DEPTH*.5,s*props.PARCEL_SPAN*.5)
		# Dark tape overhangs the cardboard. Keep the airmail stripes above it.
		var edge:=front+axes*Vector3(0,.002,s*(front.length()-tape*.5))
		plate(edge,Vector3(3.40,.010,tape+.002),"88462d",axes)
		for end: float in [-1.,1.]:
			plate(front+Vector3(1.423*end,0,0),Vector3(.190,.023,1.327),"f7deaf",axes)
			for i in 7:
				var offset:=Vector3(1.423*end,.016,(i-3)*.185)
				plate(front+axes*offset,Vector3(.177,.008,.096),RED if i%2==0 else SEA,axes*Basis(Vector3.UP,-.36))
		plate(front+axes*Vector3(0,.009,-s*.601),Vector3(2.61,.019,.067),"95643e",axes)
		# The entering face carries the waybill, the reverse keeps its AIR MAIL mark.
		if s<0:
			var label:=front+axes*Vector3(-.433,.011,.057)
			plate(label,Vector3(1.042,.026,.642),CREAM,axes)
			plate(label+axes*Vector3(.315,.018,-.113),Vector3(.248,.011,.273),SEA,axes)
			for i in 3:
				plate(label+axes*Vector3(-.173,.018,-.19+.093*i),Vector3(.51-.084*i,.011,.038),INK,axes)
			for i in 16:
				plate(label+axes*Vector3(-.399+.046*i,.018,.167),Vector3(.012+.008*(i%3),.011,.144),INK,axes)
		# Flaps and crease lines on the end face.
		var tip:=Vector3(1.706*s,-.445,0)
		for side: float in [-1.,1.]:
			plate(tip+Vector3(0,-.093,side*.454),Vector3(.015,.033,.942),"9e6541",Basis(Vector3.RIGHT,side*.26))
		plate(tip+Vector3(.007*s,0.,0.),Vector3(.023,.251,.237),RED)
	attach(body,"AirMail")

func sorting_desk(body: Node3D) -> void:
	# Approaching from the pier, the back of the desk is a bank of
	# pigeonholes. The original public LOST & FOUND sign stays on the front.
	plate(Vector3(0,-.348,0),Vector3(3.395,.116,2.277),"613f31")
	plate(Vector3(0,-1.488,0),Vector3(3.351,.142,2.265),"1a3a46")
	for x: float in [-1.031,0.,1.031]:
		for y: float in [-.66,-1.15]:
			var p:=Vector3(x,y,-1.096)
			plate(p,Vector3(.967,.436,.057),INK)
			plate(p+Vector3.FORWARD*.032,Vector3(.913,.381,.063),"387b79")
			plate(p+Vector3(0,.048,-.081),Vector3(.411,.142,.036),BRASS)
			plate(p+Vector3(0,.048,-.102),Vector3(.326,.091,.014),CREAM)
			plate(p+Vector3(0,-.101,-.105),Vector3(.244,.047,.105),BRASS)
	for s: float in [-1.,1.]:
		for z: float in [-1.,1.]:
			plate(Vector3(s*1.607,-.923,z*1.065),Vector3(.133,1.052,.109),BRASS)
		var p:=Vector3(s*1.651,-.794,0)
		plate(p,Vector3(.058,.689,1.509),"18454f")
		plate(p+Vector3(.05*s,0,0),Vector3(.045,.524,1.322),"447f79")
		plate(p+Vector3(.09*s,.05,0),Vector3(.067,.192,.789),INK)
		plate(p+Vector3(.131*s,.128,0),Vector3(.116,.078,.843),BRASS)
		plate(p+Vector3(.124*s,-.076,.091),Vector3(.069,.232,.443),CREAM,Basis(Vector3.RIGHT,.09))
	# A service pad and triplicate luggage slip at the outside corner.
	var slip:=Vector3(-1.215,.012,.603)
	plate(slip,Vector3(.71,.027,.702),INK)
	plate(slip+Vector3.UP*.024,Vector3(.632,.028,.631),"f8c347",Basis(Vector3.UP,.087))
	plate(slip+Vector3.UP*.045,Vector3(.601,.018,.614),CREAM,Basis(Vector3.UP,-.068))
	for i in 3:
		plate(slip+Vector3(.066,.058,-.124+i*.09),Vector3(.29,.012,.033),SEA)
	plate(slip+Vector3(-.177,.058,.146),Vector3(.113,.011,.12),RED)
	attach(body,"SortingDesk")

func step_grips(body: Node3D) -> void:
	for s: float in [-1.,1.]:
		var cap:=Vector3(s*.858,-.185,0)
		rod(cap,cap+Vector3.RIGHT*s*.049,.069,INK)
		plate(Vector3(s*.727,.005,0),Vector3(.066,.022,.592),INK)
		for spread: float in [-1.,1.]:
			var p:=Vector3(s*.794,-1.18,spread*.619)
			plate(p,Vector3(.185,.222,.232),"435a61",Basis(Vector3.RIGHT,-spread*.361))
	for i in 5:
		var p:=Vector3(0,-i*.56+.057 if i else .005,i*.255)
		plate(p,Vector3(1.311,.012,.191 if i else .474),"434e50")
		for j in (3 if i else 6):
			plate(p+Vector3(0,.012,(j-1)*.049 if i else (j-2.5)*.067),Vector3(1.266,.014,.027),"92a9a5")
		plate(p+Vector3(0,-.071,.134 if i else .362),Vector3(1.156,.051,.012),BRASS if i else INK)
	attach(body,"StepGrips")
