extends "res://tests/route.gd"

# Before any new trim, surface and support counts on the actual mobile path.
const PROPS:={
	1:["Seam",4,1],15:["Drum",3,3],16:["Splice",4,1],
	17:["AirMail",3,1],18:["SortingDesk",5,1],23:["StepGrips",2,5]}

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.art.mobile_shadows()
	game.art.batch_mobile_props()
	var checked:=0
	for body in game.art.get_children():
		var id: int=body.get_meta("ledge",-1)
		if not PROPS.has(id):continue
		var expected: Array=PROPS[id]
		var trim:=body.get_node_or_null(expected[0]) as MeshInstance3D
		if not check(trim and trim.mesh and trim.mesh.get_surface_count()==1,"single trim mesh on "+game.art.stop_name(id)):return
		if not check(trim.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"trim uses existing lighting only"):return
		var triangles:=trim.mesh.get_faces()
		if not check(triangles.size()>0 and triangles.size()<=6000,"at most 2000 trim triangles"):return
		for i in range(0,triangles.size(),3):
			var n: Vector3=(triangles[i+1]-triangles[i]).cross(triangles[i+2]-triangles[i])
			if not check(n.is_finite() and n.length_squared()>0.,"finite nondegenerate details"):return
		var count:=0
		for piece: MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
			if piece.mesh:count+=piece.mesh.get_surface_count()
		print(id," ",trim.name," triangles=",triangles.size()/3," total surfaces=",count)
		if not check(count<=expected[1]+1,"at most one added surface"):return
		if not check(body.find_children("*","CollisionShape3D",true,false).size()==expected[2],"no extra support"):return
		checked+=1
	if not check(checked==PROPS.size(),"all six objects checked"):return
	print("PASS six courier fittings, bounded mobile surfaces, finite triangles and unchanged support counts")
	game.free()
	quit()
