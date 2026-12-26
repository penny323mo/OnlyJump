extends "res://game/props.gd"

# Position is the crown or usable centre of each object. Lower rises and
# shorter approaches on narrow objects fit the standing and running arcs.
const ROUTE := [
	Vector3(0,0,-1.24),Vector3(0,.52,-3.66),Vector3(-1.15,1.34,-6.55),
	Vector3(-4.63,2.10,-5.63),Vector3(-5.93,2.94,-8.45),Vector3(-4.28,3.78,-10.91),
	Vector3(-.27,4.68,-11.30),Vector3(3.90,5.52,-13.89),Vector3(2.09,6.46,-17.87),
	Vector3(-2.12,7.35,-17.33),Vector3(-4.70,8.26,-20.42),Vector3(-1.72,9.22,-23.25),
	Vector3(2.42,10.16,-22.70),Vector3(5.12,11.03,-19.68),Vector3(7.88,11.88,-21.47),
	Vector3(10.95,12.80,-18.56),Vector3(9.42,13.72,-14.90),Vector3(5.62,14.64,-15.55),
	Vector3(3.04,15.55,-12.38),Vector3(-.65,16.38,-10.65),Vector3(-3.95,17.16,-8.72),
	Vector3(-7.0,18.06,-10.52),Vector3(-10.27,18.87,-8.46),Vector3(-10.62,19.72,-4.90),
	Vector3(-8.82,20.65,-1.10)
]
const Branches = preload("res://game/branch_routes.gd")
const Fittings = preload("res://game/depot_fittings.gd")
var branches := Branches.new()
var pickups := preload("res://game/pickups.gd").new()
var lost_property := preload("res://game/lost_property.gd").new()
var street_life := preload("res://game/street_life.gd").new()
var district_materials: Array[ShaderMaterial]=[]
var concrete:=ShaderMaterial.new()
var windscreen:=ShaderMaterial.new()
var aerial: MeshInstance3D
var keys:=preload("res://game/playable_keyboard.gd").new()
var platter:=preload("res://game/record_platter.gd").new()
const LAUNDRY_START := 18
const CHECKPOINTS := [6,12,18,24]
# The speaker beside the stereo is the first foothold from the cassette.
const SPEAKER_TOP := Vector3(-2.55,0,-.48)
const PREVIOUS_HEIGHTS := [0.,1.35,3.05,4.95,7.05,9.1,11.25,13.5,15.75,17.95,20.25,22.65,25.,27.1,29.25,31.45,33.65,35.85,38.]
const NAMES := ["士多天台","絲絨腳凳","木茶几","膽機電視","皮喼","波鞋鞋底","錄音帶","手提音響","黑膠唱盤","電子琴","古董相機","滑板","玩具跑車","碼頭繫纜柱","貨櫃","橫放電纜轆","吊臂鋼樑","三角形郵筒紙盒","失物招領枱","熨衫板","木衣夾","滾筒洗衣機","晾衫架","鋁摺梯","天台太陽傘"]
const SHOE = preload("res://assets/props/sneaker.glb")
const STEREO = preload("res://assets/props/boombox.glb")
const CAMERA = preload("res://assets/props/camera.glb")
const CAMERA_ANGLE := 30.
const CAMERA_BODY_FRONT := .70
const Climber = preload("res://game/climber.gd")
const CAR = preload("res://assets/props/car.glb")
var detailed_props: Array[RID] = []
const CITY := [preload("res://assets/city/building-small-a.glb"),preload("res://assets/city/building-small-c.glb"),preload("res://assets/city/building-small-d.glb"),preload("res://assets/city/building-garage.glb")]
const ROAD = preload("res://assets/city/road-straight-lightposts.glb")
const CROSSING = preload("res://assets/city/road-intersection.glb")

