extends "res://scripts/runners/people.gd"

func build()->void:
	match subject:
		"bun":skater()
		"fish":acrobat()
		"cone":builder()
	for side:String in SIDES:
		var sign_x:float=-1. if side=="L" else 1.
		arm(side,sign_x)
		trousers(side,sign_x)

func arm(side:String,s:float)->void:
	var elbow:=joint_vector("UpperArm."+side,"LowerArm."+side)
	var palm:=joint_vector("LowerArm."+side,"Palm2."+side)
	var heavy:=subject=="cone"
	var boy:=subject=="bun"
	if heavy:
		oval(Vector3(.047*s,.029,-.008),Vector3(.362,.335,.324),BRONZE,Vector3.ZERO,18)
		oval(elbow*.62+Vector3(.058*s,.014,.023),Vector3(.256,.314,.269),"ad5f42",Vector3(.13,0,.38*s),16)
		oval(elbow*.62+Vector3(.054*s,.017,-.065),Vector3(.282,.296,.245),BRONZE,Vector3(.16,0,.32*s),16)
	else:
		var r:=.107 if boy else .091
		sweep([elbow*-.51,elbow*-.21,elbow*.22,elbow*.73,elbow*1.13,elbow*1.26],
			[.022,r*.96,r,r*.88,r*.81,.015],CREAM if boy else "36c5be",1.,14)
		pipe(elbow*.36,elbow*.55,r,BLUE if boy else PLUM,0.,14)
		pipe(elbow*.59,elbow*.65,r*.96,BERRY if boy else GOLD,0.,14)
	socket("UpperArm."+side,"Shoulder"+side)
	if heavy:
		sweep([palm*-.2,Vector3.ZERO,palm*.33,palm*.77,palm*.98],
			[.026,.124,.137,.093,.039],BRONZE,1.,16)
		pipe(palm*.54,palm*.88,.132,"473134",.15,16)
		pipe(palm*.64,palm*.73,.136,GOLD,.36,16)
	elif boy:
		sweep([palm*-.21,Vector3.ZERO,palm*.4,palm*.72,palm*.85,palm*.93],
			[.014,.094,.093,.086,.073,.01],CREAM,1.,14)
		pipe(palm*.58,palm*.94,.098,BLUE)
		pipe(palm*.68,palm*.81,.103,BERRY)
	else:
		oval(Vector3.ZERO,Vector3(.147,.146,.149),PEACH)
		sweep([palm*-.22,Vector3.ZERO,palm*.47,palm*.8,palm*.96],
			[.015,.073,.068,.055,.019],PEACH,1.,12)
		pipe(palm*.42,palm*.88,.078,PLUM)
		pipe(palm*.67,palm*.82,.082,AQUA,.42)
	socket("LowerArm."+side,"Forearm"+side)
	if heavy:hand(side,s,INK,"804b36",1.57)
	elif boy:hand(side,s,WARM,"dd8953",1.)
	else:hand(side,s,PLUM,PEACH,.91)

