extends MultiMeshInstance3D

# Paper, ribs, metal collars and tassel share one revolved mesh. All decorative
# placements sit outside the climb and are independent of the physics world.
const PROFILE := [
	Vector2(.027,-.90),Vector2(.05,-.61),Vector2(.14,-.61),Vector2(.14,-.52),
	Vector2(.30,-.46),Vector2(.42,-.28),Vector2(.455,0.),Vector2(.42,.26),
	Vector2(.31,.44),Vector2(.135,.51),Vector2(.135,.59),Vector2(0.,.59)
]
const SIDES := 12
var paper:=ShaderMaterial.new()
var halo:=ShaderMaterial.new()
var lights:=MultiMeshInstance3D.new()
var count:=0

func shell() -> ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PROFILE.size()-1:
		for side in SIDES:
			for corner: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE,Vector2i.DOWN]:
				var p: Vector2=PROFILE[i+corner.y]
				var angle:=TAU*(side+corner.x)/SIDES
				surface.set_uv(Vector2(side+corner.x,p.y))
				surface.add_vertex(Vector3(cos(angle)*p.x,p.y,sin(angle)*p.x))
	surface.index()
	return surface.commit()

func _ready() -> void:
	name="HarbourLanterns"
	paper.shader=preload("res://game/lantern.gdshader")
	halo.shader=preload("res://game/lantern_glow.gdshader")
	add_child(lights)
	var rng:=RandomNumberGenerator.new()
	rng.seed=877
	# Low clusters over the market and the harbour mouth. Higher tiers surround
	# the laundry district without crossing the camera's boom at full zoom.
	var anchors: Array[Vector3]=[Vector3(-12,4,-29),Vector3(9,4,-29),
		Vector3(20,6,-4),Vector3(-24,8,-13),Vector3(-34,6,-6),Vector3(-22,10,-37),
		Vector3(-15,1.5,-20),Vector3(-14,3,-23),Vector3(8.5,2,-15),Vector3(10,2.9,-23)]
	for i in 56:
		var angle:=rng.randf_range(0.,TAU)
		var r:=rng.randf_range(34.,54.)
		var anchor:=Vector3(cos(angle)*r,rng.randf_range(6.,33.),-10.+sin(angle)*r)
		# Keep drifting lamps clear of the moon in the opening composition.
		var view:=Vector3(6.3,3.94,9.55).direction_to(anchor)
		if view.dot(Vector3(-.37,.218,-.93).normalized())>.991: anchor.x-=12.
		anchors.append(anchor)
	count=anchors.size()
	multimesh=MultiMesh.new()
	lights.multimesh=MultiMesh.new()
	multimesh.mesh=shell()
	lights.multimesh.mesh=QuadMesh.new()
	for group: MultiMesh in [multimesh,lights.multimesh]:
		group.transform_format=MultiMesh.TRANSFORM_3D
		group.use_custom_data=true
		group.instance_count=count
	for i in count:
		var size:=rng.randf_range(.56,1.24) if i>=6 else 1.13
		var seed_data:=Color(rng.randf(),rng.randf(),rng.randf(),1.)
		for group: MultiMesh in [multimesh,lights.multimesh]:
			group.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),anchors[i]))
			group.set_instance_custom_data(i,seed_data)
	material_override=paper
	lights.material_override=halo
	for batch: MultiMeshInstance3D in [self,lights]:
		batch.extra_cull_margin=4.
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func detail_level(level: int) -> void:
	var amount:=roundi(count*(1.-.32*level))
	multimesh.visible_instance_count=amount
	lights.multimesh.visible_instance_count=amount

func advance(seconds: float) -> void:
	paper.set_shader_parameter("clock",seconds)
	halo.set_shader_parameter("clock",seconds)