func _ready() -> void:
	windscreen.shader=preload("res://game/harbour_glass.gdshader")
	var laundry := preload("res://game/laundry.gd").new(self)
	var fittings:=Fittings.new(self)
	for index in ROUTE.size():
		var body := StaticBody3D.new()
		body.set_meta("ledge",index)
		add_child(body)
		body.position = ROUTE[index]
		match index:
			0:
				# Keep a short run-up from spawn, with clear air beyond the roof lip.
				body.position=Vector3(.65,0,.52)
				rooftop(body)
			1: footstool(body)
			2:
				coffee_table(body)
				batch_static_trim(body)
			3:
				television(body)
				batch_static_trim(body)
				var base:=Vector3(.22,.02,-.76)
				box(body,base,Vector3(.44,.08,.22),"484e52")
				for x: float in [-.14,.14]:
					tube(body,base+Vector3.RIGHT*x,base+Vector3(x*.6,1.39,-.14),.027,"adbac0")
				aerial=rim(body,base+Vector3(0,1.63,-.14),.29,.068,"e4a842")
				aerial.rotation.x=PI/2
			4:
				suitcase(body)
				batch_static_trim(body)
			5: model_prop(body,SHOE,3.50,Vector3(0,170,180))
			6:
				cassette(body)
				batch_static_trim(body)
			7:
				model_prop(body,STEREO,3.8,Vector3(0,-85,0))
				speaker(body,SPEAKER_TOP)
			8:
				turntable(body)
				body.add_child(platter)
				platter.build(self)
			9:
				body.add_child(keys)
				keys.build(self,body)
			10: model_prop(body,CAMERA,3.1,Vector3(0,CAMERA_ANGLE,0))
			11: skateboard(body)
			12: model_prop(body,CAR,4.05,Vector3(0,28,0))
			13: bollard(body)
			14: container(body)
			15:
				body.rotation.y=deg_to_rad(70)
				cable_reel(body)
			16: girder(body)
			17: parcel(body)
			18: finish_counter(body)
			19:
				body.rotation.y=deg_to_rad(26)
				laundry.ironing_board(body)
			20:
				body.rotation.y=deg_to_rad(18)
				laundry.clothes_peg(body)
			21:
				body.rotation.y=deg_to_rad(28)
				laundry.washer(body)
			22:
				body.rotation.y=deg_to_rad(-22)
				laundry.drying_rack(body)
			23:
				body.rotation.y=deg_to_rad(-30)
				laundry.folding_ladder(body)
			24: laundry.parasol(body)
		match index:
			1:fittings.seam(body)
			15:fittings.drum_face(body)
			16:fittings.beam_splice(body)
			17:fittings.paper_tube(body)
			18:fittings.sorting_desk(body)
			23:fittings.step_grips(body)
		# Group only immobile trim, never the keyboard, turntable or carriers.
		if index in [1,7,11,13,15,16,19,20,21,22,23,24]:
			batch_static_trim(body)
	branches.build(self,ROUTE)
	pickups.build(self,branches.bodies)
	lost_property.build(self,branches.bodies)
	add_child(street_life)
	city()
	crane()
	skyline()

func set_night(enabled: bool) -> void:
	for surface in district_materials: surface.set_shader_parameter("night",enabled)
	var reflection:=preload("res://assets/city/depot-night.webp") if enabled else preload("res://assets/city/depot-dusk.webp")
	concrete.set_shader_parameter("night",enabled)
	concrete.set_shader_parameter("reflection",reflection)
	windscreen.set_shader_parameter("reflection",reflection)
	media.wash_glass.set_shader_parameter("reflection",reflection)
	for finish in scanned_finishes: finish.set_shader_parameter("reflection",reflection)
	street_life.set_night(enabled)
	media.set_night(enabled)

func set_economy(enabled: bool) -> void:
	media.set_economy(enabled)
	for surface in district_materials:
		if surface.shader!=preload("res://game/harbour.gdshader"):
			surface.set_shader_parameter("economy",enabled)

# Keep the deck and character silhouettes. Rivets, labels and small loose
# fittings still receive shadows, without a separate light pass for each.
func mobile_shadows() -> void:
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		if not part.mesh: continue
		var span:=part.get_aabb().size*part.global_basis.get_scale().abs()
		var longest:=span[span.max_axis_index()]
		if longest<1.1 or (longest<2.4 and span[span.min_axis_index()]<.10):
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for label_3d: Label3D in find_children("*","Label3D",true,false):
		label_3d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Only direct children of these props are fixed relative to their parent.
