extends Node3D

# The upper face of each load-bearing deck sits at local y=0. Smaller fittings
# are visual. Imported props get their collision directly from their visible mesh.
var materials := {}
var palette_finishes: Dictionary[Vector2,StandardMaterial3D]={}
var model_finishes: Array[Material]=[]
var media:=preload("res://game/rooftop_media.gd").new()
const Trim=preload("res://game/painted_trim.gd")
var bevel_meshes := {}
var trim_meshes := {}
var scanned_finishes: Array[ShaderMaterial]=[]

func material(tint: String) -> StandardMaterial3D:
	if not materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mat.roughness = .82
		# Brushed brass, zinc and powder-coated steel catch a broad highlight.
		if tint in ["d5a24e","e7bc69","e3b565","dfba6b","e4a842","edbd5f","b68142"]:
			mat.metallic = .56
			mat.roughness = .37
		elif tint in ["b8c6c0","a8b9b2","c7ccbb","aebcb8","adbac0","435457","5c6c6b","735444"]:
			mat.metallic = .46
			mat.roughness = .49
		materials[tint] = mat
	return materials[tint]

# Preserve the model and collider while giving the broad working faces their finish.
func surface_scan(part: MeshInstance3D, texture: Texture2D, tile: float, roughness: float, relief: float, buttoned := false) -> void:
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://game/upholstery_wood.gdshader")
	finish.set_shader_parameter("scan",texture)
	finish.set_shader_parameter("dye",(part.material_override as StandardMaterial3D).albedo_color)
	finish.set_shader_parameter("metres_per_tile",tile)
	finish.set_shader_parameter("matte",roughness)
	finish.set_shader_parameter("relief",relief)
	finish.set_shader_parameter("buttoned",buttoned)
	scanned_finishes.append(finish)
	part.material_override = finish

# Paint directly on the meshed top. No separate coplanar decal or depth bias.
func print_face(part: MeshInstance3D, transfer: Texture2D) -> void:
	var face:=part.get_aabb().size
	var finish:=part.material_override as ShaderMaterial
	finish.set_shader_parameter("transfer",transfer)
	finish.set_shader_parameter("print_scale",Vector2(1./face.x,1./face.z))

func piece(parent: Node3D, mesh: Mesh, pos: Vector3, tint: String) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material(tint)
	parent.add_child(item)
	item.position = pos
	return item

func box(parent: Node3D, pos: Vector3, size: Vector3, tint: String, bevel := 0.035) -> MeshInstance3D:
	var key := Vector4(size.x,size.y,size.z,bevel)
	if not bevel_meshes.has(key):
		bevel_meshes[key] = rounded_box(size,bevel)
	return piece(parent,bevel_meshes[key],pos,tint)

