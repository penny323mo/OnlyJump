extends "res://tests/route.gd"

# Compare the actual triangles in support-local space. Include winding, tint,
# finish and shadow mode so a mixed indexed/unindexed batch can't drop faces.
func inventory() -> Dictionary:
	var faces:={}
	for part: MeshInstance3D in game.art.find_children("*","MeshInstance3D",true,false):
		var paint:=part.material_override as StandardMaterial3D
		if not paint or not part.mesh: continue
		var batched:=game.art.palette_finishes.find_key(paint)!=null
		if not batched and game.art.materials.find_key(paint)==null: continue
		var arrays:=part.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array=part.transform*arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
		var points:=vertices.size() if indices.is_empty() else indices.size()
		var style:=[part.get_parent(),part.cast_shadow,paint.metallic,paint.roughness]
		for i in range(0,points,3):
			var triangle:=style.duplicate()
			for j in range(i,i+3):
				var v:=j if indices.is_empty() else indices[j]
				var tint: Color=arrays[Mesh.ARRAY_COLOR][v] if batched else paint.albedo_color
				triangle.append((vertices[v]*1000.).round())
				triangle.append(tint.to_rgba32())
			faces[triangle]=faces.get(triangle,0)+1
	return faces

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	var art:=game.art
	art.mobile_shadows()
	var before:=inventory()
	var count:=art.find_children("*","MeshInstance3D",true,false).size()
	var collisions:=art.find_children("*","CollisionShape3D",true,false)
	var supports: Dictionary[Node,int]={}
	for node in art.get_children():
		if node is StaticBody3D and node.get_meta("ledge",-1) in [0,3,Land.Branches.POLE]:
			supports[node]=node.find_children("*","MeshInstance3D",false,false).size()
	if not check(supports.size()==3,"depot, TV and clothes pole in the mobile scene"): return
	var anchor:=art.aerial
	var spot:=anchor.global_transform
	art.batch_mobile_props()
	# The tall facade is out of view at spawn. Its windows should never be
	# submitted with the roof markings just because both share a finish.
	for support in supports:
		if support.get_meta("ledge")!=0: continue
		for child in support.find_children("*","MeshInstance3D",false,false):
			var part:=child as MeshInstance3D
			if not part.material_override is StandardMaterial3D or art.palette_finishes.find_key(part.material_override)==null: continue
			var bounds:=part.transform*part.get_aabb()
			if not check(bounds.position.y>=-.1 or bounds.end.y<-.1,"facade culled separately from takeoff deck"): return
	var reduction:=0
	for support in supports:
		var removed:=supports[support]-support.find_children("*","MeshInstance3D",false,false).size()
		print("Mobile support ",support.get_meta("ledge")," removed ",removed)
		if not check(removed>0,"batch fixed trim on support "+str(support.get_meta("ledge"))): return
		reduction+=removed
	if not check(reduction>=10,"at least ten fewer independent trim meshes"): return
	if not check(is_instance_valid(anchor) and art.aerial==anchor and anchor.global_transform==spot,"TV hook anchor unchanged"): return
	var after:=inventory()
	var saved:=count-art.find_children("*","MeshInstance3D",true,false).size()
	print("Rigid meshes saved ",saved,"  unique triangles ",before.size()," -> ",after.size())
	if not check(saved>100 and before.size()>1000 and before==after,"all prop triangles, colours and shadow flags preserved"): return
	if not check(collisions==art.find_children("*","CollisionShape3D",true,false),"same collision nodes"): return
	for part in [art.aerial,art.branches.level.bubble,art.keys.keys[0].cap]+art.branches.pendulum.second_hands:
		if not check(is_instance_valid(part) and part.is_inside_tree(),"independent moving parts"): return
	var lift:=art.branches.lift
	for t: float in [0.,2.,4.,6.,8.]:
		lift.advance(t)
		if not check(lift.step_ready==(fmod(t,4.)==0.),"lift docking phase"): return
		for strip in lift.strips:
			if not check(is_instance_valid(strip) and strip.material_override==(lift.lit if lift.step_ready else lift.folded),"lift light follows step"): return
	print("PASS mobile batches preserve prop geometry, shadow flags, collision and moving parts")
	quit()
