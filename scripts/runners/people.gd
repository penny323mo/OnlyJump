extends "res://scripts/runners/modeller.gd"

const INK:="152038"
const CREAM:="fff1cf"
const SOLE:="242239"
const BERRY:="d53245"
const AQUA:="22dbc1"
const BLUE:="2151ae"
const GOLD:="ffb522"
const PLUM:="392451"
const COCOA:="462435"
const WARM:="f2a264"
const PEACH:="ffbf91"
const BRONZE:="bf6e49"
const BOOTS:="824229"
const SIDES:=["L","R"]

func face(skin:String,hair:String,iris:String)->void:
	var burly:=subject=="cone"
	var girl:=subject=="fish"
	if burly:
		profile([[-.115,.013,.014,-.03],[-.09,.181,.15,-.036],[-.04,.234,.211,-.024],
			[.09,.257,.231],[.222,.248,.207],[.29,.215,.193],[.333,.02,.016]],skin,28)
	else:
		profile([[-.083,.003,.002,-.044],[-.072,.105,.116,-.042],[-.046,.172,.163,-.033],
			[.021,.229,.214,-.02],[.083,.246,.24,-.01],[.19,.248,.232],[.268,.232,.21],
			[.346,.178,.155],[.385,.075,.075],[.397,.002,.002]],skin,28)
	for s:float in [-1.,1.]:
		oval(Vector3(.248*s,.065,.004),Vector3(.096,.123,.084),skin)
		oval(Vector3(.265*s,.068,-.031),Vector3(.047,.068,.027),"bd6045",Vector3.ZERO,10)
		var level:=.113 if burly else .102
		var corner:=Vector3(s*(.099 if burly else .105),level,-.209 if burly else -.22)
		var yaw:=-.4*s
		form=Transform3D(Basis(Vector3.UP,yaw),corner)
		var h:=.062 if burly else (.102 if girl else .092)
		eye_y=0.
		oval(Vector3(0,.004,-.009),Vector3(.077,h+.013,.033),hair,Vector3.ZERO,14)
		oval(Vector3(0,-.002,-.017),Vector3(.066,h,.031),iris,Vector3.ZERO,14)
		oval(Vector3(0,.008,-.021),Vector3(.059,h*.78,.034),INK)
		oval(Vector3(-.01,h*.21,-.038),Vector3(.023,.023,.009),"ffffff",Vector3.ZERO,8)
		if girl:
			sweep([Vector3(.02*s,.024,-.021),Vector3(.04*s,.032,-.013),Vector3(.061*s,.057,-.01)],
				[.01,.009,.0002],PLUM,1.,7)
		eye_y=INF
		form=Transform3D.IDENTITY
		if not burly:
			oval(Vector3(s*.169,.038,-.183),Vector3(.073,.031,.016),"f27b67",Vector3(0,-.65*s,0))
		# The foreman's thick, level brows and the skater's raised brow have
		# distinct arcs, even at the size of the selection portraits.
		var y:=.168 if burly else (.191 if girl or s==1. else .181)
		sweep([Vector3(.046*s,y-.008,-.234),Vector3(.083*s,y,-.227),
			Vector3(.138*s,y+.014,-.195),Vector3(.165*s,y+.006,-.166)],
			[.017,.025,.019,.004] if burly else [.003,.013,.01,.002],hair,.86,9)
	oval(Vector3(0,.051,-.245 if not burly else -.237),
		Vector3(.091,.067,.076) if burly else Vector3(.043,.038,.032),"c57149" if burly else "e28b63")
	if burly:
		profile([[-.14,.001,.001],[-.124,.163,.141,-.065],[-.073,.22,.198,-.05],
			[-.015,.24,.219,-.025],[.016,.238,.21,-.018]],hair,26)
		for s:float in [-1.,1.]:
			oval(Vector3(.206*s,.011,-.104),Vector3(.092,.156,.12),hair,Vector3(0,0,-s*.35))
			oval(Vector3(.06*s,.018,-.259),Vector3(.15,.049,.048),hair,Vector3(0,.31*s,-.19*s),14)
		block(Vector3(0,-.024,-.248),Vector3(.12,.028,.017),CREAM,.009,Vector3(0,0,.048))
	else:
		sweep([Vector3(-.054,.016,-.237),Vector3(-.03,.004,-.237),Vector3(.005,.001,-.24),
			Vector3(.045,.013,-.237),Vector3(.061,.03 if not girl else .02,-.236)],
			[.003,.008,.008,.008,.002],"70343c",1.,8)

func hand(side:String,s:float,base:String,trim:String,scale:float)->void:
	# Mitten, curled fingertips and a separate thumb all follow the palm.
	var width:=Vector3(.126,.155,.14)*scale
	oval(Vector3.ZERO,width,base,Vector3.ZERO,12,.16)
	for i in 3:
		oval(Vector3(.027*s,-.026,-.042+i*.035)*scale,Vector3(.085,.096,.049)*scale,base,Vector3.ZERO,8)
	oval(Vector3(-.046*s,.017,-.044)*scale,Vector3(.069,.082,.085)*scale,trim,Vector3(.25,0,s*.2),10)
	socket("Palm2."+side,"Grip"+side)