# The aerial, tape cover, keys, clock hands and spirit bubble animate separately.
func batch_mobile_props() -> void:
	for body in get_children():
		if not body is StaticBody3D or not body.has_meta("ledge"): continue
		var id: int=body.get_meta("ledge")
		if id==0:
			# Keep the shop windows and awning out of the roof's draw bounds.
			batch_rigid_colours(body,null,true)
		elif id==3:
			batch_rigid_colours(body,aerial)
		elif id in [1,2,4,6,7,8,9,11,13,14,15,16,17,18,19,20,21,22,23,24,
			Branches.POLE,Branches.AWNING,Branches.DRAWER,Branches.BOARD,Branches.LIFT,Branches.FAN,Branches.CARGO_NET,
			Branches.CARGO_PALLET,Branches.TRACK,Branches.CONSOLE,Branches.SHEET,Branches.BED]:
			batch_rigid_colours(body)
	batch_rigid_colours(platter)
	batch_rigid_colours(branches.level,branches.level.bubble)
	batch_rigid_colours(branches.lift.plate)
	for hand in branches.pendulum.second_hands: batch_rigid_colours(hand.get_parent())
	for item in pickups.items.values(): batch_rigid_colours(item)

func stage(id: int) -> int:
	return Branches.STOPS[id][2] if Branches.STOPS.has(id) else id

func stop_name(id: int) -> String:
	return Branches.STOPS[id][0] if Branches.STOPS.has(id) else NAMES[id]

func landing_sound(id: int) -> AudioStream:
	match id:
		1,4,5,19,24,Branches.BED,Branches.AWNING,Branches.SHEET,Branches.CARGO_NET:
			return preload("res://audio/land-fabric.wav")
		2,11,18,20,Branches.DRAWER,Branches.BOARD,Branches.LIFT,Branches.CLOCK_CASE,Branches.CARGO_PALLET:
			return preload("res://audio/land-wood.wav")
		12,13,14,16,21,22,23,Branches.FAN,Branches.POLE,Branches.COIL,Branches.PENDULUM,Branches.LEVEL,Branches.TAPE:
			return preload("res://audio/land-metal.wav")
	return preload("res://audio/land.wav")

func destination(id: int, alternate: bool) -> int:
	if alternate and Branches.FORKS.has(id): return Branches.FORKS[id]
	if Branches.STOPS.has(id): return Branches.STOPS[id][3]
	return id+1 if id+1<ROUTE.size() else -1

func stop_position(id: int) -> Vector3:
	if id==7: return ROUTE[7]+SPEAKER_TOP
	if id==8: return platter.global_position+Vector3.UP*platter.TOP
	return branches.target(id) if Branches.STOPS.has(id) else ROUTE[id]

# The lower face and the takeoff face have the same persistent stop ID.
# These are points on the existing geometry, never replacement colliders.
const UPPER_FACES := {7:"音響頂",10:"鏡頭頂",12:"車頂",17:"紙盒頂",23:"梯頂"}
func upper_face(id: int, foot: Vector3, next: int) -> Vector3:
	if next<0 or not UPPER_FACES.has(id): return Vector3.INF
	# A 1.28 m apex leaves effectively no travel past a steep lip at 1.25 m.
	var crown: Vector3=ROUTE[id]
	if stop_position(next).y-foot.y<=1.21:
		# The outer brass ring is almost as high as the camera body. A toe
		# still on that ring has not reached the deck behind it for a photo.
		if id==10 and next==11 and foot.y<crown.y:
			var depth:=(foot-crown).dot(Vector3.BACK.rotated(Vector3.UP,deg_to_rad(CAMERA_ANGLE)))
			if depth>CAMERA_BODY_FRONT+Climber.FOOT_RADIUS:return crown
		return Vector3.INF
	if id==10 and foot.y<crown.y-.56:
		# The lip above the lens needs a second jump onto the camera body.
		# The fold-out rail sits in front of the round lens. Aim at its
		# near edge there, so a diagonal hop clears the protruding bezel.
		var front:=Vector3.BACK.rotated(Vector3.UP,deg_to_rad(CAMERA_ANGLE))
		var reach:=smoothstep(1.,1.19,(foot-crown).dot(front))
		var side:=absf((foot-crown).dot(front.cross(Vector3.UP)))
		# At the shelf ends the diagonal intersects the near face of
		# the brass rim first. Shift the aim point by at most 7 cm.
		var edge:=smoothstep(.43,.58,side)
		return crown-Vector3.UP*.20+front*lerpf(.47,.58+edge*.07,reach)
	if id==17: crown.x=clampf(foot.x,crown.x-1.42,crown.x+1.42)
	return crown