# Thin paint and facade strips only need one bevel segment at play distance.
func trim_box(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	if not trim_meshes.has(size):
		trim_meshes[size] = rounded_box(size,.035,false)
	return piece(parent,trim_meshes[size],pos,tint)

# For fixed trim on a single prop, keep one mesh per shared finish. Labels,
# custom shaders and collision shapes keep their own nodes and coordinates.
func batch_static_trim(parent: Node3D) -> void:
	var by_material := {}
	for child in parent.get_children():
		var part := child as MeshInstance3D
		if not part or not part.material_override is StandardMaterial3D: continue
		if part.get_child_count() or not part.mesh or part.mesh.get_surface_count() != 1: continue
		var finish := part.material_override
		if not by_material.has(finish): by_material[finish] = []
		by_material[finish].append(part)
	for finish: Material in by_material:
		var pieces: Array = by_material[finish]
		if pieces.size() < 3: continue
		var shadow_mode: GeometryInstance3D.ShadowCastingSetting = pieces[0].cast_shadow
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in pieces:
			surface.append_from(part.mesh,0,part.transform)
			part.free()
		var trim := MeshInstance3D.new()
		trim.mesh = surface.commit()
		trim.material_override = finish
		trim.cast_shadow = shadow_mode
		parent.add_child(trim)

# Combine only rigid, opaque palette pieces on the same support. Run after
# mobile shadow selection so even a tiny piece keeps its original cast mode.
func batch_rigid_colours(parent: Node3D, moving: MeshInstance3D=null, by_height:=false) -> void:
	var groups:={}
	for child in parent.get_children():
		var part:=child as MeshInstance3D
		if not part or part==moving or part.get_child_count() or not part.visible: continue
		if not part.mesh or part.mesh.get_surface_count()!=1 or not part.basis.is_conformal(): continue
		if part.visibility_range_end or part.material_overlay: continue
		var finish:=part.material_override as StandardMaterial3D
		if not finish or materials.find_key(finish)==null: continue
		var level:=floorf((part.transform*part.get_aabb().get_center()).y) if by_height else 0.
		var key:=Vector4(finish.metallic,finish.roughness,part.cast_shadow,level)
		if not groups.has(key): groups[key]=[]
		groups[key].append(part)
	for pieces: Array in groups.values():
		if pieces.size()<2: continue
		var first: MeshInstance3D=pieces[0]
		var original:=first.material_override as StandardMaterial3D
		var finish_key:=Vector2(original.metallic,original.roughness)
		if not palette_finishes.has(finish_key):
			var paint:=original.duplicate() as StandardMaterial3D
			paint.albedo_color=Color.WHITE
			paint.vertex_color_use_as_albedo=true
			paint.vertex_color_is_srgb=true
			palette_finishes[finish_key]=paint
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var colours:=PackedColorArray()
		for part: MeshInstance3D in pieces:
			surface.append_from(part.mesh,0,part.transform)
			var tint:=PackedColorArray()
			tint.resize(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size())
			tint.fill(part.material_override.albedo_color)
			colours.append_array(tint)
		var arrays:=surface.commit_to_arrays()
		arrays[Mesh.ARRAY_COLOR]=colours
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var trim:=MeshInstance3D.new()
		trim.mesh=mesh
		trim.material_override=palette_finishes[finish_key]
		trim.cast_shadow=first.cast_shadow
		parent.add_child(trim)
		for part: MeshInstance3D in pieces: part.free()

func rounded_box(size: Vector3, radius: float, smooth_bevel := true) -> ArrayMesh:
	var half := size / 2
	var r := minf(radius,minf(half.x,minf(half.y,half.z))*0.87)
	var inner := half - Vector3.ONE*r
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in 3:
		var u := (face+1)%3
		var v := (face+2)%3
		var us := [-half[u],-inner[u]-r*.55,-inner[u],inner[u],inner[u]+r*.55,half[u]]
		var vs := [-half[v],-inner[v]-r*.55,-inner[v],inner[v],inner[v]+r*.55,half[v]]
		if not smooth_bevel:
			us = [-half[u],-inner[u],inner[u],half[u]]
			vs = [-half[v],-inner[v],inner[v],half[v]]
		for sign_value in [-1,1]:
			var order := [0,1,3,0,3,2] if sign_value < 0 else [0,3,1,0,2,3]
			for i in us.size()-1:
				for j in vs.size()-1:
					for corner: int in order:
						var p := Vector3.ZERO
						p[face] = sign_value*half[face]
						p[u] = us[i+(corner%2)]
						p[v] = vs[j+(corner>>1)]
						var core := p.clamp(-inner,inner)
						var normal := (p-core).normalized()
						st.set_normal(normal)
						st.add_vertex(core+normal*r)
	st.index()
	return st.commit()

func cone(parent: Node3D, pos: Vector3, h: float, lower: float, upper: float, tint: String, sides := 32) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.height = h
	mesh.bottom_radius = lower
	mesh.top_radius = upper
	mesh.radial_segments = sides
	mesh.rings = 0
	return piece(parent,mesh,pos,tint)

func tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint: String) -> void:
	var item := cone(parent,(a+b)/2,a.distance_to(b),radius,radius,tint,12)
	item.quaternion = Quaternion(Vector3.UP,a.direction_to(b))

