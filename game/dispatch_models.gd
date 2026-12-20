extends RefCounted

# A painted toy is one opaque surface, even the wheels, lettering and trim.
# +X is the nose. The moving parts get a separate pivot.
const INK:=Color("102b43")
const TEAL:=Color("03cabf")
const BRASS:=Color("ff9b18")
const PAPER:=Color("fff2c5")
const GOLD:=Color("ffdb43")
const RED:=Color("f53726")
var surface:=SurfaceTool.new()
var colours:=PackedColorArray()

func _init() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func paint(mesh: PrimitiveMesh, p: Vector3, axes: Basis, colour: Color) -> void:
	surface.append_from(mesh,0,Transform3D(axes,p))
	var tint:=PackedColorArray()
	tint.resize(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size())
	tint.fill(colour)
	colours.append_array(tint)

func block(p: Vector3, size: Vector3, colour: Color, angle:=0.) -> void:
	var m:=BoxMesh.new()
	m.size=size
	paint(m,p,Basis(Vector3.BACK,angle),colour)

func oval(p: Vector3, radii: Vector3, colour: Color, axes:=Basis.IDENTITY) -> void:
	var m:=SphereMesh.new()
	m.radius=1.
	m.height=2.
	m.radial_segments=14
	m.rings=7
	paint(m,p,axes*Basis.from_scale(radii),colour)

func disc(p: Vector3, radius: float, depth: float, colour: Color, sides:=16) -> void:
	var m:=CylinderMesh.new()
	m.top_radius=radius
	m.bottom_radius=radius
	m.radial_segments=sides
	m.height=depth
	m.rings=0
	paint(m,p,Basis(Vector3.RIGHT,PI*.5),colour)

func finish() -> ArrayMesh:
	var arrays:=surface.commit_to_arrays()
	arrays[Mesh.ARRAY_COLOR]=colours
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	surface.clear()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	colours=PackedColorArray()
	return m

func instant_camera() -> ArrayMesh:
	# Cream enamel, red leather, a viewfinder and a brass telescopic lens.
	block(Vector3(0,.06,0),Vector3(1.13,.63,.44),PAPER)
	block(Vector3(0,-.16,.018),Vector3(1.16,.43,.49),RED)
	block(Vector3(0,-.377,.01),Vector3(1.10,.086,.46),INK)
	block(Vector3(.30,.402,0),Vector3(.35,.147,.31),INK)
	block(Vector3(.30,.404,.17),Vector3(.22,.081,.036),TEAL)
	block(Vector3(-.365,.423,.01),Vector3(.188,.097,.22),RED)
	for i in 3:
		block(Vector3(-.44+i*.075,.19,.225),Vector3(.078,.28,.026),[RED,GOLD,TEAL][i])
	disc(Vector3(.403,.135,.222),.087,.049,BRASS)
	disc(Vector3(.403,.135,.252),.066,.026,RED)
	disc(Vector3(0,.043,.26),.317,.141,INK)
	disc(Vector3(0,.043,.342),.263,.082,BRASS)
	disc(Vector3(0,.043,.394),.223,.066,INK)
	disc(Vector3(0,.043,.437),.161,.038,TEAL)
	disc(Vector3(-.038,.065,.466),.105,.025,INK)
	disc(Vector3(.045,.118,.481),.051,.021,Color.WHITE,10)
	block(Vector3(0,-.324,.275),Vector3(.81,.059,.03),INK)
	return finish()

func instant_print() -> ArrayMesh:
	# A paper icon. The player opens their full-resolution shot in replay.
	block(Vector3(0,-.363,0),Vector3(.68,.728,.024),PAPER)
	block(Vector3(0,-.316,.017),Vector3(.576,.519,.02),TEAL)
	disc(Vector3(.12,-.212,.032),.088,.018,GOLD)
	for i in 5:
		var h: float=[.19,.34,.255,.18,.29][i]
		block(Vector3(-.22+i*.11,-.576+h*.5,.037),Vector3(.112,h,.025),INK)
	block(Vector3(-.123,-.642,.024),Vector3(.315,.039,.03),RED)
	return finish()

func stamp() -> ArrayMesh:
	disc(Vector3.ZERO,.246,.069,BRASS,28)
	for side: float in [-1.,1.]:
		disc(Vector3(0,0,side*.037),.239,.011,GOLD,28)
		disc(Vector3(0,0,side*.045),.199,.013,INK,28)
		disc(Vector3(0,0,side*.053),.172,.009,TEAL,28)
		# A cream envelope with the same folded flap on either face.
		block(Vector3(0,0,side*.061),Vector3(.245,.165,.01),PAPER)
		for s: float in [-1.,1.]:
			block(Vector3(.057*s,.037,side*.070),Vector3(.145,.021,.01),INK,s*.58)
			for i in 3:
				var a:=i*.6-.6
				disc(Vector3(.216*sin(a),s*.216*cos(a),side*.045),.011,.009,PAPER,6)
	return finish()

