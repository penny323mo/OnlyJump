extends SceneTree

# Rebuild after changing the seeded city layout or sun direction:
# godot --headless --script scripts/bake-street-shade.gd
# Project the highest occluder along each light ray onto the street plane.
# Keep the same projection, extent and height range in district.gdshader.
const District = preload("res://game/islands.gd")
const STREET_Y := -11.9
const EXTENT := 144.
const SIZE := 1024

class BakeDistrict extends District:
	var depths:=PackedByteArray()

	func _init() -> void:
		depths.resize(SIZE*SIZE)

	func project(point: Vector3) -> Vector3:
		var h:=point.y-STREET_Y
		var foot:=Vector2(point.x,point.z)+Vector2(.72,1.82)*h
		var uv:=(foot/EXTENT+Vector2(.5,.5))*SIZE-Vector2(.5,.5)
		return Vector3(uv.x,uv.y,h)

	func triangle(a: Vector3,b: Vector3,c: Vector3, leaf: Image=null, uv:=PackedVector2Array()) -> void:
		var u:=b-a
		var v:=c-a
		var det:=u.x*v.y-v.x*u.y
		if absf(det)<.00001: return
		var low:=a.min(b).min(c).ceil().max(Vector3.ZERO)
		var high:=a.max(b).max(c).floor().min(Vector3.ONE*(SIZE-1))
		for y in range(int(low.y),int(high.y)+1):
			for x in range(int(low.x),int(high.x)+1):
				var s:=((x-a.x)*v.y-(y-a.y)*v.x)/det
				var t:=((y-a.y)*u.x-(x-a.x)*u.y)/det
				if s<-.00001 or t<-.00001 or s+t>1.00001: continue
				if leaf and uv[0].x>=0.:
					var coord:=(uv[0]*(1.-s-t)+uv[1]*s+uv[2]*t)*Vector2(leaf.get_size())
					if leaf.get_pixelv(Vector2i(coord).clamp(Vector2i.ZERO,leaf.get_size()-Vector2i.ONE)).a<.42: continue
				var height:=a.z+s*u.z+t*v.z
				var offset:=y*SIZE+x
				depths[offset]=maxi(depths[offset],clampi(roundi(height*255./48.),0,255))

	# Rasterize the actual leaf coverage into the same offline depth
	# field as the buildings. Never cast shadows from rectangular cards.
	func canopy_shade() -> void:
		var group:=street_life.groves.multimesh
		var arrays:=group.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		var uv: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
		var leaf:=preload("res://assets/city/canopy.webp").get_image()
		for pose in street_life.groves.avenue():
			for i in range(0,ids.size(),3):
				var a:=ids[i]
				var b:=ids[i+1]
				var c:=ids[i+2]
				triangle(project(pose*vertices[a]),project(pose*vertices[b]),project(pose*vertices[c]),
					leaf,PackedVector2Array([uv[a],uv[b],uv[c]]))

	func streetscape(scene: PackedScene, instances: Array[Transform3D]) -> void:
		if scene not in CITY: return
		var template: Node3D = scene.instantiate()
		add_child(template)
		for part: MeshInstance3D in template.find_children("*","MeshInstance3D",true,false):
			var vertices:=part.mesh.get_faces()
			for placement in instances:
				var basis:=placement*part.global_transform
				for i in range(0,vertices.size(),3):
					triangle(project(basis*vertices[i]),project(basis*vertices[i+1]),project(basis*vertices[i+2]))
		template.free()

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var district := BakeDistrict.new()
	root.add_child(district)
	district.canopy_shade()
	var depths:=district.depths
	district.free()
	if depths.count(0)==depths.size():
		quit(1)
		return
	var image:=Image.create_from_data(SIZE,SIZE,false,Image.FORMAT_L8,depths)
	quit(image.save_png("res://assets/city/street-shade.png"))