func model_prop(body: StaticBody3D, scene: PackedScene, span: float, angles: Vector3) -> void:
	var pivot := Node3D.new()
	body.add_child(pivot)
	var model: Node3D = scene.instantiate()
	for kind in ["Camera3D","Light3D"]:
		for extra in model.find_children("*",kind,true,false): extra.free()
	pivot.add_child(model)
	pivot.rotation_degrees = angles
	var triangles := PackedVector3Array()
	var bounds := AABB()
	for node: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if scene==CAR and node.name=="Glass":
			node.set_surface_override_material(0,windscreen)
		if OS.has_feature("web"):
			for surface in node.mesh.get_surface_count():
				var finish:=node.get_active_material(surface)
				if finish and not model_finishes.has(finish): model_finishes.append(finish)
		var relative := body.global_transform.affine_inverse()*node.global_transform
		var points := relative*node.mesh.get_faces()
		for p in points:
			if triangles.is_empty(): bounds = AABB(p,Vector3.ZERO)
			else: bounds = bounds.expand(p)
			triangles.append(p)
	var factor := span / maxf(bounds.size.x,bounds.size.z)
	for i in triangles.size(): triangles[i] *= factor
	var center := bounds.get_center()*factor
	var ray := Vector3(center.x,bounds.end.y*factor+1.0,center.z)
	var top := -INF
	for i in range(0,triangles.size(),3):
		var hit = Geometry3D.ray_intersects_triangle(ray,Vector3.DOWN,triangles[i],triangles[i+1],triangles[i+2])
		if hit == null:
			hit = Geometry3D.ray_intersects_triangle(ray,Vector3.DOWN,triangles[i+2],triangles[i+1],triangles[i])
		if hit != null: top = maxf(top,hit.y)
	if not is_finite(top): top = bounds.end.y*factor
	pivot.scale = Vector3.ONE*factor
	pivot.position = -Vector3(center.x,top,center.z)
	for i in triangles.size():
		triangles[i] += pivot.position
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(triangles)
	shape.backface_collision = true
	var hit := CollisionShape3D.new()
	hit.shape = shape
	body.add_child(hit)
	detailed_props.append(body.get_rid())

func rooftop(b: StaticBody3D) -> void:
	var roof := solid(b,Vector3.DOWN*.18,Vector3(7.65,.36,5.36),"91a49b")
	concrete.shader=preload("res://game/rooftop.gdshader")
	concrete.set_shader_parameter("concrete_scan",preload("res://assets/surfaces/concrete.webp"))
	roof.material_override=concrete
	# A flush drain and hazard paint leave the entire takeoff lane usable.
	box(b,Vector3(2.81,.01,.89),Vector3(.64,.023,.78),"485758")
	for i in 7:
		trim_box(b,Vector3(2.81,.027,.59+i*.10),Vector3(.55,.017,.039),"8c9990")
	for i in 7:
		trim_box(b,Vector3(.40+i*.405,.015,-2.36),Vector3(.13,.016,.40),"ddad60").rotation.y=-.48
	box(b,Vector3(-.50,-6.085,0),Vector3(6.52,11.63,5.10),"c39272",.10)
	for j in 4:
		for i in 4:
			var p := Vector3(-.50+(i-1.5)*1.52,-1.51-j*2.1,2.56)
			trim_box(b,p,Vector3(1.16,1.38,.08),"e1c7a2")
			trim_box(b,p+Vector3.BACK*.06,Vector3(.97,1.18,.08),"55777c")
			trim_box(b,p+Vector3.BACK*.12,Vector3(.05,1.15,.03),"b9c2ac")
	# End the parapet before the trampoline frame, clear of the sagging fabric.
	solid(b,Vector3(-3.53,.22,.5),Vector3(.25,.44,3.97),"c3b59b")
	for i in 9:
		trim_box(b,Vector3((i-4)*.72,-2.41,3.0),Vector3(.73,.13,1.20),"b95843" if i%2==0 else "e5cd9f").rotation.x=.20
	box(b,Vector3(-.11,-.93,2.66),Vector3(5.90,.85,.18),"245d61")
	label(b,Vector3(-.11,-.91,2.77),"LOST PROPERTY",.52,"ffdea4")
	# Printed loading-bay markings give the starting roof a sense of scale.
	for i in 5:
		trim_box(b,Vector3(-2.55+i*1.14,.009,1.99),Vector3(.78,.016,.10),"d9c992")
	label(b,Vector3(-1.98,.013,.16),"DEPOT",.41,"e8ddb9",true).rotation.y=PI/2
	batch_static_trim(b)