func note(ink: Color) -> ArrayMesh:
	for s: float in [-1.,1.]:
		var p:=Vector3(.19*s,-.16+.055*s,0)
		oval(p,Vector3(.14,.102,.084),ink)
		oval(p+Vector3(-.018,.022,.048),Vector3(.091,.056,.045),PAPER)
		block(p+Vector3(.109,.234,0),Vector3(.052,.50,.08),ink)
	block(Vector3(.106,.321,0),Vector3(.45,.122,.092),ink,.28)
	block(Vector3(.106,.337,.051),Vector3(.40,.027,.011),PAPER,.28)
	return finish()

func speedster(paintwork: Color) -> ArrayMesh:
	block(Vector3(0,-.094,0),Vector3(1.24,.075,.55),INK)
	block(Vector3(-.025,-.01,0),Vector3(1.18,.151,.54),paintwork)
	block(Vector3(.39,.035,0),Vector3(.47,.104,.5),paintwork,-.12)
	block(Vector3(.395,.094,0),Vector3(.45,.018,.103),PAPER,-.12)
	block(Vector3(-.075,.133,0),Vector3(.42,.18,.416),INK)
	block(Vector3(.148,.126,0),Vector3(.17,.21,.399),Color("215372"),-.70)
	block(Vector3(-.087,.232,0),Vector3(.43,.045,.45),paintwork)
	block(Vector3(-.087,.257,0),Vector3(.41,.016,.10),PAPER)
	block(Vector3(-.537,.19,0),Vector3(.145,.042,.675),INK,-.15)
	for s: float in [-1.,1.]:
		block(Vector3(-.515,.097,s*.21),Vector3(.035,.17,.036),INK)
		block(Vector3(.596,-.008,s*.189),Vector3(.054,.07,.128),PAPER)
		block(Vector3(-.615,.013,s*.17),Vector3(.022,.066,.151),Color("ff2c19"))
		disc(Vector3(-.06,.008,.279*s),.088,.026,PAPER)
		block(Vector3(-.06,.008,.302*s),Vector3(.044,.121,.01),INK,-.32)
		# Tucked under the diffuser, never a trail through the runner.
		block(Vector3(-.77,-.066,s*.135),Vector3(.42,.04,.074),BRASS)
		block(Vector3(-1.,-.066,s*.135),Vector3(.34,.024,.05),GOLD)
		for x: float in [-.388,.397]:
			disc(Vector3(x,-.087,.277*s),.153,.122,Color("162134"))
			disc(Vector3(x,-.087,.343*s),.095,.019,GOLD)
			disc(Vector3(x,-.087,.359*s),.052,.016,INK,8)
	return finish()

func airship() -> ArrayMesh:
	# Stitched gores around a tapered gas envelope. Bands sit *in* the
	# hull rather than just above it, including the equatorial piping.
	var sections:=[[-1.52,.055],[-1.32,.25],[-1.1,.418],[-.93,.52],[-.84,.555],[-.45,.655],
		[.18,.695],[.64,.65],[.74,.624],[1.02,.521],[1.2,.38],[1.32,.204],[1.365,.012]]
	for i in sections.size()-1:
		for j in 24:
			var ink: Color=RED if j<12 else PAPER
			if j in [0,11,12,23]: ink=INK
			elif j in [1,10,13,22]: ink=GOLD
			elif i==3 or i==7: ink=BRASS
			elif j<12 and j%2: ink=Color("ff6530")
			elif i==11: ink=TEAL
			elif j>12 and j%2: ink=Color("ffd59c")
			for corner: int in [0,2,1,1,2,3]:
				var ring: Array=sections[i+(corner&1)]
				var a: float=TAU*(j+(corner>>1))/24.
				var normal:=Vector3(float(sections[i][1]-sections[i+1][1])/(sections[i+1][0]-sections[i][0]),sin(a),cos(a))
				surface.set_normal(normal.normalized())
				surface.set_uv(Vector2.ZERO)
				surface.set_tangent(Plane(1,0,0,1))
				surface.add_vertex(Vector3(ring[0],ring[1]*sin(a),ring[1]*cos(a)))
				surface.add_index(colours.size())
				colours.append(ink)
	block(Vector3(-1.265,.385,0),Vector3(.365,.66,.085),TEAL,.385)
	block(Vector3(-1.35,.612,0),Vector3(.374,.074,.102),PAPER,.385)
	block(Vector3(-1.245,-.25,0),Vector3(.29,.42,.088),RED,-.28)
	block(Vector3(-1.174,.01,0),Vector3(.428,.068,1.46),TEAL)
	block(Vector3(.03,-.826,0),Vector3(.93,.312,.455),INK)
	block(Vector3(.03,-1.009,0),Vector3(.94,.111,.464),BRASS)
	for side: float in [-1.,1.]:
		block(Vector3(-1.184,.01,side*.714),Vector3(.44,.12,.076),PAPER)
		for x: float in [-.36,.398]:
			block(Vector3(x,-.639,side*.165),Vector3(.043,.285,.05),BRASS)
		for x: float in [-.29,-.078,.132,.343]:
			block(Vector3(x,-.839,side*.232),Vector3(.154,.169,.038),Color("89f5dc"))
		# The courier's enamel wing badge.
		disc(Vector3(-.10,0,side*.679),.32,.079,INK,24)
		disc(Vector3(-.10,0,side*.731),.254,.043,GOLD,24)
		block(Vector3(-.10,0,side*.763),Vector3(.334,.218,.026),PAPER)
		for s: float in [-1.,1.]:
			block(Vector3(-.10+.08*s,.038,side*.786),Vector3(.21,.032,.021),INK,s*.59)
	return finish()

