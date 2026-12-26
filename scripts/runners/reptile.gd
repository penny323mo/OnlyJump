extends "res://scripts/runners/modeller.gd"

const JADE:="0dad7c"
const PINE:="086359"
const MINT:="48d694"
const IVORY:="fff0c3"
const BELLY:="ffc961"
const EDGE:="e84b2a"
const INK:="162235"

func build()->void:
	snout()
	spine()
	for side:String in ["L","R"]:
		var s:float=-1. if side=="L" else 1.
		claw(side,s)
		haunch(side,s)

func fin(at:Vector3,width:float,height:float,back:float,weight:=0.)->void:
	flutter=weight
	sweep([at,at+Vector3(0,height*.36,back*.33),at+Vector3(0,height*.86,back*.77),
		at+Vector3(0,height,back)],[width,width*.94,width*.37,.001],EDGE,1.44,12,1.15)
	flutter=0.

func snout()->void:
	# Swept skull, cheek pads, recessed mouth and a separate lower jaw.
	profile([[-.109,.04,.037],[-.046,.224,.206],[.03,.282,.25],[.16,.301,.274],
		[.259,.291,.255],[.334,.236,.212],[.388,.133,.141],[.407,.001,.001]],JADE,28,.21)
	profile([[-.119,.056,.107,-.218],[-.106,.168,.22,-.211],[-.079,.212,.258,-.218],
		[-.029,.223,.252,-.211],[-.014,.204,.219,-.216],[-.006,.011,.01,-.224]],IVORY,26)
	oval(Vector3(0,-.014,-.249),Vector3(.478,.111,.514),"502637",Vector3(.038,0,0),24)
	profile([[.004,.029,.03,-.247],[.006,.213,.247,-.246],[.032,.247,.262,-.247],
		[.101,.245,.264,-.245],[.153,.216,.241,-.233],[.18,.142,.17,-.213],
		[.192,.003,.004,-.196]],MINT,28,.12)
	for s:float in [-1.,1.]:
		oval(Vector3(s*.217,.224,-.154),Vector3(.206,.264,.187),PINE,Vector3(.11,-.44*s,.065*s),18)
		form=Transform3D(Basis.from_euler(Vector3(-.09,-.64*s,.08*s)),Vector3(.245*s,.222,-.193))
		eye_y=0.
		oval(Vector3.ZERO,Vector3(.149,.203,.13),"ffd260",Vector3.ZERO,18)
		oval(Vector3(-.011*s,.004,-.035),Vector3(.114,.165,.095),INK,Vector3.ZERO,16)
		oval(Vector3(-.021*s,.041,-.079),Vector3(.042,.047,.024),"ffffff")
		oval(Vector3(.016*s,-.028,-.081),Vector3(.019,.017,.008),"aeeddd",Vector3.ZERO,8)
		eye_y=INF
		form=Transform3D.IDENTITY
		oval(Vector3(.125*s,.146,-.416),Vector3(.073,.069,.099),JADE,Vector3(.44,0,0))
		oval(Vector3(.124*s,.169,-.442),Vector3(.045,.034,.057),PINE,Vector3(.61,0,0))
		for i in 3:
			oval(Vector3(.269*s,.123+i*.029,.065-i*.045),Vector3(.066,.06-i*.01,.06-i*.01),MINT)
		for n in 3:
			var theta:=.444+n*.417
			var peak:=Vector3(.24*sin(theta)*s,.033,-.249-.255*cos(theta))
			sweep([peak,peak+Vector3.DOWN*.016,peak+Vector3(.002*s,-.099+.014*n,-.01)],
				[.022,.03,.001],IVORY,1.,10)
	fin(Vector3(0,.354,-.071),.045,.105,.048)
	fin(Vector3(0,.339,.069),.066,.169,.088)
	fin(Vector3(0,.277,.18),.06,.137,.135)
	fin(Vector3(0,.184,.22),.054,.067,.145)
	socket("Head_2","Tyrant")

