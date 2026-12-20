extends Node3D

# Paper escorts use the original flight's origin, yaw and simulation clock.
# All articulation is relative to the launch, including in a paused replay.
const Art=preload("res://game/fold_models.gd")
enum Act { PLANE, CRANE, KOI, DRAGON }
const NAMES:=["紙飛機編隊","紙鶴齊飛","錦鯉躍港","舞龍追珠"]
const LINKS:=7
const LAG:=.052
var cranes: Array[MeshInstance3D]=[]
var wings: Array[MeshInstance3D]=[]
var fish: Array[MeshInstance3D]=[]
var tails: Array[MeshInstance3D]=[]
var dragon: Array[MeshInstance3D]=[]
var pearl: MeshInstance3D
var paper: Material
var showing:=Act.PLANE

static func district(stage: int) -> Act:
	if stage>=18: return Act.DRAGON
	if stage>=12: return Act.KOI
	if stage>=6: return Act.CRANE
	return Act.PLANE

func part(parent: Node3D, mesh: ArrayMesh) -> MeshInstance3D:
	var model:=MeshInstance3D.new()
	model.mesh=mesh
	model.material_override=paper
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(model)
	if parent==self: model.hide()
	return model

func build(paint: Material) -> void:
	paper=paint
	var art:=Art.new()
	for i in 2:
		var ink:=Art.RED if i==0 else Art.BLUE
		var bird:=part(self,art.crane(ink))
		cranes.append(bird)
		for side: float in [-1.,1.]:
			var wing:=part(bird,art.wing(side,ink))
			wing.position=Vector3(.125*side,.038,0)
			wings.append(wing)
		var carp:=part(self,art.koi(i==0))
		fish.append(carp)
		var fluke:=part(carp,art.fluke(ink))
		fluke.position=Vector3(0,.035,.47)
		tails.append(fluke)
	dragon.append(part(self,art.dragon()))
	var scales:=art.scale_ring()
	for i in LINKS: dragon.append(part(self,scales))
	dragon.append(part(self,art.fluke(Art.RED)))
	pearl=part(self,art.pearl())

func pose(act: Act, age: float, portrait: bool) -> void:
	if showing!=act:
		for child in get_children(): child.hide()
		showing=act
	match act:
		Act.CRANE: soar(age,portrait)
		Act.KOI: breach(age,portrait)
		Act.DRAGON: chase(age,portrait)

func size_at(t: float, end: float) -> float:
	return maxf(.01,smoothstep(0.,.135,t)*(1.-smoothstep(end-.24,end,t)))

func soaring(side: float, t: float, portrait: bool) -> Vector3:
	if portrait:
		return Vector3(side*(.47+.88*t+.065*sin(5.*t)),.67+1.24*t+.06*sin(11.*t),.13-.7*t-1.73*t*t)
	return Vector3(side*(.55+3.15*t+.16*sin(5.*t)),.77+1.62*t+.085*sin(11.*t),.24-.71*t-2.25*t*t)

func soar(age: float, portrait: bool) -> void:
	for i in 2:
		var t:=age-.074*i
		var bird:=cranes[i]
		bird.visible=t>0. and t<1.32
		if not bird.visible: continue
		var side:=i*2.-1.
		var p:=soaring(side,t,portrait)
		var heading:=soaring(side,t+.005,portrait)-p
		var bank:=side*(.24-.4*smoothstep(.16,.81,t))
		var frame:=Basis.looking_at(heading,Vector3.UP)*Basis(Vector3.UP,-side*(.56 if portrait else .26))*Basis(Vector3.BACK,bank)
		bird.transform=Transform3D(frame.scaled(Vector3.ONE*((.56 if portrait else .85)*size_at(t,1.32))),p)
		var flap:=.27+.97*cos(12.6*t-.36)*(1.-smoothstep(.55,1.12,t))
		for j in 2: wings[i*2+j].rotation.z=(2.*j-1.)*flap

func arc(side: float, t: float, portrait: bool) -> Vector3:
	if portrait: return Vector3(side*(.49+.96*t),.57+3.46*t-2.4*t*t,.15-.59*t-1.55*t*t)
	# The red fish jumps inside the blue one's arc, clear of the ticket.
	var reach:=.59+2.98*t if side>0. else .51+1.9*t+2.*maxf(t-.68,0.)**2
	return Vector3(side*reach,.55+5.65*t-4.04*t*t,.29-.7*t-1.88*t*t)

func breach(age: float, portrait: bool) -> void:
	for i in 2:
		var t:=age-.171*i
		var carp:=fish[i]
		carp.visible=t>0. and t<1.29
		if not carp.visible: continue
		var side:=i*2.-1.
		var p:=arc(side,t,portrait)
		var turn:=sin(15.*t)
		var bank:=side*(.38-.87*smoothstep(.37,1.,t))
		var frame:=Basis.looking_at(arc(side,t+.004,portrait)-p,Vector3.UP)
		frame=frame*Basis(Vector3.UP,turn*.17)*Basis(Vector3.BACK,bank)
		carp.transform=Transform3D(frame.scaled(Vector3.ONE*size_at(t,1.29)*(.64 if portrait else 1.)),p)
		tails[i].rotation.y=-.82*turn

# The dragon spirals up on the right. The pearl leads, each paper sleeve
# spans two consecutive samples of the path, and the last one carries a fan.
func curl(t: float, portrait: bool) -> Vector3:
	if portrait:
		return Vector3(.51+.416*sin(t*2.86)+.092*sin(7.*t),.42+2.78*t+.163*sin(8.1*t),.08+.16*sin(5.1*t)-1.24*t*t)
	var x:=.68+1.72*sin(t*2.86)+.17*sin(7.*t)
	return Vector3(x,.42+3.23*t+.26*sin(8.1*t),.29+.31*sin(5.1*t)-1.5*t*t)

func chase(age: float, portrait: bool) -> void:
	var t:=age+.21
	var size:=.64 if portrait else 1.
	pearl.visible=t<1.22
	pearl.position=curl(t,portrait)
	pearl.scale=Vector3.ONE*size*size_at(t,1.22)
	pearl.rotation.z=.42*sin(11.*t)
	for i in dragon.size():
		t=age-i*LAG
		var joint:=dragon[i]
		joint.visible=t>0. and t<1.17
		if not joint.visible: continue
		var p:=curl(t,portrait)
		var next:=curl(t+LAG,portrait)
		var frame:=Basis.looking_at(next-p,Vector3.UP)*Basis(Vector3.BACK,.21*sin(t*8.))
		var scale_factor:=Vector3.ONE*size*size_at(t,1.17)
		if i==0:
			# Lead the turn with the head. Read the pearl in profile, while
			# the paper body and its fan still follow the full spiral.
			var sight:=pearl.position-p
			sight.z*=.21
			sight.x-=.45*size*smoothstep(.16,.46,t)
			frame=Basis.looking_at(sight,Vector3.UP)*Basis(Vector3.RIGHT,-.15)
		elif i<=LINKS:
			p=p.lerp(next,.5)
			var girth:=scale_factor.x*(1.09-.51*smoothstep(2.,LINKS,i))
			scale_factor=Vector3(girth,girth,2.*p.distance_to(next))
		else:
			# A fin pivots at the back edge of the final sleeve, not a beat later.
			p=next
		joint.transform=Transform3D(frame.scaled_local(scale_factor),p)
