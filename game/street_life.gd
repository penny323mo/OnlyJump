extends Node3D

# Background props share one vertex-colour material. No collision or live shadows.
var paint := StandardMaterial3D.new()
var crossing: StandardMaterial3D
var box_mesh := BoxMesh.new()
var route := Curve3D.new()
var markets: Array[Transform3D]=[]
var drying_roofs: Array[Vector3]=[]
var wind:=ShaderMaterial.new()
const Lanterns=preload("res://game/harbour_lanterns.gd")
var lanterns: Lanterns
var detail:=0
var buses: MultiMesh
var flock:=preload("res://game/depot_flock.gd").new()
var cable:=preload("res://game/harbour_cable.gd").new()
var optional_detail: Array[MultiMesh]=[]
var water_towers: Array[Transform3D] = []
var roof_gardens: Array[Transform3D] = []

func _init() -> void:
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = .85
	crossing=paint.duplicate()

func add_box(surface: SurfaceTool, centre: Vector3, size: Vector3, colour: Color, pitch := 0., roll := 0.) -> void:
	var arrays := box_mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var rotation := Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,pitch)
	for index in arrays[Mesh.ARRAY_INDEX]:
		surface.set_color(colour)
		surface.set_normal(rotation*normals[index])
		surface.add_vertex(centre+rotation*(vertices[index]*size))

func instances(surface: SurfaceTool, placements: Array[Transform3D], finish: Material=null) -> MultiMesh:
	surface.index()
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = surface.commit()
	group.instance_count = placements.size()
	for i in placements.size(): group.set_instance_transform(i,placements[i])
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = group
	batch.material_override = finish if finish else paint
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	return group

