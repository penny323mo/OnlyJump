extends Node3D

# The birds belong to the scenery. Their only cue is the first launch from
# the depot. Sampling the clock backwards also rewinds their takeoff.
const Trim=preload("res://game/painted_trim.gd")
const ROOST:=[Vector3(-2.05,.0,-1.27),Vector3(1.67,.0,-1.54),Vector3(2.48,.0,-1.12)]
const DELAY:=[.04,.13,.24]
var launch:=INF
var birds: Array[MeshInstance3D]=[]
var wings: Array[MeshInstance3D]=[]

func build(art: Node) -> void:
	name="DepotPigeons"
	var trim:=Trim.new(art)
	for i in ROOST.size():
		var breast: String=["d7deed","fff6df","9baec8"][i]
		var crown: String=["36506d","f8e7d4","24334e"][i]
		var neck: String=["137c7f","cfac8e","38677a"][i]
		trim.oval(Vector3.ZERO,Vector3(.227,.25,.39),breast)
		trim.oval(Vector3(0,.079,-.123),Vector3(.175,.183,.18),neck)
		trim.oval(Vector3(0,.162,-.16),Vector3(.16,.168,.167),crown)
		trim.oval(Vector3(0,.149,-.25),Vector3(.057,.048,.104),"f29438")
		trim.block(Vector3(0,.012,.216),Vector3(.133,.036,.195),crown)
		for s in [-1,1]:
			trim.oval(Vector3(s*.07,.18,-.183),Vector3.ONE*.031,"101c26")
			trim.rod(Vector3(s*.045,-.09,0),Vector3(s*.045,-.177,.027),.011,"de6e3f")
			trim.rod(Vector3(s*.045,-.169,.032),Vector3(s*.045,-.169,-.05),.013,"de6e3f")
		var bird:=trim.attach(self,"Pigeon"+str(i),true)
		birds.append(bird)
		for side in [-1,1]:
			# The primaries fold along the tail at rest and fan outwards to fly.
			trim.oval(Vector3(side*.14,0,.026),Vector3(.358,.062,.21),breast)
			for j in 5:
				var length:=.24-j*.022
				trim.oval(Vector3(side*(.326-j*.031),-.005,-.028+.04*j),Vector3(length,.029,.069),crown)
			for j in 2:
				trim.oval(Vector3(side*(.16+.054*j),.022,.044),Vector3(.028,.024,.156),neck)
			wings.append(trim.attach(bird,"LeftWing" if side<0 else "RightWing"))
	advance(0.)

func advance(time: float) -> void:
	var age:=time-launch
	visible=age<8.
	if not visible: return
	for i in birds.size():
		var t:=maxf(0.,age-DELAY[i])
		var bird:=birds[i]
		var side: float=-1. if i==0 else 1.
		var unfurl:=smoothstep(0.,.16,t)
		var glide:=smoothstep(.72,1.52,t)
		# A short crouch before the downstroke, with the feet still on the roof.
		var crouch:=smoothstep(-.09,0.,age-DELAY[i])*(1.-smoothstep(0.,.065,t))
		var distance:=4.85*(t-.21*(1.-exp(-t/.21)))
		var rise:=3.95*t/(1.+.23*t)
		var heading: float=side*(1.94+.19*i+.35*glide)
		bird.position=ROOST[i]+Vector3.UP*(.183+rise-.027*crouch)
		bird.position+=Vector3(sin(heading),0,-cos(heading))*distance
		bird.rotation.y=lerp_angle(side*(1.16-.2*i),-heading,unfurl)
		bird.rotation.x=.49*unfurl-.33*glide-.13*crouch
		var beat:=sin(t*26.)*(1.-glide*.87)*1.02+.17
		for j in 2:
			var sign_x: float=-1. if j==0 else 1.
			var wing:=wings[2*i+j]
			wing.position=Vector3(.085*sign_x,.033,-.07)
			wing.basis=Basis(Vector3.BACK,sign_x*lerpf(-.23,beat,unfurl))*Basis(Vector3.UP,-sign_x*1.46*(1.-unfurl))