func rim(parent: Node3D, p: Vector3, radius: float, width: float, tint: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius
	mesh.rings = 48
	mesh.ring_segments = 6
	return piece(parent,mesh,p,tint)

func label(parent: Node3D, p: Vector3, words: String, height: float, tint: String, flat := false) -> Label3D:
	var text := Label3D.new()
	text.text = words
	text.font_size = 48
	text.outline_size = 0
	text.pixel_size = height/48
	text.modulate = Color(tint)
	text.double_sided = false
	text.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	parent.add_child(text)
	text.position = p
	if flat: text.rotation.x = -PI/2
	return text

func solid(body: StaticBody3D, p: Vector3, size: Vector3, tint: String, bevel := 0.06, yaw := 0.) -> MeshInstance3D:
	var item := box(body,p,size,tint,bevel)
	item.rotation.y=yaw
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	hit.shape = shape
	body.add_child(hit)
	hit.position = p
	hit.rotation.y=yaw
	return item

func deck(body: StaticBody3D, size: Vector3, tint: String, bevel := 0.06) -> MeshInstance3D:
	return solid(body,Vector3.DOWN*size.y/2,size,tint,bevel)

func wheels(body: Node3D, span: Vector2, y: float, r: float, tint: String) -> void:
	for a in [-1,1]:
		tube(body,Vector3(-span.x,y,a*span.y),Vector3(span.x,y,a*span.y),r*0.25,"797f7c")
		for b in [-1,1]:
			var p := Vector3(b*span.x,y,a*span.y)
			cone(body,p,r*0.85,r,r,tint,20).rotation.z = PI/2
			cone(body,p+Vector3.RIGHT*b*r*0.44,0.025,r*0.43,r*0.43,"49535a",16).rotation.z = PI/2

func tufted_seat(size: Vector3) -> ArrayMesh:
	var blank := BoxMesh.new()
	blank.size = size
	blank.subdivide_width = 34
	blank.subdivide_depth = 26
	blank.subdivide_height = 3
	var data := blank.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var core := size*.5 - Vector3(.19,.12,.19)
	for i in vertices.size():
		var p := vertices[i]
		var centre := p.clamp(-core,core)
		var normal := (p-centre).normalized()
		p = centre + normal*Vector3(.19,.12,.19)
		# Sink each fabric-covered button and let the padded lip roll down
		# towards the piping. Keep the crown at the collision surface.
		if normal.y > .7:
			var button := Vector2(clampf(roundf(p.x/.74),-1.,1.)*.74,.49 if p.z>=0. else -.49)
			var offset := Vector2(p.x,p.z)-button
			var hollow := .052*exp(-offset.length_squared()/.035)
			p.y -= hollow
			normal = (normal-Vector3(offset.x,0,offset.y)*(2.*hollow/.035)).normalized()
		vertices[i] = p
		normals[i] = normal
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	var cushion := ArrayMesh.new()
	cushion.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return cushion

func footstool(b: StaticBody3D) -> void:
	# One upholstered cushion, with a darker piping seam and four tapered feet.
	var linen := preload("res://assets/surfaces/linen.webp")
	var size := Vector3(3.14,.33,2.34)
	var cushion := deck(b,size,"18a497",.16)
	cushion.mesh = tufted_seat(size)
	surface_scan(cushion,linen,1.25,.97,.58,true)
	box(b,Vector3.DOWN*.35,Vector3(3.04,.14,2.24),"215e58",.065)
	surface_scan(box(b,Vector3.DOWN*.46,Vector3(2.87,.21,2.09),"386e63",.095),linen,.52,.97,.58)
	for x: float in [-1.19,1.19]:
		for z: float in [-.82,.82]:
			cone(b,Vector3(x,-.70,z),.34,.092,.14,"9c714a",16)
	for x: float in [-.74,0.,.74]:
		for z: float in [-.49,.49]:
			cone(b,Vector3(x,-.037,z),.016,.055,.047,"e3b565",16)

func coffee_table(b: StaticBody3D) -> void:
	var walnut := preload("res://assets/surfaces/walnut.webp")
	var table:=deck(b,Vector3(3.12,.19,2.87),"ad6745",.095)
	table.name="InlaidWalnut"
	surface_scan(table,walnut,2.85,.68,.46)
	print_face(table,preload("res://assets/surfaces/marquetry.svg"))
	box(b,Vector3(0,-.17,0),Vector3(2.98,.15,2.68),"533d32")
	# The pull-out tray beneath the far edge still catches a missed lift.
	surface_scan(solid(b,Vector3(.74,-.17,-1.79),Vector3(1.60,.13,.86),"ae8058",.045),walnut,2.85,.73,.46)
	for x in [-1,1]:
		for z in [-1,1]:
			tube(b,Vector3(x*1.19,-.18,z*1.05),Vector3(x*1.40,-1.36,z*1.23),.085,"6c4435")
	var sleeve:=box(b,Vector3(-1.14,.039,.48),Vector3(.69,.066,.83),"1451be")
	sleeve.rotation.y=-.16
	var print_ink:=ShaderMaterial.new()
	print_ink.shader=preload("res://game/night_drive.gdshader")
	print_ink.set_shader_parameter("sleeve",true)
	sleeve.material_override=print_ink
	label(b,Vector3(-1.16,.078,.62),"NIGHT DRIVE",.082,"fff0c7",true).rotation.y=-.16

func television(b: StaticBody3D) -> void:
	surface_scan(deck(b,Vector3(3.15,2.05,1.91),"92694a",.15),preload("res://assets/surfaces/walnut.webp"),2.25,.72,.38)
	box(b,Vector3(0,-1.02,0.91),Vector3(3.0,1.91,0.28),"393e42",0.13)
	var glass:=box(b,Vector3(-.28,-1.,1.055),Vector3(2.14,1.48,.18),"93b5aa",.17)
	media.install(b,glass)
	var trim:=Trim.new(self)
	trim.block(Vector3(-.28,-1.,1.039),Vector3(2.24,1.58,.084),"ac8153",.042)
	for j in 2:
		var centre:=Vector3(1.13,-.51-j*.47,1.051)
		trim.rod(centre,centre+Vector3.BACK*.028,.205,"151d2c")
		trim.rod(centre,centre+Vector3.BACK*.119,.16,"ffc375")
		trim.rod(centre+Vector3.BACK*.119,centre+Vector3.BACK*.138,.123,"724d38")
		trim.block(centre+Vector3.BACK*.149,Vector3(.042,.24,.031),"ffe9b7",.012,.53-j*1.17)
	trim.rod(Vector3(1.13,-1.26,1.05),Vector3(1.13,-1.26,1.079),.041,"52ffca",.92)
	for j in 6:
		trim.block(Vector3(1.11,-1.39-j*.056,1.06),Vector3(.43,.022,.025),"d0b489")
	trim.attach(b,"Tuner")
	for j in 8:
		box(b,Vector3(0.94+j*0.063,0.007,-0.39),Vector3(0.028,0.012,0.63),"614f46")

func suitcase(b: StaticBody3D) -> void:
	surface_scan(deck(b,Vector3(3.7,.87,2.50),"a56b46",.16),preload("res://assets/surfaces/hide.webp"),1.72,.76,.48)
	box(b,Vector3(0,-0.39,0),Vector3(3.72,0.055,2.52),"6a4332",0.14)
	for x in [-1,1]:
		box(b,Vector3(x*1.11,-0.421,0),Vector3(0.20,0.90,2.53),"664535",0.065)
		box(b,Vector3(x*1.11,-0.32,1.29),Vector3(0.25,0.22,0.07),"e3b565")
	tube(b,Vector3(-0.34,-0.51,1.26),Vector3(-0.34,-0.51,1.48),0.059,"5c4034")
	tube(b,Vector3(0.34,-0.51,1.26),Vector3(0.34,-0.51,1.48),0.059,"5c4034")
	tube(b,Vector3(-0.34,-0.51,1.48),Vector3(0.34,-0.51,1.48),0.078,"523b32")
	box(b,Vector3(-0.44,0.011,0.42),Vector3(0.94,0.016,.52),"e3c58b").rotation.y=-.16
	label(b,Vector3(-0.44,0.026,0.42),"MACAU",0.20,"586369",true).rotation.y=-.16
	var trim:=Trim.new(self)
	for x in [-1,1]:
		for z in [-1,1]:
			trim.block(Vector3(x*1.707,-.121,z*1.112),Vector3(.303,.26,.301),"c48945",.083)
			trim.rod(Vector3(x*1.697,.009,z*1.096),Vector3(x*1.697,.023,z*1.096),.039,"f9d695")
		trim.block(Vector3(x*1.11,-.37,1.332),Vector3(.079,.111,.022),"583a2d")
		for j in 13:
			trim.block(Vector3(x*1.152,.03,(j-6)*.173),Vector3(.015,.007,.071),"d4a870")
	# A printed harbour sunset sticker with two little sails.
	var badge:=Vector3(.45,.005,-.39)
	trim.rod(badge,badge+Vector3.UP*.012,.392,"fff1c0")
	trim.rod(badge+Vector3.UP*.012,badge+Vector3.UP*.018,.343,"0c7280")
	trim.rod(badge+Vector3(.094,.018,-.102),badge+Vector3(.094,.022,-.102),.145,"ff792e")
	for j in 4:
		trim.block(badge+Vector3(-.073,.027,-.117+j*.065),Vector3(.06*(j+1),.009,.05),"fff1c0")
	trim.block(badge+Vector3(0,.027,.162),Vector3(.427,.009,.042),"f4b454")
	trim.attach(b,"TravelStamps")

func cassette(b: StaticBody3D) -> void:
	deck(b,Vector3(3.80,0.31,2.22),"343940",0.13)
	var insert:=box(b,Vector3(0,0.016,-0.10),Vector3(3.30,0.037,1.66),"dfc698")
	surface_scan(insert,preload("res://assets/surfaces/linen.webp"),1.35,.82,.13)
	box(b,Vector3(0,0.045,-0.56),Vector3(3.23,0.023,0.29),"cb664c")
	box(b,Vector3(0,0.044,0.08),Vector3(2.53,0.03,0.68),"4e5350",0.08)
	var trim:=Trim.new(self)
	for x: float in [-.88,.88]:
		trim.rod(Vector3(0,.06,0),Vector3(0,.079,0),.291,"152031")
		trim.rod(Vector3(0,.079,0),Vector3(0,.088,0),.253,"efdfbb")
		trim.rod(Vector3(0,.088,0),Vector3(0,.092,0),.152,"152031")
		for j in 6:
			var dir:=Vector3.RIGHT.rotated(Vector3.UP,PI*j/3.)
			trim.rod(dir*.14+Vector3.UP*.09,dir*.14+Vector3.UP*.099,.035,"efdfbb")
			trim.rod(dir*.204+Vector3.UP*.088,dir*.204+Vector3.UP*.093,.026,"ab7058")
		var hub:=trim.attach(b,"TapeHubL" if x<0 else "TapeHubR")
		hub.position=Vector3(x,0,.08)
		media.reels.append(hub)
	trim.block(Vector3(0,.067,.08),Vector3(1.05,.02,.417),"1a2531")
	for j in 13:
		var thick:=.19 if j%3==0 else .079
		trim.block(Vector3((j-6)*.075,.08,.081),Vector3(.018,.009,thick),"ffe5af")
	for x in [-1,1]:
		for z in [-1,1]:
			var at:=Vector3(1.736*x,.002,.925*z)
			trim.rod(at,at+Vector3.UP*.016,.062,"c79c64")
			trim.block(at+Vector3.UP*.016,Vector3(.081,.009,.022),"4a3636")
		trim.block(Vector3(x*1.435,.044,.08),Vector3(.205,.019,.61),"0f9b9a")
	trim.attach(b,"TapeScale")
	label(b,Vector3(0,0.065,-0.57),"SIDE A    /    60",0.18,"fff0c9",true)

func speaker(b: StaticBody3D, top: Vector3) -> void:
	surface_scan(solid(b,top+Vector3.DOWN*.73,Vector3(2.48,1.46,2.40),"ac613a",.085),preload("res://assets/surfaces/walnut.webp"),2.1,.64,.41)
	box(b,top+Vector3(0,-.75,1.19),Vector3(2.31,1.30,.08),"383e3c",.045)
	for x: float in [-.55,.55]:
		var face:=top+Vector3(x,-.76,1.25)
		cone(b,face,.08,.48,.48,"232d30",28).rotation.x=PI/2
		cone(b,face+Vector3.BACK*.056,.07,.36,.22,"536264",24).rotation.x=PI/2
		cone(b,face+Vector3.BACK*.10,.06,.15,.11,"d2a75d",20).rotation.x=PI/2

func turntable(b: StaticBody3D) -> void:
	deck(b,Vector3(3.65,0.42,2.85),"a4513e",0.11)
	surface_scan(box(b,Vector3(0,-0.04,0),Vector3(3.50,.11,2.67),"b89060"),
		preload("res://assets/surfaces/walnut.webp"),3.2,.76,.32)
	# Brass inlay stays with the fixed cabinet while the circular tracks spin.
	for z: float in [-.72,0.,.72]:
		trim_box(b,Vector3(-1.69,.020,z),Vector3(.10,.009,.36),"dfba6b")
		trim_box(b,Vector3(1.07,.020,z),Vector3(.11,.009,.36),"dfba6b")
	batch_static_trim(b)
	tube(b,Vector3(1.40,.23,-0.91),Vector3(1.32,.24,0.52),.047,"b7c5c0")
	tube(b,Vector3(1.32,.24,0.52),Vector3(0.78,.18,0.77),.05,"bcc7c1")
	box(b,Vector3(.77,.16,.77),Vector3(.22,.12,.16),"403e3f")
	cone(b,Vector3(1.43,.05,1.03),.12,.105,.105,"554a43")

func skateboard(b: StaticBody3D) -> void:
	deck(b,Vector3(1.65,0.16,4.05),"b98452",0.19)
	surface_scan(box(b,Vector3(0,.010,0),Vector3(1.58,.040,3.95),"364655",0.18),preload("res://assets/surfaces/road.webp"),.92,.98,.37)
	for z in [-1,1]:
		box(b,Vector3(0,.133,z*1.98),Vector3(1.58,.15,.56),"cb7d46",0.17).rotation.x=-z*.42
		for x in [-.22,.22]: cone(b,Vector3(x,.038,z*1.18),.019,.045,.045,"c1bfab",12)
	wheels(b,Vector2(.65,1.16),-.35,.244,"dbab63")

const LENS_LAYER:=1<<19

func bollard(b: StaticBody3D) -> void:
	# A narrow cap, with a flared lip wide enough for one foot.
	cone(b,Vector3.DOWN*.12,.24,.53,.54,"b68142")
	var shaft:=cone(b,Vector3.DOWN*1.11,1.9,.39,.33,"365c61")
	var foot:=cone(b,Vector3.DOWN*2.12,.20,.66,.55,"ac814f")
	for j in 3: rim(b,Vector3.DOWN*(.45+j*.13),.40,.075,"a18865")
	var hit := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.height=.25
	cylinder.radius=.54
	hit.shape=cylinder
	b.add_child(hit)
	hit.position.y=-.125
	# The shaft and flared foot are in the sight line from the turntable,
	# but are not a landing, a handhold or a wall. Only the camera tests areas.
	var post:=Area3D.new()
	post.collision_layer=LENS_LAYER
	post.collision_mask=0
	post.monitoring=false
	post.monitorable=false
	b.add_child(post)
	for part: MeshInstance3D in [shaft,foot]:
		var metal:=part.mesh as CylinderMesh
		var shape:=CylinderShape3D.new()
		shape.height=metal.height
		shape.radius=maxf(metal.bottom_radius,metal.top_radius)
		var outline:=CollisionShape3D.new()
		outline.shape=shape
		outline.position=part.position
		post.add_child(outline)

const CONTAINER_SIZE:=Vector3(4.17,1.76,2.21)

func container(b: StaticBody3D) -> void:
	surface_scan(deck(b,CONTAINER_SIZE,"21787e"),preload("res://assets/surfaces/render.webp"),2.45,.58,.32)
	for j in 16:
		for z in [-1,1]: trim_box(b,Vector3((j-7.5)*.244,-.88,z*1.105),Vector3(.07,1.6,.08),"4f8989")
		trim_box(b,Vector3((j-7.5)*.244,0.016,0),Vector3(.065,.034,2.02),"5f9290")
	box(b,Vector3(-.87,-.80,1.16),Vector3(1.9,.61,.05),"315e62")
	label(b,Vector3(-.87,-.80,1.2),"PORT  07",.27,"e5d4aa")
	batch_static_trim(b)

func reel_section(body: StaticBody3D, center: Vector3, radius: float, length: float, tint: String) -> void:
	var wheel := cone(body,center,length,radius,radius,tint,48)
	wheel.rotation.z=PI/2
	# Match the 48 visible facets. A horizontal cylinder against the
	# upright boot can eject it along the axle on a shallow side contact.
	var collider := CollisionShape3D.new()
	collider.shape=wheel.mesh.create_trimesh_shape()
	body.add_child(collider)
	collider.transform=wheel.transform

func cable_reel(b: StaticBody3D) -> void:
	b.set_meta("reel_exit",true)
	var axle := Vector3.DOWN*1.08
	reel_section(b,axle,1.08,2.48,"435457")
	for side in [-1,1]:
		reel_section(b,axle+Vector3.RIGHT*side*1.23,1.24,.17,"b38a5d")
		cone(b,axle+Vector3.RIGHT*side*1.33,.06,.22,.22,"77614e").rotation.z=PI/2
	for i in 10:
		rim(b,axle+Vector3.RIGHT*(i-4.5)*.22,1.09,.043,"5c6c6b").rotation.z=PI/2

const LANE_HALF_WIDTH:=.55
const LANE_HALF_DEPTH:=.285

func girder(b: StaticBody3D) -> void:
	surface_scan(deck(b,Vector3(4.55,.16,.76),"e36934"),preload("res://assets/surfaces/render.webp"),1.7,.57,.35)
	box(b,Vector3(0,-.54,0),Vector3(4.52,.83,.17),"ad5134")
	box(b,Vector3(0,-.98,0),Vector3(4.55,.16,.76),"cb7949")
	for x in [-1.82,-1.36,1.36,1.82]:
		for z in [-.23,.23]: cone(b,Vector3(x,.025,z),.05,.087,.087,"735444",6)
	# Paint the actual timing lane on the metal, leaving the beam as narrow
	# as before. The same dimensions are used at the first boot contact.
	trim_box(b,Vector3(0,.004,0),Vector3(LANE_HALF_WIDTH*2.,.008,LANE_HALF_DEPTH*2.),"ffcf36")
	for side: float in [-1.,1.]:
		var stripe:=trim_box(b,Vector3(side*.16,.011,0),Vector3(.358,.008,.075),"193650")
		stripe.rotation.y=side*.45
		for i in 3:
			var mark:=trim_box(b,Vector3(side*(.667+i*.17),.005,0),Vector3(.084,.012,.52),"ffe1a2")
			mark.rotation.y=.32*side
	batch_static_trim(b)

# The last 54 mm on each side is sealing tape over a turned-down edge.
# The visible cardboard and the static collision use the very same faces.
const PARCEL_EDGE:=1.096
const PARCEL_SPAN:=1.15
const PARCEL_DEPTH:=.68

func parcel(b: StaticBody3D) -> void:
	var fold:=-PARCEL_EDGE*PARCEL_DEPTH/PARCEL_SPAN
	var points:=PackedVector3Array()
	for x: float in [-1.70,1.70]:
		points.append_array(PackedVector3Array([
			Vector3(x,-PARCEL_DEPTH,-PARCEL_EDGE),Vector3(x,fold,-PARCEL_EDGE),
			Vector3(x,0,0),Vector3(x,fold,PARCEL_EDGE),Vector3(x,-PARCEL_DEPTH,PARCEL_EDGE)]))
	var faces:=[]
	for i in 5:
		var j:=(i+1)%5
		faces.append([i,i+5,j])
		faces.append([j,i+5,j+5])
	for end: int in [0,5]:
		faces.append([end,end+1,end+2])
		faces.append([end,end+2,end+4])
		faces.append([end+2,end+3,end+4])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inside := Vector3(0,-.45,0)
	for face in faces:
		var a := points[face[0]]
		var c := points[face[1]]
		var d := points[face[2]]
		var n := (d-a).cross(c-a).normalized()
		if n.dot((a+c+d)/3-inside)<0.0:
			var tmp:=d
			d=c
			c=tmp
			n=-n
		for vertex in [a,c,d]:
			st.set_normal(n)
			st.add_vertex(vertex)
	# A convex solver can eject the cylindrical boot down this slope.
	# Use the folded mesh so a grazing toe still slips past the steep seam.
	var cardboard:=st.commit()
	piece(b,cardboard,Vector3.ZERO,"cda477")
	var hit:=CollisionShape3D.new()
	hit.shape=cardboard.create_trimesh_shape()
	b.add_child(hit)
	var slope:=atan(PARCEL_DEPTH/PARCEL_SPAN)
	for side in [-1,1]:
		var band := box(b,Vector3(.62,-.327,side*.575),Vector3(.23,.018,1.33),"ad8552",.004)
		band.rotation.x=side*slope
	var tag := box(b,Vector3(-.64,-.286,.52),Vector3(.88,.02,.47),"e9dbbf",.008)
	tag.rotation.x=slope
	label(tag,Vector3(0,.012,0),"AIR MAIL",.145,"825440",true)