func storefront(placements: Array[Transform3D], fabric: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_box(surface,Vector3(0,.87,0),Vector3(2.70,1.50,.12),Color("28555b"))
	for i in 3:
		add_box(surface,Vector3((i-1)*.85,.91,.072),Vector3(.70,.95,.03),Color("dfaa62"))
	for i in 7:
		var tint := fabric if i%2==0 else Color("ffe5b6")
		var x := (i-3)*.44
		add_box(surface,Vector3(x,1.78,.31),Vector3(.44,.09,.82),tint,.23)
		add_box(surface,Vector3(x,1.61,.70),Vector3(.44,.18,.06),tint)
	instances(surface,placements)

# Each sign sits on its building roof; its two feet reach below the parapet.
func roof_sign(roof: Vector3, hotel: bool) -> void:
	var dock := Node3D.new()
	add_child(dock)
	dock.position = roof
	dock.rotation.y = -.36 if hotel else .22
	var size := Vector2(1.15,4.25) if hotel else Vector2(4.25,1.95)
	var legs := SurfaceTool.new()
	legs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		add_box(legs,Vector3(side*size.x*.32,-.05,0),Vector3(.10,1.25,.13),Color("474b48"))
	add_box(legs,Vector3(0,.46+size.y*.5,0),Vector3(size.x,size.y,.14),Color("573e37"))
	# The frame and printed face share the same local axes.
	instances(legs,[dock.transform])
	var face := MeshInstance3D.new()
	var panel := QuadMesh.new()
	panel.size = size
	face.mesh = panel
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://game/old_enamel.gdshader")
	enamel.set_shader_parameter("sign_face",preload("res://assets/city/hotel-blade.svg") if hotel else preload("res://assets/city/tea-house.svg"))
	enamel.set_shader_parameter("plaster",preload("res://assets/surfaces/render.webp"))
	face.material_override = enamel
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dock.add_child(face)
	face.position = Vector3(0,.46+size.y*.5,.082)

func build_shops() -> void:
	var jade: Array[Transform3D] = []
	var red: Array[Transform3D] = []
	for x in range(-4,5):
		for z in range(-5,4):
			if (x==0 and z==0) or posmod(x,3)==1 or posmod(z,3)==1: continue
			var face := Vector3.RIGHT if posmod(x,3)==0 else Vector3.LEFT
			if posmod(x+z,2)==0: face = Vector3.BACK if posmod(z,3)==0 else Vector3.FORWARD
			var door := Vector3(x*7.,-11.55,z*7.)+face*2.89
			var sit := Transform3D(Basis(Vector3.UP,atan2(face.x,face.z)),door)
			if posmod(x+2*z,4)<2: jade.append(sit)
			else: red.append(sit)
	storefront(jade,Color("208d85"))
	storefront(red,Color("c5523d"))

func build_trees() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_box(surface,Vector3(0,.62,0),Vector3(.22,1.30,.22),Color("765a43"))
	add_box(surface,Vector3(0,.10,0),Vector3(1.12,.20,1.12),Color("a39e86"))
	var crown := SphereMesh.new()
	crown.radial_segments = 7
	crown.rings = 3
	var mesh := crown.surface_get_arrays(0)
	var vertices: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = mesh[Mesh.ARRAY_NORMAL]
	for centre: Vector3 in [Vector3(-.28,1.67,0),Vector3(.33,1.94,.10),Vector3(0,2.48,0)]:
		var leaf := Color("509578") if centre.y > 2. else Color("397863")
		for i in mesh[Mesh.ARRAY_INDEX]:
			surface.set_color(leaf)
			surface.set_normal(normals[i])
			surface.add_vertex(centre+vertices[i]*Vector3(1.35,1.06,1.25))
	var planters: Array[Transform3D] = []
	for x in range(-4,5,3):
		for z in range(-6,5,3):
			var p := Vector3(x*7.-2.95,-11.56,z*7.+2.84)
			planters.append(Transform3D(Basis(Vector3.UP,float(x-z)),p))
	instances(surface,planters)

func build_buses() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_box(surface,Vector3(0,.70,0),Vector3(1.04,1.17,2.76),Color("be4933"))
	add_box(surface,Vector3(0,1.30,0),Vector3(1.06,.09,2.80),Color("f8dd9d"))
	add_box(surface,Vector3(0,.79,0),Vector3(1.06,.09,2.79),Color("eab66a"))
	for side in [-1,1]:
		for j in 4:
			for y: float in [.58,1.03]:
				add_box(surface,Vector3(side*.524,y,(j-1.5)*.65),Vector3(.025,.29,.55),Color("214858"))
		for z: float in [-.89,.89]:
			add_box(surface,Vector3(side*.49,.19,z),Vector3(.12,.32,.40),Color("273638"))
	for z: float in [-1.39,1.39]:
		add_box(surface,Vector3(0,1.02,z),Vector3(.85,.33,.03),Color("28505b"))
		add_box(surface,Vector3(0,.62,z),Vector3(.83,.27,.03),Color("42626a"))
	for side in [-1,1]:
		add_box(surface,Vector3(side*.38,.34,-1.40),Vector3(.16,.10,.035),Color("ffdd87"))
	# Two parallel avenue crossings and rounded bends, all at street level.
	var corners := [Vector3(-15.1,-11.82,-36.1),Vector3(8.1,-11.82,-36.1),
		Vector3(8.1,-11.82,8.1),Vector3(-15.1,-11.82,8.1)]
	for i in 4:
		var corner: Vector3 = corners[i]
		var incoming: Vector3 = corners[(i+3)%4].direction_to(corner)
		var outgoing: Vector3 = corner.direction_to(corners[(i+1)%4])
		route.add_point(corner-incoming*2.,Vector3.ZERO,incoming*1.10)
		route.add_point(corner+outgoing*2.,-outgoing*1.10,Vector3.ZERO)
	route.add_point(route.get_point_position(0))
	var placements: Array[Transform3D] = [Transform3D.IDENTITY,Transform3D.IDENTITY,Transform3D.IDENTITY]
	buses = instances(surface,placements)
	advance(0.)

func advance(time: float) -> void:
	cable.advance(time)
	flock.advance(time)
	if wind.shader: wind.set_shader_parameter("wind_clock",time)
	if lanterns and lanterns.visible: lanterns.advance(time)
	var length := route.get_baked_length()
	for i in buses.instance_count:
		var at := fposmod(10.+time*2.4+i*length/3.,length)
		var pose := route.sample_baked_with_rotation(at,true)
		buses.set_instance_transform(i,pose)

# A single instanced mesh per roof type. Never put scenery on playable roofs.
func roof_detail(roof: Vector3, address: Vector2i) -> void:
	var pose := Transform3D(Basis(Vector3.UP,posmod(address.x,4)*PI*.5),roof)
	var kind := posmod(3*address.x + address.y*7 + address.x*address.y,11)
	if kind<3:
		water_towers.append(pose)
	elif kind<6:
		roof_gardens.append(pose)

# Market pavilions use the actual neighbouring roof heights. One batched
# surface includes the supports, alternating canvas, counter and crates.
func market_stalls() -> void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron:=Color("384453")
	for x: float in [-2.12,2.12]:
		for z: float in [-1.2,1.2]:
			add_box(surface,Vector3(x,.94,z),Vector3(.105,2.42,.105),iron)
		add_box(surface,Vector3(x,2.10,0),Vector3(.10,.11,3.1),iron)
	add_box(surface,Vector3(0,.35,1.08),Vector3(4.42,.73,.70),Color("2b665f"))
	for i in 11:
		var x:=(i-5)*.43
		var tint:=Color("a44731") if i%2==0 else Color("bd9b72")
		for side: float in [-1.,1.]:
			add_box(surface,Vector3(x,2.36,.82*side),Vector3(.43,.065,1.72),tint,side*.27)
			add_box(surface,Vector3(x,2.0,1.63*side),Vector3(.43,.26,.05),tint)
			add_box(surface,Vector3(x,1.94,1.66*side),Vector3(.43,.036,.018),Color("c68c54"))
		if i%2==1:
			add_box(surface,Vector3(x,.79,1.14),Vector3(.80,.16,.65),Color("944b2f"))
			add_box(surface,Vector3(x,.94,1.14),Vector3(.73,.19,.53),Color("ed9825") if i%4==1 else Color("6ba042"))
	instances(surface,markets)

func laundry_lines() -> void:
	var posts:=SurfaceTool.new()
	var fabric:=SurfaceTool.new()
	posts.begin(Mesh.PRIMITIVE_TRIANGLES)
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	var colours:=[Color("f9edd0"),Color("078986"),Color("ffc242"),Color("e35038"),Color("a6d8dd")]
	for anchor: Vector3 in drying_roofs:
		var top:=anchor+Vector3.UP*3.35
		for end: float in [-2.55,2.55]:
			add_box(posts,top+Vector3(end,-1.91,0),Vector3(.092,4.12,.092),Color("3e5059"))
		add_box(posts,top,Vector3(5.2,.045,.045),Color("44494f"))
		for index in 5:
			var x:=(index-2)*.96
			var drop:=1.10+.29*(index%3)
			var centre:=top+Vector3(x,0,.015)
			for side: float in [-.32,.32]:
				add_box(posts,centre+Vector3(side,0,.01),Vector3(.055,.17,.08),Color("de9844"))
			# Strips have intermediate vertices so the free edge can bend.
			for column in 8:
				for row in 4:
					for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
						var uv:=(Vector2(column,row)+corner)/Vector2(8,4)
						fabric.set_uv(uv)
						fabric.set_color(colours[index])
						fabric.set_normal(Vector3.BACK)
						fabric.add_vertex(centre+Vector3((uv.x-.5)*.85,-uv.y*drop,.045*sin(uv.x*13.)))
	instances(posts,[Transform3D.IDENTITY])
	fabric.index()
	var sheets:=MeshInstance3D.new()
	sheets.name="LaundryLines"
	sheets.mesh=fabric.commit()
	sheets.extra_cull_margin=.75
	sheets.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wind.shader=preload("res://game/harbour_cloth.gdshader")
	wind.set_shader_parameter("linen",preload("res://assets/surfaces/linen.webp"))
	sheets.material_override=wind
	add_child(sheets)

func finish_roofs() -> void:
	market_stalls()
	laundry_lines()
	var steel := Color("324555")
	var tank := SurfaceTool.new()
	tank.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x: float in [-.63,.63]:
		for z: float in [-.63,.63]:
			add_box(tank,Vector3(x,.07,z),Vector3(.16,1.8,.16),steel)
	add_box(tank,Vector3(0,.93,0),Vector3(1.9,.15,1.9),steel)
	add_box(tank,Vector3(0,1.71,0),Vector3(1.65,1.48,1.65),Color("994a42"))
	for y: float in [1.10,2.28]:
		add_box(tank,Vector3(0,y,0),Vector3(1.68,.14,1.68),Color("b9856a"))
	add_box(tank,Vector3(0,2.48,0),Vector3(1.84,.12,1.84),Color("375666"))
	add_box(tank,Vector3(.9,1.22,.12),Vector3(.1,2.65,.1),steel)
	optional_detail.append(instances(tank,water_towers))

	var garden := SurfaceTool.new()
	garden.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Lightweight louvred pergolas with canvas, in the same colour family as the shops.
	for x: float in [-1.7,1.7]:
		for z: float in [-.95,.95]:
			add_box(garden,Vector3(x,.37,z),Vector3(.11,2.05,.11),steel)
	for i in 9:
		add_box(garden,Vector3((i-4)*.43,1.40,0),Vector3(.425,.11,2.45),
			Color("268c89") if i%2==0 else Color("f9d79f"),-.075)
	add_box(garden,Vector3(0,.04,.76),Vector3(3.,.7,.65),Color("b86949"))
	for i in 5:
		add_box(garden,Vector3((i-2)*.58,.46,.76),Vector3(.53,.45+.25*(i%2),.52),Color("2e7867"))
	optional_detail.append(instances(garden,roof_gardens))

func detail_level(level: int) -> void:
	detail=level
	if lanterns: lanterns.detail_level(level)
	# Remove whole optional roof installations, never playable scenery.
	for group in optional_detail:
		group.visible_instance_count=roundi(group.instance_count*(1.-.33*level))

func set_night(enabled: bool) -> void:
	cable.finish.set_shader_parameter("night",enabled)
	# Keep distant striped canopies below the brightness of playable objects.
	paint.albedo_color=Color("8b97b3") if enabled else Color.WHITE
	crossing.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED if enabled else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	if enabled and not lanterns:
		lanterns=Lanterns.new()
		add_child(lanterns)
		lanterns.detail_level(detail)
	if lanterns:
		lanterns.visible=enabled
		var clock: Variant=wind.get_shader_parameter("wind_clock")
		if enabled: lanterns.advance(clock if clock is float else 0.)

# The harbour crossing is one static mesh, with no physics or shadow pass.
func harbour_bridge() -> void:
	var span := SurfaceTool.new()
	span.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pier := Color("874954")
	var lacquer := Color("f46541")
	var cable := Color("ffe6bb")
	add_box(span,Vector3(0,4.,0),Vector3(136.,1.25,3.2),pier)
	add_box(span,Vector3(0,4.7,0),Vector3(136.,.36,3.3),lacquer)
	for x in [-56,-32,0,32,56]:
		add_box(span,Vector3(x,-4.2,0),Vector3(1.55,16.,2.45),pier)
	for x in [-32,32]:
		for side in [-1,1]:
			add_box(span,Vector3(x,14.,side*1.32),Vector3(1.35,23.,.88),lacquer)
		for y in [11,22,25]:
			add_box(span,Vector3(x,y,0),Vector3(1.45,.8,3.62),pier)
		add_box(span,Vector3(x,25.7,0),Vector3(.85,.65,1.),cable)
		for side: int in [-1,1]:
			for i in range(1,7):
				var rise := 9.+1.6*i
				var run := 4.4*i*side
				var centre := Vector3(x+run*.5,4.8+rise*.5,.76)
				add_box(span,centre,Vector3(.19,Vector2(run,rise).length(),.19),cable,0.,atan2(run,rise))
	# A moored double-deck ferry in the gap. Its waterline meets the harbour
	# surface at -12.18 m. Share the one bridge draw instead of another pass.
	var hull := Vector3(18,-12.1,12)
	add_box(span,hull,Vector3(10.6,1.26,3.3),Color("244261"))
	add_box(span,hull+Vector3.UP*.82,Vector3(10.5,.44,3.3),lacquer)
	for level in 2:
		var cabin := hull+Vector3(.45,1.52+level*1.05,0)
		add_box(span,cabin,Vector3(8.-level,1.,2.85),Color("276077"))
		add_box(span,cabin+Vector3.UP*.43,Vector3(8.6-level,.22,3.10),cable)
		for i in range(-3,4):
			add_box(span,cabin+Vector3.RIGHT*i,Vector3(.12,.93,2.9),cable)
	add_box(span,hull+Vector3(-1.9,3.65,0),Vector3(.94,1.45,1.15),lacquer)
	instances(span,[Transform3D(Basis.IDENTITY,Vector3(-16,0,-83))],crossing)

func _ready() -> void:
	harbour_bridge()
	add_child(cable)
	cable.build(get_parent())
	add_child(flock)
	flock.build(get_parent())
	build_shops()
	build_trees()
	build_buses()