func trainer(side:String,s:float,trim:String,sole:String,lace:String,width:float)->void:
	var toe:=Vector3(0,.05,-.104)
	block(toe,Vector3(width,.077,.305),sole,.036)
	block(toe+Vector3.UP*.026,Vector3(width+.004,.059,.302),CREAM,.025)
	block(Vector3(0,.096,-.098),Vector3(width-.007,.079,.282),trim,.036)
	block(Vector3(0,.129,-.036),Vector3(width-.009,.114,.172),trim,.042)
	block(Vector3(0,.157,-.008),Vector3(width,.039,.136),sole,.016)
	for i in 2:
		block(Vector3(0,.146-i*.012,-.13-i*.034),Vector3(width*.57,.013,.017),lace,.005,
			Vector3(-.34,0,.06))
	block(Vector3(0,.109,.047),Vector3(.077,.025,.017),lace,.007,Vector3.ZERO,.67)
	for face_side:float in [-1.,1.]:
		block(Vector3((width*.5-.005)*face_side,.098,-.093),Vector3(.012,.034,.127),lace,
			.005,Vector3(-.26,0,0))
	block(Vector3(.045*s,.084,-.207),Vector3(width*.38,.055,.053),sole,.017)
	# During a jump the tread faces the player. Work boots have transverse
	# lugs, trainers a contrasting heel pad and two flex grooves.
	var heavy:=subject=="cone"
	var rubber:="9a6643" if heavy else "566683" if subject=="bun" else "71588b"
	block(Vector3(0,.012,-.011),Vector3(width*.69,.016,.068),rubber,.007)
	for i in (4 if heavy else 2):
		block(Vector3(0,.012,-.105-.038*i),Vector3(width*.75,.015,.025),
			rubber,.006,Vector3(0,0. if heavy else -.29*s,0))
	if not heavy:
		block(Vector3(0,.013,-.196),Vector3(width*.54,.014,.043),trim,.007)
	socket("Foot."+side,"Runner"+side)

func trousers(side:String,s:float)->void:
	var boy:=subject=="bun"
	var heavy:=subject=="cone"
	var knee:=joint_vector("UpperLeg."+side,"LowerLeg."+side)
	var ankle:=joint_vector("LowerLeg."+side,"Foot."+side)
	if heavy:
		oval(knee*.39,Vector3(.267,.323,.282),"253546",Vector3.ZERO,16)
		block(knee*.41+Vector3(.114*s,.006,.014),Vector3(.044,.138,.146),"536072",.02)
		block(knee*.41+Vector3(.134*s,.038,.014),Vector3(.025,.045,.146),"2c4055",.012)
	elif boy:
		oval(knee*.52,Vector3(.135,.267,.134),WARM)
		sweep([knee*-.43,knee*-.09,knee*.59,knee*.88,knee*.91,knee*.913],
			[.036,.098,.108,.116,.102,.001],INK,1.04,14)
		pipe(knee*.72,knee*.84,.116,"435c83")
	else:
		sweep([knee*-.41,Vector3.ZERO,knee*.5,knee,knee*1.26],[.053,.099,.098,.077,.022],PLUM,1.,14)
		pipe(knee*.45,knee*.58,.103,"914d9b",0.,14)
		oval(knee*.1+Vector3(.05*s,0,0),Vector3(.145,.16,.194),"533475")
	socket("UpperLeg."+side,"Stride"+side)
	if heavy:
		oval(ankle*.29,Vector3(.217,.336,.235),"334259",Vector3(.4,0,0),14)
		block(Vector3(0,.003,-.09),Vector3(.146,.124,.095),SOLE,.042)
		block(Vector3(0,.012,-.134),Vector3(.098,.043,.024),GOLD,.009)
		pipe(ankle*.37,ankle*.73,.113,BOOTS)
	elif boy:
		oval(ankle*.34,Vector3(.142,.31,.137),CREAM,Vector3(-.25,0,0))
		pipe(ankle*.21,ankle*.305,.073,BERRY)
		pipe(ankle*.34,ankle*.41,.073,BLUE)
	else:
		oval(Vector3.ZERO,Vector3(.15,.154,.15),PLUM)
		sweep([Vector3.ZERO,ankle*.27,ankle*.6,ankle*.91],[.076,.077,.062,.027],PLUM,1.,14)
		pipe(ankle*.3,ankle*.49,.079,AQUA)
	socket("LowerLeg."+side,"Calf"+side)
	if heavy:trainer(side,s,BOOTS,INK,GOLD,.226)
	elif boy:trainer(side,s,BERRY,INK,CREAM,.173)
	else:trainer(side,s,"16aeb9",PLUM,"fcdd53",.157)