func skater()->void:
	face(WARM,COCOA,"864126")
	# Backwards cap with a wide peak and an adjustable strap over the fringe.
	oval(Vector3(0,.198,.048),Vector3(.55,.433,.488),COCOA,Vector3.ZERO,18)
	for s:float in [-1.,1.]:
		sweep([Vector3(.18*s,.275,-.126),Vector3(.222*s,.211,-.103),
			Vector3(.24*s,.12,-.083),Vector3(.226*s,.049,-.096)],
			[.072,.066,.046,.002],COCOA,1.18)
		sweep([Vector3(.199*s,.184,.06),Vector3(.231*s,.129,.125),Vector3(.272*s,.064,.143)],
			[.075,.068,.002],COCOA)
	for i in 5:
		var x:=(i-2.)*.076
		var tip:=.227-absf(x)*.38-.036*(i%2)
		sweep([Vector3(x-.06,.321,-.104),Vector3(x,.267,-.157),
			Vector3(x+.025,.237,-.184),Vector3(x+.068,tip,-.221+absf(x)*.15)],
			[.06,.087,.064,.001],"582b32" if i==1 else COCOA,1.12)
	form=Transform3D(Basis.from_euler(Vector3(.078,.23,-.095)),Vector3(0,.253,.009))
	oval(Vector3(0,.008,.245),Vector3(.498,.052,.351),"8c233d",Vector3.ZERO,16)
	oval(Vector3(0,.019,.244),Vector3(.493,.052,.354),BERRY,Vector3.ZERO,16)
	profile([[-.022,.269,.252],[.008,.297,.271],[.073,.289,.266],[.145,.261,.243],
		[.205,.201,.188],[.239,.112,.121],[.249,.001,.001]],BERRY,26,.12)
	block(Vector3(.015,.043,-.263),Vector3(.206,.054,.027),INK,.013)
	block(Vector3(.014,.048,-.284),Vector3(.146,.022,.015),GOLD,.005)
	oval(Vector3(0,.249,0),Vector3(.067,.035,.066),"942941")
	# A stitched lightning bolt on the back.
	oval(Vector3(0,.111,.252),Vector3(.17,.14,.049),CREAM,Vector3(.37,0,0),18,1.22)
	for s:float in [-1.,1.]:
		block(Vector3(.014*s,.111+.021*s,.28-.008*s),Vector3(.032,.065,.012),
			BLUE,.005,Vector3(.36,0,-.48))
	socket("Head_2","Snapback")
	profile([[-.227,.128,.116],[-.212,.191,.152],[-.164,.221,.168],[-.059,.212,.169],
		[.077,.212,.152],[.14,.152,.126],[.149,.036,.046]],BLUE,20)
	profile([[-.206,.185,.15],[-.177,.221,.17],[-.156,.221,.17]],INK)
	profile([[-.177,.221,.17],[-.166,.228,.174]],CREAM)
	oval(Vector3(0,.129,.066),Vector3(.45,.18,.418),"e89526",Vector3.ZERO,18)
	oval(Vector3(0,.132,-.022),Vector3(.316,.143,.302),GOLD)
	block(Vector3(0,-.036,-.166),Vector3(.027,.308,.018),INK)
	for s:float in [-1.,1.]:
		pipe(Vector3(.074*s,.14,-.157),Vector3(.043*s,.028,-.186),.008,CREAM)
		block(Vector3(.107*s,-.098,-.142),Vector3(.023,.099,.024),"5fc8e3",.008,Vector3(0,0,-.66*s))
		pipe(Vector3(.128*s,.114,.138),Vector3(.097*s,-.162,.186),.038,INK)
	oval(Vector3(-.119,.036,-.134),Vector3(.084,.081,.028),BERRY,Vector3(0,.44,0))
	# Skateboard carried diagonally across the back, trucks facing out.
	form=Transform3D(Basis.from_euler(Vector3(.01,0,-.68)),Vector3(0,-.023,.224))
	block(Vector3.ZERO,Vector3(.158,.617,.042),"f19d52",.019)
	block(Vector3(0,0,.018),Vector3(.156,.609,.027),"11a4ba")
	for s:float in [-1.,1.]:
		oval(Vector3(0,.297*s,.006),Vector3(.159,.158,.051),"11a4ba")
		block(Vector3(0,.066*s,.033),Vector3(.124,.048,.009),CREAM,.004,Vector3(0,0,-.46),1.32)
		pipe(Vector3(-.083,.22*s,.055),Vector3(.083,.22*s,.055),.019,INK)
		for x:float in [-1.,1.]:
			pipe(Vector3(.056*x,.22*s,.055),Vector3(.095*x,.22*s,.055),.033,GOLD,.06,12)
	block(Vector3.ZERO+Vector3.BACK*.033,Vector3(.124,.047,.009),BERRY,.004,Vector3(0,0,-.46))
	socket("Torso_2","VarsityBoard")
	oval(Vector3(.0,.067,.0),Vector3(.473,.207,.305),INK,Vector3.ZERO,16)
	socket("Hips","Shorts")

