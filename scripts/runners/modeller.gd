extends RefCounted

# Offline mesh builder. Dimensions are in metres relative to the bone pivot,
# +Y is up and -Z is the direction of travel. No tessellation at game time.
const Suit=preload("res://game/runner_suit.gd")
var outfit:=Suit.new()
var form:=Transform3D.IDENTITY
var eye_y:=INF
var flutter:=0.
var counts:=0
var subject:String
var joints:Dictionary
var soles:Dictionary
var props:=preload("res://game/props.gd").new()
var balls:={}
var verts:=PackedVector3Array()
var normals:=PackedVector3Array()
var colours:=PackedColorArray()
var finish:=PackedVector2Array()
var triangles:=PackedInt32Array()

func start(who:String,pivots:Dictionary)->void:
	subject=who
	joints=pivots
	outfit.resource_name=who

func socket(bone:String,label:String)->void:
	assert(joints.has(bone) and not outfit.pieces.has(bone) and not verts.is_empty())
	if soles.has(bone):
		var bottom:=INF
		for v:Vector3 in verts:bottom=minf(bottom,v.y)
		var offset:=Vector3.UP*(float(soles[bone])-bottom)
		for i in verts.size():verts[i]+=offset
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colours
	data[Mesh.ARRAY_TEX_UV]=finish
	data[Mesh.ARRAY_INDEX]=triangles
	var mesh:=ArrayMesh.new()
	mesh.resource_name=label
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	outfit.pieces[bone]=mesh
	counts+=triangles.size()/3
	verts.clear()
	normals.clear()
	colours.clear()
	finish.clear()
	triangles.clear()
	form=Transform3D.IDENTITY
	flutter=0.
	eye_y=INF

func point(at:Vector3,normal:Vector3,tint:Color,sheen:float,weight:=0.)->void:
	verts.append(form*at)
	normals.append((form.basis*normal).normalized())
	colours.append(tint)
	finish.append(Vector2(at.y-eye_y,2.) if is_finite(eye_y) else Vector2(sheen,maxf(flutter,weight)))

func shape(mesh:Mesh,p:Vector3,axes:Basis,dye:String,sheen:float)->void:
	var tint:=Color(dye)
	var data:=mesh.surface_get_arrays(0)
	var v:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var idx:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var normal:=axes.inverse().transposed()
	var start_at:=verts.size()
	for i in v.size():point(p+axes*v[i],normal*n[i],tint,sheen)
	for i in idx:triangles.append(start_at+i)

func oval(p:Vector3,size:Vector3,dye:String,rotation:=Vector3.ZERO,sides:=12,sheen:=0.)->void:
	if not balls.has(sides):
		var sphere:=SphereMesh.new()
		sphere.radius=.5
		sphere.height=1.
		sphere.radial_segments=sides
		sphere.rings=sides/2-2
		balls[sides]=sphere
	shape(balls[sides],p,Basis.from_euler(rotation)*Basis.from_scale(size),dye,sheen)

func block(p:Vector3,size:Vector3,dye:String,radius:=.01,angle:=Vector3.ZERO,sheen:=0.)->void:
	shape(props.rounded_box(size,radius,false),p,Basis.from_euler(angle),dye,sheen)

# Loft elliptical cross sections. Derive continuous shading from both
# neighbours so the cheeks, sweatshirt and curved dinosaur tail stay soft.
func loft(centres:Array,radii:Array,dye:String,sides:int,sheen:=0.,bend:=false,sway:=0.)->void:
	var tint:=Color(dye)
	var count:=centres.size()
	var ring:=PackedVector3Array()
	var axis:=Vector3.RIGHT
	var start_at:=verts.size()
	for i in count:
		var up:=Vector3.UP
		if bend:
			up=(centres[mini(i+1,count-1)]-centres[maxi(i-1,0)]).normalized()
			if absf(axis.dot(up))>.985:axis=Vector3.BACK if absf(up.z)<.9 else Vector3.UP
			axis=axis.slide(up).normalized()
		var across:=axis.cross(up)
		for j in sides:
			var angle:=TAU*j/sides
			ring.append(centres[i]+axis*sin(angle)*radii[i].x+across*cos(angle)*radii[i].y)
	for i in count:
		for j in sides:
			var a:=i*sides+j
			var b:=i*sides+(j+1)%sides
			var around:=ring[b]-ring[i*sides+(j+sides-1)%sides]
			var along:=ring[mini(count-1,i+1)*sides+j]-ring[maxi(0,i-1)*sides+j]
			point(ring[a],around.cross(along).normalized(),tint,sheen,sway*i/(count-1.))
			if i==0:continue
			for k in [a-sides,a,b-sides,b-sides,a,b]:triangles.append(start_at+k)

# Sections specify height, half-width, half-depth and optional Z / X offsets.
func profile(rows:Array,dye:String,sides:=20,sheen:=0.)->void:
	var radii:=[]
	var centres:=[]
	for row in rows:
		centres.append(Vector3(row[4] if row.size()>4 else 0.,row[0],row[3] if row.size()>3 else 0.))
		radii.append(Vector2(row[1],row[2]))
	loft(centres,radii,dye,sides,sheen)

func sweep(path:Array,widths:Array,dye:String,depth:=1.,sides:=10,sheen:=0.,sway:=0.)->void:
	assert(path.size()==widths.size())
	var radii:=[]
	for radius:float in widths:radii.append(Vector2(radius,radius*depth))
	loft(path,radii,dye,sides,sheen,true,sway)

func pipe(a:Vector3,b:Vector3,r:float,dye:String,sheen:=0.,sides:=10)->void:
	sweep([a,a.lerp(b,.04),a.lerp(b,.96),b],[.0001,r,r,.0001],dye,1.,sides,sheen)

func joint_vector(parent:String,child:String)->Vector3:
	return joints[child]-joints[parent]