func finish_counter(b: StaticBody3D) -> void:
	surface_scan(deck(b,Vector3(3.55,.27,2.45),"b07446"),preload("res://assets/surfaces/walnut.webp"),2.35,.61,.56)
	box(b,Vector3(0,-.84,0),Vector3(3.27,1.49,2.18),"2f6264")
	box(b,Vector3(0,-.81,1.103),Vector3(2.60,.72,.08),"e0c99e")
	label(b,Vector3(0,-.81,1.151),"LOST & FOUND",.30,"30595a")
	var p := Vector3(.97,.07,-.61)
	cone(b,p,.12,.48,.48,"3f4441")
	var dome := SphereMesh.new()
	dome.radius=.38
	dome.height=.76
	piece(b,dome,p+Vector3.UP*.06,"d5a24e").scale.y=.77
	cone(b,p+Vector3.UP*.40,.11,.09,.09,"e7bc69")
	label(b,Vector3(-.60,.015,-.36),"ARRIVALS",.22,"f6dfb6",true)

# Batch by mesh and neighbourhood so blocks behind the camera can be culled.
func streetscape(scene: PackedScene, instances: Array[Transform3D]) -> void:
	if instances.is_empty(): return
	var template: Node3D = scene.instantiate()
	add_child(template)
	for part: MeshInstance3D in template.find_children("*","MeshInstance3D",true,false):
		if scene in CITY:
			for placement in instances:
				var address := Vector2i(roundi(placement.origin.x/7.),roundi(placement.origin.z/7.))
				var roof := placement.origin + Vector3.UP*placement.basis.y.length()*part.mesh.get_aabb().end.y
				if address in [Vector2i(2,-3),Vector2i(-1,-3),Vector2i(-3,2)]:
					street_life.roof_sign(roof,address.x==2)
				elif address in [Vector2i(-1,-1),Vector2i(2,-1),Vector2i(0,-4),Vector2i(-3,0),Vector2i(2,2)]:
					street_life.markets.append(Transform3D(Basis(Vector3.UP,address.x*.18),roof))
				elif address in [Vector2i(-3,-3),Vector2i(3,-3),Vector2i(3,2),Vector2i(-1,2),Vector2i(2,-4),Vector2i(-3,-1),Vector2i(2,0)]:
					street_life.drying_roofs.append(roof)
				elif roof.distance_to(Vector3(0,0,-10))<45. and (abs(address.x)>2 or address.y < -5 or address.y>0):
					street_life.roof_detail(roof,address)
		var street_material: Material
		var source := part.mesh.surface_get_material(0) as StandardMaterial3D
		if source and part.mesh.get_surface_count()==1:
			var finish := ShaderMaterial.new()
			finish.shader = preload("res://game/district.gdshader")
			district_materials.append(finish)
			finish.set_shader_parameter("palette",source.albedo_texture)
			finish.set_shader_parameter("street_shade",preload("res://assets/city/street-shade.png"))
			var road := scene == ROAD or scene == CROSSING
			var masonry := preload("res://assets/surfaces/brick.webp") if scene == CITY[2] else preload("res://assets/surfaces/render.webp")
			finish.set_shader_parameter("surface_scan",preload("res://assets/surfaces/road.webp") if road else masonry)
			finish.set_shader_parameter("roadway",road)
			street_material = finish
		var chunks := {}
		for placement in instances:
			var cell := Vector2i(floori((placement.origin.x+24.5)/49.),floori((placement.origin.z+24.5)/49.))
			if not chunks.has(cell): chunks[cell] = []
			chunks[cell].append(placement)
		for placements: Array in chunks.values():
			var batch := MultiMesh.new()
			batch.transform_format=MultiMesh.TRANSFORM_3D
			batch.mesh=part.mesh
			batch.instance_count=placements.size()
			for i in placements.size(): batch.set_instance_transform(i,placements[i]*part.global_transform)
			var node := MultiMeshInstance3D.new()
			node.multimesh=batch
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=street_material
			add_child(node)
	template.free()

