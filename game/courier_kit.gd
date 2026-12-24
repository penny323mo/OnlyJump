extends RefCounted

const Trim=preload("res://game/painted_trim.gd")
const INK:="0e2133"
const SLATE:="24405a"
const CREAM:="ffecc0"
const GOLD:="ff941b"
const AQUA:="42ffeb"
var visor:=ShaderMaterial.new()
var lacquer:=ShaderMaterial.new()

func reflect_harbour(probe: Texture2D) -> void:
	visor.set_shader_parameter("reflection",probe)
	lacquer.set_shader_parameter("reflection",probe)

# Build a single fitted set against the courier's rest pose. Attachments
# follow the existing bones, so feet, grabs and the replay use one rig.
func fit(suit) -> void:
	var trim:=Trim.new(suit.art)
	helmet(suit.joint("Head_2"),trim)
	satchel(suit.joint("Torso_2"),trim)
	for side in ["L","R"]:
		var sign_x: float=-1. if side=="L" else 1.
		boot(suit.joint("Foot."+side),trim,sign_x)
		sleeve(suit,trim,side,sign_x)

func helmet(head: Node3D, trim: Trim) -> void:
	# Continuous shell with a rolled lower edge, wide brow and domed crown.
	var profile: Array[Vector2]=[Vector2(.001,-.081),Vector2(.256,-.081),Vector2(.306,-.055),
		Vector2(.336,.015),Vector2(.35,.129),Vector2(.347,.221),Vector2(.318,.303),
		Vector2(.257,.374),Vector2(.181,.416),Vector2(.091,.441),Vector2(.001,.448)]
	var body:=SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SIDES:=40
	for i in profile.size():
		var slope:=profile[mini(i+1,profile.size()-1)]-profile[maxi(i-1,0)]
		for j in SIDES:
			var angle:=TAU*j/SIDES
			var out:=Vector3(sin(angle),0,cos(angle))
			body.set_normal((out*slope.y-Vector3.UP*slope.x).normalized())
			body.add_vertex(out*profile[i].x+Vector3.UP*profile[i].y)
			if i==0: continue
			var a:=(i-1)*SIDES+j
			var b:=(i-1)*SIDES+(j+1)%SIDES
			for vertex in [a,a+SIDES,b,b,a+SIDES,b+SIDES]: body.add_index(vertex)
	var shell:=MeshInstance3D.new()
	shell.name="FlightHelmet"
	shell.mesh=body.commit()
	lacquer.shader=preload("res://game/courier_helmet.gdshader")
	lacquer.set_shader_parameter("fitted",true)
	shell.material_override=lacquer
	head.add_child(shell)
	trim.oval(Vector3(0,.144,-.20),Vector3(.683,.365,.458),INK)
	var glass:=MeshInstance3D.new()
	var lens:=SphereMesh.new()
	lens.radius=.5
	lens.height=1.
	lens.radial_segments=36
	lens.rings=18
	glass.name="Faceplate"
	glass.mesh=lens
	glass.position=Vector3(0,.143,-.237)
	glass.scale=Vector3(.631,.302,.437)
	visor.shader=preload("res://game/courier_visor.gdshader")
	glass.material_override=visor
	head.add_child(glass)
	trim.rod(Vector3(0,-.057,0),Vector3(0,-.016,0),.336,INK)
	trim.rod(Vector3(0,-.019,0),Vector3(0,.012,0),.345,CREAM)
	for s: float in [-1.,1.]:
		var at:=Vector3(.307*s,.128,-.024)
		var outward:=Vector3.RIGHT*s
		trim.rod(at,at+outward*.079,.137,INK)
		trim.rod(at+outward*.079,at+outward*.092,.11,CREAM)
		trim.rod(at+outward*.092,at+outward*.108,.085,SLATE)
		trim.rod(at+outward*.108,at+outward*.113,.045,AQUA,.84)
		trim.rod(at+Vector3(0,.045,.086),Vector3(.16*s,.183,.2),.029,INK)
	trim.block(Vector3(0,.125,.329),Vector3(.288,.103,.054),INK,.032)
	trim.block(Vector3(0,.125,.358),Vector3(.201,.031,.01),AQUA,.004,0.,.87)
	trim.rod(Vector3(.32,.197,.02),Vector3(.377,.44,.095),.013,INK)
	trim.oval(Vector3(.377,.44,.095),Vector3.ONE*.066,"ff5830",.91)
	trim.attach(head,"Receiver")

