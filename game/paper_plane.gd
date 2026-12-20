extends RefCounted

# Creased airmail paper. Local -Z is the nose. The two halves share a keel.
const COLOURS:=[Color("ff412a"),Color("00cee3"),Color("ffb300")]
const DELAY:=[0.,.045,.14]
const LIFE:=1.14

static func panel(surface: SurfaceTool, colour: Color, corners: Array) -> void:
	surface.set_color(colour)
	for i in range(1,corners.size()-1):
		surface.add_vertex(corners[0])
		surface.add_vertex(corners[i])
		surface.add_vertex(corners[i+1])

static func fold(index: int) -> ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ink: Color=COLOURS[index]
	var nose:=Vector3(0.,.015,-.64)
	for side in [-1,1]:
		var keel:=Vector3(0,-.172,.32)
		var root:=Vector3(.068*side,.03,.39)
		var tip:=Vector3(.52*side,.15,.46)
		var ridge:=root.lerp(tip,.67)+Vector3.DOWN*.045
		var paper:=Color("fff5cc") if side==1 else Color("fffdf6")
		if index==2: paper=Color("fff193") if side==1 else Color("ffd247")
		panel(surface,ink.darkened(.28),[nose,keel,root])
		# Cut the bands into the paper, so they read from both sides and
		# cannot shimmer against an overlapping surface at a distance.
		panel(surface,paper,[nose,nose.lerp(root,.72),nose.lerp(ridge,.72)])
		panel(surface,ink,[nose,nose.lerp(ridge,.72),nose.lerp(tip,.72)])
		var start:=.72
		for end: float in [.758,.84,.945,1.]:
			panel(surface,ink if end==.758 or end==.945 else paper,
				[nose.lerp(root,start),nose.lerp(root,end),nose.lerp(ridge,end),nose.lerp(ridge,start)])
			panel(surface,paper if end==.945 else ink,
				[nose.lerp(ridge,start),nose.lerp(ridge,end),nose.lerp(tip,end),nose.lerp(tip,start)])
			start=end
	surface.generate_normals()
	var finish:=StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo=true
	finish.vertex_color_is_srgb=true
	finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	finish.roughness=.84
	finish.emission_enabled=true
	finish.emission=Color("443521")
	finish.emission_energy_multiplier=.55
	surface.set_material(finish)
	return surface.commit()

static func point(i: int, t: float, portrait: bool) -> Vector3:
	var side:=float(i*2-1)
	# In portrait the left HUD sits above the runner. Fan out below it,
	# then send the leader up the clear side without changing the camera.
	if portrait:
		if i==2:
			return Vector3(.78*smoothstep(0.,.34,t)+.22*sin(6.*t),1.34+2.55*t+1.98*t*t,-4.9*t)
		return Vector3(side*(.31+2.22*t+.16*sin(t*4.2)),.65+1.12*t+.70*t*t,.18-2.32*t-2.65*t*t)
	if i==2:
		return Vector3(.23*sin(5.*t),1.34+2.55*t+1.98*t*t,-4.9*t)
	return Vector3(side*(.31+4.12*t+.47*sin(t*4.2)),.65+1.4*t+1.18*t*t+.18*sin(5.*t),.18-2.32*t-2.65*t*t)

static func frame(i: int, t: float, portrait: bool) -> Transform3D:
	var p:=point(i,t,portrait)
	var axis:=Basis.looking_at(point(i,t+.003,portrait)-p,Vector3.UP)
	var bank:=.57*sin(6.*t) if i==2 else (1.-2.*i)*(.84-1.16*smoothstep(.18,.89,t))
	return Transform3D(axis*Basis(Vector3.BACK,bank),p)

static func ribbons(portrait: bool, leader_only:=false) -> ArrayMesh:
	# Bake each wake along the actual flight path. The shader reveals a short
	# section by simulation time, so no per-frame mesh rebuild or particles.
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(2 if leader_only else 0,3):
		tool.set_color(COLOURS[i])
		for step in 40:
			for id in [0,1,2,2,1,3]:
				var edge: int=id%2
				var t: float=LIFE*(step+(id>>1))/40.
				var pose:=frame(i,t,portrait)
				tool.set_uv(Vector2(t+DELAY[i],edge))
				tool.set_uv2(Vector2(i,t))
				tool.set_normal(-pose.basis.z)
				tool.add_vertex(pose.origin)
	return tool.commit()