func city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed=10296
	var streets: Array[Transform3D]=[]
	var crossings: Array[Transform3D]=[]
	var blocks := [[],[],[],[]]
	# Road GLBs have upward-facing asphalt at local Y=0. Leave real depth
	# clearance to the backing plane across the entire tiled district.
	var shore := ShaderMaterial.new()
	shore.shader = preload("res://game/harbour.gdshader")
	shore.set_shader_parameter("chop",preload("res://assets/surfaces/concrete.webp"))
	district_materials.append(shore)
	var coast := box(self,Vector3(0,-12.38,-13),Vector3(310,.4,310),"889697")
	coast.material_override = shore
	coast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in range(-7,8):
		for z in range(-8,7):
			var p := Vector3(x*7.0,-11.9,z*7.0)
			var road_x := posmod(x,3)==1
			var road_z := posmod(z,3)==1
			var angle := 0.0
			if road_x or road_z:
				if road_z and not road_x: angle=PI/2
				var floor_tile := Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*7.0),p)
				if road_x and road_z: crossings.append(floor_tile)
				else: streets.append(floor_tile)
			else:
				if x==0 and z==0: continue
				var kind := rng.randi_range(0,3)
				if abs(x)<=2 and z>=-5 and z<=0: kind=0 if kind==1 else kind
				var scale_y := rng.randf_range(0.82,1.26)
				if absi(x)>3 or z<-5: scale_y *= rng.randf_range(1.0,1.8)
				var basis := Basis(Vector3.UP,rng.randi_range(0,3)*PI/2).scaled(Vector3(6.72,6.3*scale_y,6.72))
				blocks[kind].append(Transform3D(basis,p))
	streetscape(ROAD,streets)
	streetscape(CROSSING,crossings)
	for i in CITY.size():
		var transforms: Array[Transform3D]=[]
		transforms.assign(blocks[i])
		streetscape(CITY[i],transforms)
	street_life.finish_roofs()

func crane() -> void:
	var p := Vector3(22,-10,-35)
	var beams: Array[Transform3D] = []
	for x in [-.60,.60]:
		for z in [-.60,.60]: crane_beam(beams,p+Vector3(x,0,z),p+Vector3(x,38,z),.095)
	for i in 19:
		var a := p+Vector3(-.60,2*i,.60)
		crane_beam(beams,a,a+Vector3(1.2,2,0),.06)
		crane_beam(beams,a+Vector3(1.2,0,-1.2),a+Vector3(1.2,2,0),.06)
	for z in [-.54,.54]:
		crane_beam(beams,p+Vector3(-12,37,z),p+Vector3(4,37,z),.12)
		crane_beam(beams,p+Vector3(-12,38,z),p+Vector3(4,38,z),.10)
		for i in 8:
			crane_beam(beams,p+Vector3(-12+i*2,37,z),p+Vector3(-11+i*2,38,z),.063)
			crane_beam(beams,p+Vector3(-11+i*2,38,z),p+Vector3(-10+i*2,37,z),.063)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 1.
	cylinder.bottom_radius = 1.
	cylinder.height = 1.
	cylinder.radial_segments = 12
	cylinder.rings = 0
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = cylinder
	batch.instance_count = beams.size()
	for i in beams.size(): batch.set_instance_transform(i,beams[i])
	var lattice := MultiMeshInstance3D.new()
	lattice.multimesh = batch
	lattice.material_override = material("bf8453")
	add_child(lattice)
	tube(self,p+Vector3(-10,37,0),p+Vector3(-10,31,0),.034,"50616b")
	box(self,p+Vector3(3,36.5,0),Vector3(2.6,1.6,1.8),"78918d",.12)

