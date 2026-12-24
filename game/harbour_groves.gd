extends MultiMeshInstance3D

# The same tapered limbs and overlapping sprays serve every avenue. Keep
# them world-fixed so a high view sees the crown, not the edge of a cutout.
var foliage:=ShaderMaterial.new()

func twig(mesh: SurfaceTool, a: Vector3, b: Vector3, width: float) -> void:
	var axis:=a.direction_to(b)
	var ray:=axis.cross(Vector3.RIGHT).normalized()
	mesh.set_uv(Vector2(-1.,0.))
	mesh.set_color(Color(.25,.171,.106))
	for side in 5:
		var next:=ray.rotated(axis,TAU/5.)
		for i in [0,2,1,1,2,3]:
			var n:=ray if i%2==0 else next
			mesh.set_normal(n)
			mesh.add_vertex(a+n*width if i<2 else b+n*width*.43)
		ray=next

func spray(mesh: SurfaceTool, stem: Vector3, axis: Vector3, out: Vector3, tone: float) -> void:
	var normal:=(axis+.5*Vector3.UP).normalized()
	for coord: Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
		var side:=coord.x-.5
		mesh.set_uv(coord)
		mesh.set_color(Color.WHITE*(tone*(1.-.49*coord.y)))
		mesh.set_normal((normal+out*side).normalized())
		mesh.add_vertex(stem+axis*(1.-coord.y)+out*side)

func tree() -> ArrayMesh:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fork:=Vector3(-.081,1.56,.035)
	twig(mesh,Vector3.DOWN*.2,fork,.148)
	var core:=Vector3(.154,2.75,-.16)
	twig(mesh,fork,core,.10)
	for i in 11:
		var bearing:=Vector3.FORWARD.rotated(Vector3.UP,i*2.4)
		var side:=bearing.cross(Vector3.UP)
		var upper:=i>=6
		var base:=fork.lerp(core,i*.081)
		var stem:=base+bearing*(.45 if upper else .75)+Vector3.UP*(.45+.12*(i%3))
		twig(mesh,base,stem,.068)
		var rise:=1.22 if upper else .84
		var outward:=.86 if upper else 1.22
		var tone:=.93 if upper else .77
		spray(mesh,stem,bearing*outward+Vector3.UP*rise,side*2.05,tone)
		spray(mesh,stem,side*.52+bearing*.6+Vector3.UP*rise*1.22,bearing*1.77,tone)
		spray(mesh,stem,-side*.44+bearing*outward*1.25+Vector3.UP*.28,side*1.91,tone*.86)
	# Fill the sunlit upper fork for the view from the laundry.
	for side: Vector3 in [Vector3.RIGHT,Vector3.FORWARD]:
		spray(mesh,core,Vector3.UP*1.94,side*1.88,1.)
	mesh.index()
	return mesh.commit()

# Headless MultiMesh readback returns identity transforms. Both the
# offline sun map and the renderer must use the original placement data.
static func avenue() -> Array[Transform3D]:
	var placements: Array[Transform3D]=[]
	var rng:=RandomNumberGenerator.new()
	rng.seed=44721
	for row in [-35.,-14.,7.,28.]:
		for tile in range(-6,6):
			if posmod(tile,3)==1:continue
			for orientation in 2:
				var along:=tile*7.+rng.randf_range(-1.92,1.92)
				var kerb: float=row+(2.52 if rng.randf()<.53 else -2.52)
				var root:=Vector3(kerb,-11.68,along) if orientation==0 else Vector3(along,-11.68,kerb)
				var path:=absf(root.x)<14. and root.z>-27. and root.z<5.
				var height:=rng.randf_range(1.64,2.19) if path else rng.randf_range(1.62,3.03)
				var spread:=height*rng.randf_range(.61,.91)
				placements.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(spread,height,spread)),root))
	return placements

func _ready() -> void:
	name="HarbourGroves"
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	foliage.shader=preload("res://game/canopy.gdshader")
	foliage.set_shader_parameter("leaf",preload("res://assets/city/canopy.webp"))
	material_override=foliage
	var placements:=avenue()
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.mesh=tree()
	multimesh.instance_count=placements.size()
	for i in placements.size():multimesh.set_instance_transform(i,placements[i])
