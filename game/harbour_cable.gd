extends Node3D

# Two counterbalanced cars over the avenue. Both the suspension tracks and
# the moving hangers use the same sag curve, independent of frame rate.
const Trim=preload("res://game/painted_trim.gd")
const CENTRE:=-10.5
const SPAN:=24.5
const LANE:=1.56
const ROPE_HEIGHT:=8.65
const SAG:=2.95
const STEEL:="35475a"
const ENAMEL:="ffe4a7"
const GLASS:="173145"
var cars: Array[MeshInstance3D]=[]
var finish:=ShaderMaterial.new()

func cable_point(portion: float, side: float) -> Vector3:
	var rise:=sin(portion*PI*.5)
	return Vector3(CENTRE+portion*SPAN,ROPE_HEIGHT-SAG*(1.-rise*rise),-35.+side*LANE)

func build(art: Node) -> void:
	name="HarbourCable"
	var trim:=Trim.new(art)
	for side: float in [-1.,1.]:
		var end:=cable_point(side,0.)
		# Portal legs straddle the carriageway with a covered boarding pier.
		for z: float in [-3.26,3.26]:
			var foot:=end+Vector3.BACK*z
			trim.block(foot+Vector3.DOWN*10.07,Vector3(.58,20.94,.5),STEEL)
			trim.block(foot+Vector3.DOWN*5.8,Vector3(.68,1.35,.60),"ec7646")
			trim.rod(foot+Vector3.DOWN*7.,end+Vector3.DOWN*4.88,.145,STEEL)
		trim.block(end+Vector3.DOWN*4.88,Vector3(6.1,.46,6.92),STEEL)
		trim.block(end+Vector3.DOWN*4.56,Vector3(6.,.2,6.84),ENAMEL)
		trim.block(end+Vector3.UP*.55,Vector3(6.6,.36,7.24),"365566")
		trim.block(end+Vector3.UP*.34,Vector3(6.42,.13,7.18),"b45631",.03)
		for direction: float in [-1.,1.]:
			var ledge:=end+Vector3.BACK*(direction*3.32)
			trim.block(ledge+Vector3.DOWN*4.0,Vector3(6.05,.79,.12),"2a5460")
			trim.block(ledge+Vector3.DOWN*3.57,Vector3(6.1,.075,.16),"ffd384",.018,0.,.63)
			for i in 4:
				trim.block(ledge+Vector3((i-1.5)*1.58,.24,0),Vector3(1.18,.11,.31),"ffe7ae",.02,0.,.86)
		for j in 26:
			var a:=cable_point(j/13.-1.,side)
			var b:=cable_point((j+1)/13.-1.,side)
			trim.rod(a,b,.057,STEEL)
	trim.attach(self,"CableAndTerminals")
	finish.shader=preload("res://game/cable_car.gdshader")
	for side in [-1,1]:
		var paint: String="fa4331" if side==1 else "00b8ae"
		# Local origin on the running wheel. The body hangs from a pivot
		# rather than tilting to match the slope of the cable.
		trim.rod(Vector3(0,-1.25,0),Vector3.ZERO,.105,STEEL)
		trim.block(Vector3.ZERO,Vector3(.91,.25,.36),STEEL,.08)
		trim.block(Vector3(0,-1.19,0),Vector3(4.34,.24,2.45),paint,.11)
		trim.block(Vector3(0,-1.37,0),Vector3(4.25,.14,2.36),ENAMEL)
		trim.block(Vector3(0,-2.,0),Vector3(4.12,1.23,2.22),GLASS,.17,0.,1.)
		trim.block(Vector3(0,-3.17,0),Vector3(4.20,1.10,2.34),paint,.28)
		trim.block(Vector3(0,-2.72,0),Vector3(4.23,.23,2.36),ENAMEL,.10)
		trim.block(Vector3(0,-3.74,0),Vector3(3.72,.19,2.10),STEEL,.06)
		for x in [-2,-1,0,1,2]:
			trim.block(Vector3(.979*x,-2.,0),Vector3(.13,1.32,2.27),ENAMEL)
		for z in [-1,1]:
			for x: float in [-1.44,-.64,1.53]:
				var seat:=Vector3(x,-2.33,z*1.115)
				trim.oval(seat,Vector3(.29,.33,.105),"112538")
				trim.oval(seat+Vector3.DOWN*.23,Vector3(.54,.36,.12),"112538")
			for x in [-1,1]:
				var at:=Vector3(1.66*x,-3.12,1.17*z)
				trim.rod(at,at+Vector3.BACK*z*.045,.096,"ffde8d",.7)
			trim.block(Vector3(0,-3.11,z*1.17),Vector3(.36,.36,.04),ENAMEL,.018,PI/4)
		var car:=trim.attach(self,"Pomegranate" if side==1 else "Jade")
		car.material_override=finish
		cars.append(car)
	advance(0.)

func advance(time: float) -> void:
	var phase:=time*.133-.71
	var travel:=sin(phase)
	for i in 2:
		var side:=1. if i==1 else -1.
		var car:=cars[i]
		car.position=cable_point(travel*side,side)
		# Slight pendulum deflection under reversal, with a smaller wind sway.
		car.rotation=Vector3(.023*sin(phase*5.+i),0.,.045*travel*side)
