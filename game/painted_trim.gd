extends RefCounted

# Several small fittings on the same rigid part share a single mesh and
# finish. UV.x carries the strength of the luminous paint on each piece.
var surface:=SurfaceTool.new()
var sphere:=SphereMesh.new()
var drum:=CylinderMesh.new()
var material:=ShaderMaterial.new()
var props: Node

func _init(art: Node) -> void:
	props=art
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	sphere.radius=.5
	sphere.height=1.
	sphere.radial_segments=18
	sphere.rings=9
	drum.height=1.
	drum.top_radius=.5
	drum.bottom_radius=.5
	drum.radial_segments=24
	drum.rings=0
	material.shader=preload("res://game/painted_trim.gdshader")

func add(mesh: Mesh, p: Vector3, axes: Basis, tint: String, glow: float) -> void:
	var data:=mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var normal_matrix:=axes.inverse().transposed()
	var colour:=Color(tint)
	for i in data[Mesh.ARRAY_INDEX]:
		surface.set_color(colour)
		surface.set_uv(Vector2(glow,0.))
		surface.set_normal((normal_matrix*normals[i]).normalized())
		surface.add_vertex(p+axes*vertices[i])

func oval(p: Vector3, size: Vector3, tint: String, glow:=0.) -> void:
	add(sphere,p,Basis.from_scale(size),tint,glow)

func block(p: Vector3, size: Vector3, tint: String, radius:=.012, roll:=0., glow:=0.) -> void:
	add(props.rounded_box(size,radius,false),p,Basis(Vector3.BACK,roll),tint,glow)

func rod(a: Vector3, b: Vector3, radius: float, tint: String, glow:=0.) -> void:
	var scale:=Vector3(radius*2.,a.distance_to(b),radius*2.)
	var axes:=Basis(Quaternion(Vector3.UP,a.direction_to(b)))*Basis.from_scale(scale)
	add(drum,(a+b)*.5,axes,tint,glow)

func attach(parent: Node3D, label: String, shadow:=false) -> MeshInstance3D:
	surface.index()
	var group:=MeshInstance3D.new()
	group.name=label
	group.mesh=surface.commit()
	group.material_override=material
	if not shadow: group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(group)
	surface.clear()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return group