func acrobat()->void:
	face(PEACH,PLUM,"176475")
	# Side-swept fringe and a tied ponytail with two free ends. Only the
	# tips trail the jump. The hair ties remain planted on the head.
	oval(Vector3(0,.201,.068),Vector3(.572,.525,.504),PLUM,Vector3.ZERO,22,.26)
	for s:float in [-1.,1.]:
		sweep([Vector3(.147*s,.345,-.063),Vector3(.226*s,.251,-.076),
			Vector3(.245*s,.086,-.073),Vector3(.225*s,-.029,-.062),Vector3(.19*s,-.077,-.109)],
			[.081,.067,.046,.037,.001],PLUM,1.6,12,.22)
		# Earpieces with a small brass ring and an enamel centre.
		var ear:=Vector3(.23*s,.114,.019)
		var out:=Vector3.RIGHT*s
		pipe(ear,ear+out*.085,.104,"201836",.32,18)
		pipe(ear+out*.06,ear+out*.093,.088,GOLD,.5,18)
		pipe(ear+out*.087,ear+out*.1,.068,BERRY,.38,18)
		pipe(ear+out*.098,ear+out*.106,.048,AQUA,.64,16)
	sweep([Vector3(-.074,.37,-.074),Vector3(.071,.331,-.135),
		Vector3(.167,.284,-.164),Vector3(.233,.225,-.125),Vector3(.256,.171,-.1)],
		[.075,.113,.066,.039,.002],PLUM,1.,14,.22)
	sweep([Vector3(.053,.395,-.038),Vector3(-.058,.351,-.138),Vector3(-.133,.298,-.164),
		Vector3(-.209,.209,-.147),Vector3(-.239,.141,-.114)],
		[.08,.114,.077,.054,.001],PLUM,1.1,14,.24)
	sweep([Vector3(.137,.329,-.174),Vector3(.062,.312,-.201),
		Vector3(-.038,.273,-.215),Vector3(-.146,.209,-.215)],
		[.031,.066,.042,.001],"533575",.87,12,.22)
	for i in 2:
		block(Vector3(.184+i*.027,.286-i*.046,-.207+i*.024),Vector3(.096,.023,.03),
			GOLD if i==0 else AQUA,.011,Vector3(0,-.59,.26),.45)
	sweep([Vector3(0,.313,.187),Vector3(.027,.433,.294),Vector3(.034,.437,.423),
		Vector3(.029,.318,.533),Vector3(.022,.097,.552),Vector3(.072,-.033,.621),Vector3(.148,-.081,.708)],
		[.047,.122,.154,.144,.124,.072,.002],PLUM,1.,16,.33,1.)
	sweep([Vector3(.076,.427,.361),Vector3(.128,.372,.455),Vector3(.156,.211,.533),
		Vector3(.195,.089,.588),Vector3(.247,.052,.649)],[.031,.063,.057,.041,.001],"854699",1.,10,.21,.9)
	# A coloured streak catches the rim light from the chase camera.
	sweep([Vector3(-.043,.568,.403),Vector3(-.051,.495,.526),Vector3(-.028,.349,.646),
		Vector3(.016,.153,.663),Vector3(.071,.017,.672),Vector3(.14,-.075,.703)],
		[.001,.026,.034,.03,.017,.001],"9653a6",.82,10,.32,1.)
	sweep([Vector3(.013,.4,.372),Vector3(-.068,.345,.466),Vector3(-.075,.176,.532),
		Vector3(-.106,.023,.577),Vector3(-.138,-.016,.616)],[.04,.081,.087,.044,.001],"48295e",1.,10,.21,1.)
	oval(Vector3(.006,.352,.232),Vector3(.283,.18,.142),BERRY,Vector3(-.55,0,0),18)
	for s:float in [-1.,1.]:
		oval(Vector3(s*.104,.375,.232),Vector3(.14,.113,.106),GOLD)
	socket("Head_2","Comet")
	profile([[-.218,.11,.106],[-.175,.146,.128],[-.079,.149,.117],[.018,.173,.126],
		[.09,.179,.116],[.136,.141,.111],[.156,.056,.064]],"119593",22)
	profile([[-.129,.158,.135],[-.102,.175,.14],[-.035,.184,.14],[.048,.201,.146],
		[.097,.191,.137],[.11,.126,.13]],"3cd9c3",20)
	profile([[-.145,.154,.138],[-.115,.176,.143]],PLUM)
	# Racing chevrons front and back. The jacket is cut above a wide hip belt.
	for s:float in [-1.,1.]:
		for z:float in [-1.,1.]:
			sweep([Vector3(0,.018,.151*z),Vector3(.061*s,.049,.145*z),
				Vector3(.117*s,.081,.121*z),Vector3(.171*s,.097,.078*z)],
				[.021,.021,.019,.009],CREAM,.8,8)
		var start:=Vector3(s*.058,.12,.132)
		sweep([start,Vector3(.1*s,.078,.187),Vector3(s*.182,-.025,.29),Vector3(s*.287,-.142,.321)],
			[.021,.041,.028,.006],BERRY,.44,8,0.,.76)
	oval(Vector3(0,.135,0),Vector3(.391,.111,.375),BERRY,Vector3.ZERO,16)
	oval(Vector3(0,.178,0),Vector3(.174,.147,.184),PEACH)
	block(Vector3(0,-.036,-.146),Vector3(.017,.18,.017),PLUM)
	block(Vector3(0,.024,-.169),Vector3(.034,.044,.013),GOLD,.006)
	oval(Vector3(0,-.03,.148),Vector3(.123,.13,.04),PLUM)
	oval(Vector3(0,-.03,.163),Vector3(.082,.089,.023),GOLD,Vector3.ZERO,12,.33)
	socket("Torso_2","Windbreaker")
	oval(Vector3(0,.073,.002),Vector3(.412,.183,.29),PLUM,Vector3.ZERO,16)
	profile([[.052,.198,.143],[.059,.216,.155],[.108,.213,.155],[.119,.176,.133]],"724887",18)
	block(Vector3(-.13,.092,.103),Vector3(.163,.115,.116),"178999",.036,Vector3(0,-.58,.12))
	block(Vector3(-.165,.094,.16),Vector3(.085,.023,.021),GOLD,.009,Vector3(0,-.58,.12))
	socket("Hips","ClimbingBelt")

