extends RefCounted

# Folded paper, in the same local frame as PaperPlane. The nose points
# down -Z. A crease changes both the face normal and the printed colour.
const WHITE:=Color("fff9de")
const INK:=Color("122b3e")
const GOLD:=Color("ffbc20")
const SUN:=Color("ffe974")
const RED:=Color("fc3d25")
const RUBY:=Color("bc1532")
const JADE:=Color("00b497")
const SEA:=Color("056473")
const BLUE:=Color("12cfe7")
var surface:=SurfaceTool.new()

func _init() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(ink: Color, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_color(ink)
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)

func finish() -> ArrayMesh:
	surface.generate_normals()
	var mesh:=surface.commit()
	surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return mesh

# Section = depth, height, half width, half height. Adjacent sections
# share the folded edges. Sixteen facets form a band of printed scales.
func section(s: Vector4, i: int) -> Vector3:
	var angle:=i*PI*.25
	return Vector3(sin(angle)*s.z,s.y+cos(angle)*s.w,s.x)

func band(a: Vector4, b: Vector4, back: Color, flank: Color, belly:=WHITE) -> void:
	for i in 8:
		var p:=section(a,i)
		var q:=section(b,i)
		var r:=section(a,i+1)
		var t:=section(b,i+1)
		var tone:=back if i in [0,7] else (belly if i in [3,4] else flank)
		face(tone,p,r,q)
		face(tone.lightened(.1) if i%2 else tone.darkened(.07),q,r,t)

func spike(a: Vector3, b: Vector3, radius: float, ink: Color) -> void:
	var forward:=(b-a).normalized()
	var axis:=forward.cross(Vector3.RIGHT if absf(forward.x)<.95 else Vector3.UP).normalized()*radius
	for i in 5:
		var next:=axis.rotated(forward,TAU/5.)
		face(ink,a+axis,b,a+next)
		axis=next

func eye(p: Vector3, side: float, radius: float) -> void:
	# Stepped paper rosettes with broad rims that read from the back.
	for i in 8:
		var a:=Vector3(0,cos(i*PI*.25),sin(i*PI*.25))*radius
		var b:=Vector3(0,cos((i+1)*PI*.25),sin((i+1)*PI*.25))*radius
		var pupil:=p+Vector3(side*radius*.31,0,-radius*.1)
		face(SUN,p+a,p+b,pupil+a*.63)
		face(GOLD,pupil+a*.63,p+b,pupil+b*.63)
		face(INK,pupil+a*.63,pupil+b*.63,pupil+Vector3(side*.01,0.,0.))
	spike(p+Vector3(side*radius*.35,radius*.25,0.),p+Vector3(side*radius*.5,radius*.25,0.),radius*.18,WHITE)

func crane(ink: Color) -> ArrayMesh:
	for side: float in [-1.,1.]:
		var root:=Vector3(.15*side,.01,-.18)
		var keel:=Vector3(0,-.17,.04)
		var neck:=Vector3(0,.13,-.21)
		var nape:=Vector3(0,.62,-.49)
		var cheek:=Vector3(.063*side,.49,-.53)
		var chin:=Vector3(0,.43,-.53)
		var rump:=Vector3(0,.13,.25)
		var tail:=Vector3(.032*side,.35,.88)
		face(WHITE,root,keel,neck)
		face(WHITE,root,neck,rump)
		face(ink,root,rump,tail)
		face(WHITE,root,tail,keel)
		face(WHITE,keel,tail,Vector3(0,.23,.64))
		face(WHITE,root,nape,neck)
		face(WHITE,root,chin,nape)
		face(ink,root,keel,chin)
		face(INK,nape,cheek,chin)
		face(RED,nape,Vector3(.018*side,.53,-.63),cheek)
		face(WHITE,cheek,Vector3(.018*side,.53,-.63),chin)
		face(GOLD,cheek,Vector3(.018*side,.53,-.63),Vector3(0,.4,-.93))
		face(INK,cheek,Vector3(0,.4,-.93),chin)
		eye(cheek+Vector3(0,.025,0),side,.031)
	return finish()

func wing(side: float, ink: Color) -> ArrayMesh:
	var shoulder:=Vector3(0,0,-.18)
	var root:=Vector3(0,.005,.25)
	var tip:=Vector3(.83*side,.028,.37)
	var elbow:=Vector3(.48*side,.08,-.12)
	var ridge:=Vector3(.49*side,.012,.22)
	var heel:=Vector3(.51*side,-.02,.45)
	face(WHITE,shoulder,elbow,ridge)
	face(WHITE.darkened(.12),shoulder,ridge,root)
	face(WHITE,root,ridge,heel)
	face(ink,elbow,tip,ridge)
	face(INK,ridge,tip,heel)
	face(ink,root,heel,Vector3(.12*side,0.,.35))
	return finish()