func spine()->void:
	# Lean into the run, counterweighted by a continuous, tapered tail.
	profile([[-.237,.047,.036,.04],[-.198,.198,.164,.037],[-.118,.245,.193,.037],
		[-.015,.241,.202,.023],[.073,.213,.189,.001],[.159,.181,.158,-.027],
		[.215,.149,.134,-.042],[.282,.012,.01,-.032]],JADE,24,.19)
	oval(Vector3(0,-.048,-.111),Vector3(.347,.427,.189),BELLY,Vector3(-.222,0,0),18)
	for i in 3:
		var y:float=.008-.061*i
		oval(Vector3(0,y,-.204+i*.011),Vector3(.231-i*.011,.026,.024),"ffdf8d",Vector3.ZERO,12)
	for s:float in [-1.,1.]:
		for i in 3:
			sweep([Vector3(.11*s,.025-i*.062,.151),Vector3(.163*s,.027-i*.068,.141),
				Vector3(.203*s,.042-i*.072,.075)],[.025,.023,.002],PINE,1.,8)
	for i in 3:fin(Vector3(0,.085-i*.108,.154+i*.024),.059,.083,.137)
	socket("Torso_2","Scales")
	oval(Vector3(0,.066,.013),Vector3(.479,.293,.391),JADE,Vector3.ZERO,18)
	sweep([Vector3(0,.06,.047),Vector3(0,.076,.23),Vector3(.015,.074,.367),
		Vector3(.064,.071,.496),Vector3(.183,.11,.645),Vector3(.29,.199,.767),
		Vector3(.375,.288,.823),Vector3(.41,.367,.854)],
		[.164,.157,.135,.112,.086,.059,.032,.001],JADE,.91,18,.16,1.)
	fin(Vector3(.009,.18,.342),.052,.119,.094,.29)
	fin(Vector3(.054,.15,.469),.047,.106,.072,.43)
	fin(Vector3(.155,.144,.611),.038,.094,.035,.57)
	socket("Hips","Counterweight")

func claw(side:String,s:float)->void:
	var elbow:=joint_vector("UpperArm."+side,"LowerArm."+side)
	var palm:=joint_vector("LowerArm."+side,"Palm2."+side)
	oval(elbow*.35,Vector3(.161,.236,.182),PINE,Vector3(0,0,s*.3))
	oval(elbow*.73,Vector3(.142,.179,.159),JADE)
	socket("UpperArm."+side,"Forelimb"+side)
	sweep([palm*-.18,Vector3.ZERO,palm*.46,palm*.88,palm],
		[.019,.075,.074,.049,.017],JADE,1.,12)
	socket("LowerArm."+side,"Wrist"+side)
	oval(Vector3.ZERO,Vector3(.145,.134,.146),MINT)
	for i in 2:
		var start:=Vector3(s*(.063*i-.027),.0,-.032)
		sweep([start,start+Vector3(0,-.013,-.043),start+Vector3(0,-.074,-.086)],
			[.034,.026,.002],IVORY)
	socket("Palm2."+side,"Pincer"+side)

func haunch(side:String,s:float)->void:
	var knee:=joint_vector("UpperLeg."+side,"LowerLeg."+side)
	var ankle:=joint_vector("LowerLeg."+side,"Foot."+side)
	oval(Vector3(.027*s,-.056,.02),Vector3(.304,.344,.36),JADE,Vector3(.31,0,-.16*s),18)
	oval(knee*.84,Vector3(.241,.201,.253),MINT,Vector3.ZERO,14)
	for i in 3:
		oval(Vector3(.158*s,-.062+i*.036,.044-i*.046),Vector3(.04,.053,.056),PINE)
	socket("UpperLeg."+side,"Haunch"+side)
	sweep([ankle*-.27,Vector3.ZERO,ankle*.39,ankle*.84,ankle],
		[.015,.099,.09,.085,.019],PINE,1.05,14)
	oval(ankle*.45,Vector3(.17,.206,.194),JADE)
	socket("LowerLeg."+side,"Hock"+side)
	block(Vector3(0,.059,-.067),Vector3(.236,.094,.277),PINE,.047)
	oval(Vector3(0,.014,-.045),Vector3(.151,.023,.119),"269472")
	for toe in 3:oval(Vector3(.062*(toe-1),.017,-.134),Vector3(.044,.022,.052),MINT,Vector3.ZERO,8)
	oval(Vector3(0,.096,-.063),Vector3(.246,.154,.298),MINT,Vector3(.2,0,0),16)
	for i in 3:
		var digit:=Vector3(.076*(i-1),.068,-.168-.029*(i%2))
		oval(digit,Vector3(.093,.114,.139),JADE)
		sweep([digit,digit+Vector3(0,0,-.047),digit+Vector3(.012*(i-1),-.039,-.114)],
			[.026,.039,.002],IVORY,1.02,12)
	socket("Foot."+side,"Talons"+side)