func builder()->void:
	var beard:="382131"
	var vest:="db482b"
	var jacket:="a82d23"
	var steel:="8da7b1"
	face(BRONZE,beard,"713c2a")
	oval(Vector3(0,.16,.103),Vector3(.55,.36,.36),beard,Vector3.ZERO,18)
	for s:float in [-1.,1.]:
		block(Vector3(.226*s,.109,-.081),Vector3(.056,.16,.083),beard,.022,Vector3(.07,-.35*s,0))
		pipe(Vector3(.262*s,.084,.011),Vector3(.29*s,.084,.011),.072,BRONZE,.18,16)
		pipe(Vector3(.288*s,.04,-.013),Vector3(.3*s,.04,-.013),.018,GOLD,.9)
	# Narrow rim, rolled rain gutter, raised crown ribs and a miner's light.
	profile([[.195,.253,.246],[.2,.291,.284],[.231,.304,.288],[.298,.292,.277],
		[.381,.249,.241],[.435,.169,.181],[.469,.059,.082],[.472,.002,.003]],"f99e15",26,.32)
	profile([[.196,.273,.264],[.204,.326,.355,-.044],[.225,.332,.36,-.047],
		[.238,.306,.309,-.019],[.241,.285,.285]],GOLD,28,.25)
	profile([[.245,.309,.291],[.271,.307,.291],[.283,.299,.29]],INK,24)
	for x:float in [-.12,0.,.12]:
		var drop:=absf(x)*.273
		sweep([Vector3(x,.326,-.246+drop),Vector3(x,.419-drop,-.171),
			Vector3(x,.477-drop,0),Vector3(x,.425-drop,.162),Vector3(x,.309,.251-drop)],
			[.009,.024,.024,.024,.009],"ffc43d",.68,10,.4)
	block(Vector3(0,.286,-.299),Vector3(.199,.116,.077),INK,.025)
	block(Vector3(0,.29,-.334),Vector3(.148,.067,.023),"ffedb1",.008,Vector3.ZERO,1.25)
	block(Vector3(0,.284,.289),Vector3(.229,.107,.067),INK,.02)
	for i in 3:
		block(Vector3((i-1)*.053,.283,.322),Vector3(.028,.058,.014),GOLD,.007,Vector3(0,0,-.45))
	socket("Head_2","HardHat")
	# Broad shoulders, high armholes and a narrow belt give the weight lifter
	# a trapezoid silhouette rather than scaling up a smaller runner.
	profile([[-.197,.163,.139],[-.147,.222,.166],[-.062,.236,.178],[.025,.273,.19],
		[.088,.302,.164],[.138,.229,.163],[.169,.139,.135]],"203248",22)
	oval(Vector3(0,.15,0),Vector3(.317,.208,.276),BRONZE)
	for s:float in [-1.,1.]:
		oval(Vector3(.103*s,.059,-.124),Vector3(.303,.215,.178),INK,Vector3(0,0,.07*s),16)
		sweep([Vector3(.158*s,-.161,-.14),Vector3(.16*s,-.107,-.144),Vector3(.176*s,.051,-.167),
			Vector3(.188*s,.129,-.102),Vector3(.185*s,.147,.004),Vector3(.161*s,.084,.12),
			Vector3(.134*s,-.126,.131),Vector3(.122*s,-.161,.105)],
			[.043,.074,.089,.084,.085,.081,.075,.04],vest,.56,14)
		sweep([Vector3(.142*s,-.129,-.18),Vector3(.154*s,-.064,-.192),
			Vector3(.177*s,.063,-.215),Vector3(.195*s,.138,-.142)],
			[.018,.022,.022,.016],CREAM,.7,9)
		block(Vector3(.146*s,-.088,-.196),Vector3(.102,.071,.034),jacket,.013,Vector3(0,-.13*s,0))
		block(Vector3(.146*s,-.076,-.219),Vector3(.079,.018,.014),GOLD,.004)
	# High visibility crossed webbing. The radio pouch sits over the belt.
	block(Vector3(0,-.01,.173),Vector3(.367,.315,.058),vest,.023)
	for s:float in [-1.,1.]:
		block(Vector3(0,-.005,.204),Vector3(.053,.389,.015),GOLD,.006,Vector3(0,0,.748*s))
		block(Vector3(0,-.005,.213),Vector3(.026,.389,.011),CREAM,.005,Vector3(0,0,.748*s),1.44)
	block(Vector3(.176,.033,.225),Vector3(.102,.142,.082),INK,.018)
	pipe(Vector3(.202,.068,.234),Vector3(.219,.248,.243),.012,INK)
	for i in 3:block(Vector3(.175,.029*i,.267),Vector3(.06,.01,.008),steel,.004)
	block(Vector3(-.15,.055,-.223),Vector3(.085,.051,.012),GOLD,.005)
	socket("Torso_2","HighVis")
	oval(Vector3(0,.052,0),Vector3(.534,.26,.362),INK,Vector3.ZERO,18)
	profile([[.013,.253,.184],[.082,.265,.193],[.115,.246,.168]],"573133",22)
	block(Vector3(0,.07,-.187),Vector3(.15,.11,.045),GOLD,.018)
	block(Vector3(0,.071,-.21),Vector3(.089,.051,.012),"633738",.006)
	for s:float in [-1.,1.]:
		block(Vector3(.242*s,.014,.033),Vector3(.126,.17,.18),BOOTS,.028)
		block(Vector3(.27*s,.048,.034),Vector3(.087,.065,.196),"b56431",.022)
	# Hammer handle in the rear sling.
	form=Transform3D(Basis(Vector3.BACK,-.38),Vector3(-.132,.054,.222))
	pipe(Vector3(0,-.149,0),Vector3(0,.131,0),.023,"e48b32")
	block(Vector3(0,.126,0),Vector3(.187,.073,.077),steel,.011)
	block(Vector3(-.086,.126,0),Vector3(.048,.092,.095),INK,.014)
	socket("Hips","Toolbelt")
