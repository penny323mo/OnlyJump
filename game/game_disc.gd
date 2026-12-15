extends AnimatableBody3D

const Props = preload("res://game/props.gd")
const EXIT := Vector3(3.22,4.00,-10.70)
const HUB := .42
const RADIUS := 1.08
const RELEASE := .46
const ARRIVE := 2.02
const RETURN := 4.47
const END := 6.22
var dock: Vector3
var time:=-1.
var ink:=ShaderMaterial.new()
signal chime(pitch: float)

func build(art: Props) -> void:
	dock=position
	var shape:=CylinderShape3D.new()
	shape.radius=RADIUS
	shape.height=.08
	var hit:=CollisionShape3D.new()
	hit.shape=shape
	hit.position.y=-.04
	add_child(hit)
	var disc:=art.cone(self,hit.position,.08,RADIUS,RADIUS,"213856",64)
	ink.shader=preload("res://game/night_drive.gdshader")
	ink.set_shader_parameter("hub",HUB)
	disc.material_override=ink
	art.label(self,Vector3(0,.011,.63),"NIGHT  DRIVE",.137,"fffadb",true)
	art.label(self,Vector3(0,.012,.756),"—  0 5  —",.074,"fff4ab",true)
	reset()

func reset() -> void:
	time=-1.
	position=dock
	ink.set_shader_parameter("travel",0.)

func at_exit() -> bool:
	return time>=ARRIVE and time<RETURN

func hint() -> String:
	if time<0.: return "行入光碟金圈啟動"
	if time<RELEASE: return "光碟啟動 · 企穩"
	if time<ARRIVE: return "撳對準目標，等光碟停定"
	if at_exit(): return "跳去錄音帶 · 餘 %.1f 秒" % (RETURN-time)
	return "光碟回程 · 企穩再搭"

func advance(delta: float, riding: bool, foot: Vector3) -> void:
	if time<0.:
		if not riding or (foot-global_position).slide(Vector3.UP).length_squared()>HUB*HUB:return
		time=0.
		chime.emit(1.05)
	var previous:=time
	time+=delta
	if time>=END:
		reset()
		return
	if previous<ARRIVE and time>=ARRIVE:chime.emit(1.58)
	var t:=smoothstep(RELEASE,ARRIVE,time)-smoothstep(RETURN,END,time)
	position=dock.lerp(EXIT,t)+Vector3(.64,.26,0)*sin(PI*t)
	ink.set_shader_parameter("travel",time)

# The flared pair of ceramic shells are a single two-sided surface.
# The deck is a separate static stop, never a child of the moving disc.
static func console(art: Props, body: StaticBody3D) -> void:
	body.rotation.y=-.38
	art.solid(body,Vector3(0,-1.60,0),Vector3(.95,3.20,1.83),"172234",.13)
	art.cone(body,Vector3(0,-3.24,0),.14,1.17,1.07,"172234").scale.x=.71
	var skin:=SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var glaze:=ShaderMaterial.new()
	glaze.shader=preload("res://game/whitewing.gdshader")
	skin.set_material(glaze)
	art.model_finishes.append(glaze)
	var led:=StandardMaterial3D.new()
	led.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	led.albedo_color=Color("52e8ff")
	for side: float in [-1.,1.]:
		for j in 16:
			var y0:=-3.19+j*.214
			var y1:=y0+.214
			var corners: Array[Vector3]=[]
			for y: float in [y0,y1]:
				var sweep:=smoothstep(-1.3,.36,y)
				var edge:=side*(.501+.24*sweep*sweep+.055*(1.-smoothstep(-3.2,-2.,y)))
				corners.append(Vector3(edge,y,-.94-sweep*.16))
				corners.append(Vector3(edge,y+.11*sweep,.94+sweep*.19))
			for k in [0,2,3,0,3,1]:
				skin.set_normal(Vector3(side,.0,0.))
				skin.add_vertex(corners[k])
		var line:=art.box(body,Vector3(.415*side,-1.43,.918),Vector3(.075,2.69,.028),"69d6ff",.008)
		line.material_override=led
		art.box(body,Vector3(.476*side,-2.46,0),Vector3(.088,.04,1.9),"172234",.008)
	var wings:=MeshInstance3D.new()
	wings.mesh=skin.commit()
	body.add_child(wings)
	for j in 10:
		art.trim_box(body,Vector3(0,.002,-.61+j*.135),Vector3(.69,.039,.042),"354763")
	for j in 6:
		art.trim_box(body,Vector3(0,-.24-j*.07,.918),Vector3(.53,.023,.026),"354763")
	art.box(body,Vector3(.17,-2.11,.936),Vector3(.12,1.44,.061),"070e19")
	art.box(body,Vector3(-.16,-2.69,.935),Vector3(.14,.047,.034),"69d6ff").material_override=led
	art.label(body,Vector3(-.557,-1.00,0),"OJ / 5",.43,"14213c").rotation.y=-PI/2
	art.label(body,Vector3(0,-.98,.93),"5",.59,"ffffff")
	art.batch_static_trim(body)