func propeller() -> ArrayMesh:
	for i in 3:
		var a:=TAU*i/3.
		block(Vector3(cos(a),sin(a),0)*.202,Vector3(.365,.077,.038),INK,a)
		block(Vector3(cos(a),sin(a),0)*.352,Vector3(.065,.083,.045),GOLD,a)
	disc(Vector3.ZERO,.081,.16,BRASS)
	return finish()

# Clockwork harbour whale. Two independent pivots drive the tail and wind-up
# key. The bright belly, porthole and cap stay readable in silhouette.
func whale() -> ArrayMesh:
	var blue:=Color("196aa4")
	var cyan:=Color("18b6c6")
	oval(Vector3(.16,.06,0),Vector3(1.64,.87,.82),blue)
	oval(Vector3(.54,.13,0),Vector3(1.29,.81,.84),cyan)
	oval(Vector3(.41,-.246,0),Vector3(1.38,.653,.792),PAPER)
	oval(Vector3(-.97,.12,0),Vector3(.96,.532,.515),blue,Basis(Vector3.BACK,-.16))
	oval(Vector3(-.88,.51,0),Vector3(.222,.344,.075),INK,Basis(Vector3.BACK,.43))
	for s: float in [-1.,1.]:
		oval(Vector3(-.39,-.31,.742*s),Vector3(.678,.16,.28),INK,Basis(Vector3.BACK,.5))
		oval(Vector3(-.45,-.27,.76*s),Vector3(.707,.147,.263),blue,Basis(Vector3.BACK,.5))
		disc(Vector3(.848,.178,.815*s),.227,.109,BRASS)
		disc(Vector3(.848,.178,.881*s),.178,.045,INK)
		disc(Vector3(.912,.235,.911*s),.053,.024,PAPER,10)
		for i in 3:disc(Vector3(-.53+i*.267,.28,(.735+.036*i)*s),.054,.043,GOLD,8)
		block(Vector3(1.23,-.115,.624*s),Vector3(.441,.045,.098),INK,.095)
		block(Vector3(.978,-.088,.699*s),Vector3(.153,.044,.080),INK,-.49)
	# Little postmaster cap and its enamel badge.
	oval(Vector3(.67,.903,0),Vector3(.576,.113,.48),INK)
	oval(Vector3(.53,1.04,0),Vector3(.489,.241,.436),RED)
	oval(Vector3(.53,.978,0),Vector3(.496,.092,.443),GOLD)
	block(Vector3(.998,1.065,0),Vector3(.049,.155,.22),PAPER)
	return finish()

func flukes() -> ArrayMesh:
	oval(Vector3(-.32,.028,0),Vector3(.74,.326,.31),Color("196aa4"))
	for s: float in [-1.,1.]:
		var angle:=Basis(Vector3.UP,.55*s)
		oval(Vector3(-1.,.02,.454*s),Vector3(.405,.095,.832),TEAL,angle)
		oval(Vector3(-1.17,.026,.532*s),Vector3(.174,.064,.703),PAPER,angle)
	return finish()

func winder() -> ArrayMesh:
	block(Vector3(0,.235,0),Vector3(.109,.485,.102),BRASS)
	for s: float in [-1.,1.]:
		var ring:=TorusMesh.new()
		ring.rings=14
		ring.ring_segments=5
		ring.inner_radius=.124
		ring.outer_radius=.221
		paint(ring,Vector3(s*.171,.56,0),Basis(Vector3.RIGHT,PI*.5),GOLD)
	return finish()

func pennant() -> ArrayMesh:
	# Full-set gold pennant with evenly visible wings on either side.
	block(Vector3(0,.25,0),Vector3(.052,.58,.052),INK)
	oval(Vector3(0,.55,0),Vector3.ONE*.062,BRASS)
	for i in 5:
		block(Vector3(-.084-i*.144,.348+.023*sin(i*1.4),0),Vector3(.155,.309-i*.041,.038),GOLD)
	for i in 4:
		block(Vector3(-.185-.103*i,.343,0),Vector3(.043,.118,.045),INK,.22)
	return finish()