func crane_beam(beams: Array[Transform3D], a: Vector3, b: Vector3, radius: float) -> void:
	var rotation := Basis(Quaternion(Vector3.UP,a.direction_to(b)))
	var size := Vector3(radius,a.distance_to(b),radius)
	beams.append(Transform3D(rotation * Basis.from_scale(size),(a+b)/2))

func skyline() -> void:
	var towers: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 3871
	for i in 120:
		var angle := i*TAU/120
		var radius := rng.randf_range(52,90)
		var x := cos(angle)*radius
		var z := sin(angle)*radius-12
		var h := rng.randf_range(8,29)
		var width := rng.randf_range(3.2,6.3)
		# Keep the channel open beyond the quay. The bridge is visible through
		# this gap from both the start and the laundry rooftops.
		if z < -52. and x > -66. and x < 37.: continue
		h *= .75 + .32*sin(angle*5.) + .25*sin(angle*3.)
		towers.append(Transform3D(Basis().scaled(Vector3(width,h,width*.83)),Vector3(x,h/2-11.9,z)))
		if i%3==0:
			towers.append(Transform3D(Basis().scaled(Vector3(width*.7,3.1,width*.62)),Vector3(x,h-10.4,z)))
			if i%2==0:
				towers.append(Transform3D(Basis().scaled(Vector3(.26,4.3,.26)),Vector3(x,h-6.8,z)))
	# A second waterfront beyond the bridge, including stepped hotels and
	# an observation deck. These share the existing instanced skyline draw.
	towers.append(Transform3D(Basis().scaled(Vector3(238.,2.,24.)),Vector3(0,-11.9,-127.)))
	for i in 49:
		var x:=(i-24)*4.8
		var z:=-122.-rng.randf_range(0.,13.)
		var h:=rng.randf_range(5.,13.)+10.*pow(.5+.5*sin(i*.69),3.)
		var width:=rng.randf_range(2.6,4.7)
		towers.append(Transform3D(Basis().scaled(Vector3(width,h,width*.84)),Vector3(x,h*.5-12.18,z)))
		if i%5==0:
			for step in 3:
				var w:=width*(.83-step*.21)
				towers.append(Transform3D(Basis().scaled(Vector3(w,2.6,w)),Vector3(x,h-10.9+2.5*step,z)))
	for section: Vector3 in [Vector3(1.8,35.,5.),Vector3(4.6,2.8,22.),
			Vector3(5.3,.65,23.6),Vector3(2.7,2.,24.7),Vector3(.51,9.,30.)]:
		towers.append(Transform3D(Basis().scaled(Vector3(section.x,section.y,section.x)),Vector3(14.,section.z,-119.)))
	# Low, tightly packed headlands stand behind the office towers.
	# Keep the navigation channel and the bridge pylons against sky.
	for i in 184:
		var angle:=TAU*i/184.
		var radius:=rng.randf_range(119.,147.)
		var x:=cos(angle)*radius
		var z:=sin(angle)*radius-12.
		if z < -101. and absf(x+16.)<81.: continue
		var h:=maxf(5.,rng.randf_range(8.,16.)+7.*sin(3.*angle+1.4)+4.*sin(9.*angle))
		var width:=rng.randf_range(4.,7.75)
		towers.append(Transform3D(Basis.from_scale(Vector3(width,h,width)),Vector3(x,h*.5-12.45,z)))
	var batch := MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=BoxMesh.new()
	batch.instance_count=towers.size()
	for i in towers.size(): batch.set_instance_transform(i,towers[i])
	var blocks := MultiMeshInstance3D.new()
	blocks.multimesh=batch
	var glass := ShaderMaterial.new()
	glass.shader=preload("res://game/skyline.gdshader")
	district_materials.append(glass)
	blocks.material_override=glass
	blocks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blocks)