func koi(warm: bool) -> ArrayMesh:
	var ink:=RED if warm else BLUE
	var shade:=RUBY if warm else SEA
	var a:=Vector4(-.7,.015,.014,.014)
	var b:=Vector4(-.48,.015,.163,.172)
	var c:=Vector4(-.27,.01,.207,.248)
	var d:=Vector4(.02,0,.216,.265)
	var e:=Vector4(.24,.01,.139,.187)
	var f:=Vector4(.48,.035,.051,.078)
	band(a,b,ink,WHITE)
	band(b,c,ink,ink)
	band(c,d,INK,WHITE)
	band(d,e,ink,ink)
	band(e,f,WHITE,shade)
	face(shade,Vector3(0,.22,-.21),Vector3(0,.39,.21),Vector3(0,.12,.29))
	face(ink,Vector3(0,.39,.21),Vector3(0,.19,.43),Vector3(0,.12,.29))
	for side: float in [-1.,1.]:
		eye(Vector3(side*.188,.055,-.41),side,.061)
		var fin:=Vector3(.43*side,-.11,.22)
		var root:=Vector3(.19*side,0,-.19)
		face(GOLD,root,fin,Vector3(side*.22,-.04,.06))
		face(ink,root,Vector3(.31*side,-.17,.35),fin)
		spike(Vector3(side*.06,-.044,-.6),Vector3(side*.18,-.12,-.72),.018,GOLD)
	return finish()

func fluke(ink: Color) -> ArrayMesh:
	for side: float in [-1.,1.]:
		var tip:=Vector3(.045,side*.26,.44)
		var hinge:=Vector3(0,side*.075,0)
		var centre:=Vector3(0,0,.27)
		face(ink,hinge,Vector3.ZERO,centre)
		face(ink,hinge,centre,tip)
		face(WHITE,hinge,tip,Vector3(.03,side*.205,.2))
	return finish()

func dragon() -> ArrayMesh:
	var lip:=Vector4(-.54,-.06,.135,.062)
	var nose:=Vector4(-.425,-.035,.184,.114)
	var cheek:=Vector4(-.215,.015,.238,.195)
	var skull:=Vector4(.015,.06,.255,.23)
	var mane:=Vector4(.22,.018,.175,.173)
	band(Vector4(-.55,-.06,.013,.013),lip,RED,RED,RED)
	band(lip,nose,GOLD,RED,WHITE)
	band(nose,cheek,JADE,JADE,SUN)
	band(cheek,skull,SEA,JADE,GOLD)
	band(skull,mane,RED,RUBY,RED)
	for s: float in [-1.,1.]:
		spike(Vector3(.092*s,.043,-.46),Vector3(.093*s,.1,-.505),.034,INK)
		eye(Vector3(.239*s,.096,-.168),s,.095)
		spike(Vector3(.166*s,.171,-.238),Vector3(.314*s,.318,.094),.082,RED)
		spike(Vector3(.127*s,.226,-.018),Vector3(.246*s,.465,.297),.07,GOLD)
		spike(Vector3(.182*s,.33,.13),Vector3(.296*s,.46,.105),.044,SUN)
		for i in 3:
			spike(Vector3(.202*s,.12-i*.093,.042),Vector3((.414-.042*i)*s,.218-i*.167,.294),.087,RED if i!=1 else GOLD)
		# Beard and long whiskers turn out past the cheek.
		spike(Vector3(.104*s,-.109,-.414),Vector3(.102*s,-.298,-.345),.046,SUN)
		var tip:=Vector3(.54*s,.045,-.23)
		var bend:=Vector3(.353*s,-.101,-.4)
		face(SUN,Vector3(.16*s,-.006,-.46),bend,Vector3(.383*s,-.058,-.379))
		face(GOLD,bend,tip,Vector3(.383*s,-.058,-.379))
		face(SUN,tip,Vector3(.53*s,.153,-.15),Vector3(.488*s,.016,-.254))
		spike(Vector3(.166*s,-.075,-.367),Vector3(.207*s,-.18,-.345),.034,WHITE)
	return finish()

func scale_ring() -> ArrayMesh:
	var a:=Vector4(-.63,0,.138,.137)
	var b:=Vector4(-.18,0,.171,.177)
	var c:=Vector4(.39,0,.151,.15)
	var d:=Vector4(.66,0,.124,.12)
	band(a,b,GOLD,SUN,GOLD)
	band(b,c,SEA,JADE,WHITE)
	band(c,d,JADE,SEA,GOLD)
	spike(Vector3(0,.145,-.18),Vector3(0,.312,.58),.071,RED)
	return finish()

func pearl() -> ArrayMesh:
	var a:=Vector4(-.143,0,.006,.006)
	var b:=Vector4(-.05,0,.127,.127)
	var c:=Vector4(.05,0,.127,.127)
	var d:=Vector4(.143,0,.006,.006)
	band(a,b,SUN,GOLD)
	band(b,c,WHITE,SUN,GOLD)
	band(c,d,SUN,GOLD)
	spike(Vector3(0,-.09,0),Vector3(0,-.32,.13),.05,RED)
	return finish()
