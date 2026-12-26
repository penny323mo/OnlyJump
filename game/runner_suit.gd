extends Resource

# Artist-authored in scripts/runners. One indexed surface per animated joint.
@export var pieces: Dictionary[StringName,ArrayMesh]={}
@export var cycles: Dictionary[StringName,Animation]={}

func motion(source:AnimationLibrary)->AnimationLibrary:
	# Borrow the jump, grab, wave and dance clips without mutating the
	# imported library (another player in the same scene can still use it).
	var result:=AnimationLibrary.new()
	for clip in source.get_animation_list():
		result.add_animation(clip,cycles.get(clip,source.get_animation(clip)))
	return result

func fit(wardrobe, finish: ShaderMaterial) -> void:
	var sockets:={}
	for bone in pieces:
		var socket:Node3D=wardrobe.joint(bone)
		sockets[str(bone)]=socket
		var part:=MeshInstance3D.new()
		part.name=pieces[bone].resource_name
		part.mesh=pieces[bone]
		part.material_override=finish
		# The ponytail and tail can swing beyond the rest silhouette.
		if bone in [&"Hips",&"Head_2"]:part.extra_cull_margin=.18
		socket.add_child(part)
	wardrobe.fit_sleeves(sockets)