func satchel(back: Node3D, trim: Trim) -> void:
	# Wrapped shoulder harness, lid seam, two brass catches and a luminous
	# winged letter that stays legible from the chase camera.
	trim.block(Vector3(0,-.063,.177),Vector3(.428,.361,.239),INK,.069)
	trim.block(Vector3(0,-.065,.254),Vector3(.425,.321,.14),"037987",.045)
	trim.block(Vector3(0,-.137,.323),Vector3(.34,.129,.061),SLATE,.029)
	trim.block(Vector3(0,.005,.317),Vector3(.384,.162,.07),"10c0be",.032)
	for s: float in [-1.,1.]:
		trim.block(Vector3(.153*s,-.037,-.005),Vector3(.06,.348,.32),SLATE,.024,s*.13)
		trim.block(Vector3(.151*s,.036,-.165),Vector3(.057,.046,.047),CREAM)
		# Webbing loops sit over the lid seam and under the brass clasps.
		trim.block(Vector3(.145*s,-.068,.355),Vector3(.058,.187,.015),INK,.006)
		trim.block(Vector3(.145*s,-.107,.367),Vector3(.055,.072,.019),GOLD,.008)
		trim.block(Vector3(.145*s,-.114,.378),Vector3(.03,.025,.007),SLATE,.003)
		trim.rod(Vector3(.16*s,.042,.348),Vector3(.16*s,.042,.361),.011,CREAM)
		trim.block(Vector3(.062*s,.005,.358),Vector3(.143,.034,.014),CREAM,.006,s*.45,.66)
		trim.block(Vector3(.225*s,-.104,.20),Vector3(.054,.139,.123),GOLD,.019)
	trim.block(Vector3(0,-.14,.356),Vector3(.126,.015,.01),AQUA,.004,0.,.78)
	trim.attach(back,"AirMail",true)

func boot(foot: Node3D, trim: Trim, side: float) -> void:
	# The original sole is retained under the boot for stance sampling.
	trim.block(Vector3(0,.038,-.086),Vector3(.171,.057,.294),INK,.027)
	trim.block(Vector3(0,.078,-.088),Vector3(.165,.069,.294),CREAM,.029)
	trim.block(Vector3(0,.107,-.055),Vector3(.165,.11,.219),GOLD,.043)
	trim.block(Vector3(0,.144,-.012),Vector3(.169,.047,.147),SLATE,.018)
	trim.block(Vector3(0,.109,.057),Vector3(.079,.028,.016),AQUA,.006,0.,.74)
	trim.block(Vector3(.08*side,.1,-.096),Vector3(.015,.033,.088),INK,.007)
	trim.attach(foot,"HighTop",true)

func sleeve(suit, trim: Trim, side: String, sign_x: float) -> void:
	var arm: Node3D=suit.joint("LowerArm."+side)
	var hand: Node3D=suit.joint("Palm2."+side)
	var rig: Skeleton3D=suit.rig
	var axes: Basis=suit.model.global_basis.inverse()*rig.global_basis
	var elbow:=rig.get_bone_global_rest(rig.find_bone("LowerArm."+side))
	var wrist:=rig.get_bone_global_rest(rig.find_bone("Palm2."+side))
	var end:=axes*(wrist.origin-elbow.origin)
	trim.oval(Vector3.ZERO,Vector3.ONE*.158,SLATE)
	trim.rod(Vector3.ZERO,end*.77,.071,GOLD)
	trim.rod(end*.54,end*.63,.074,CREAM)
	trim.rod(end*.69,end*.87,.078,INK)
	trim.attach(arm,"Jacket",true)
	trim.oval(Vector3.ZERO,Vector3(.197,.206,.186),INK)
	trim.oval(Vector3(.064*sign_x,.005,.0),Vector3(.088,.146,.155),SLATE)
	trim.oval(Vector3(-.071*sign_x,.02,-.047),Vector3(.092,.102,.111),GOLD)
	trim.attach(hand,"Gauntlet",true)
