extends "res://tests/route.gd"

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var wardrobe:=game.player.costumes
	var previous:=0
	var builds:={}
	for id in ["bun","fish","cone","dino","courier","dino","courier"]:
		game.show_intro()
		game.web_command(["character",id])
		await frames(3)
		if previous and not check(not is_instance_id_valid(previous),"no stale rig after a change"):return
		if id=="courier":
			if not check(wardrobe.rig.find_children("FlightHelmet","MeshInstance3D",true,false).size()==1 and wardrobe.parts.Torso.visible and not wardrobe.parts.Head.visible,"original courier restored"):return
			previous=0
			continue
		for mesh:MeshInstance3D in wardrobe.parts.values():
			if not check(not mesh.visible,"no inherited robot "+mesh.name+" on "+id):return
		var pieces:={}
		var tris:=0
		for mount:BoneAttachment3D in wardrobe.mounts:
			var joint:=mount.bone_name
			if not check(mount.get_bone_idx()>=0 and not pieces.has(joint),"valid unique "+joint):return
			var meshes:=mount.find_children("*","MeshInstance3D",true,false)
			if not check(meshes.size()==1,"one rigid part on "+joint):return
			var part:MeshInstance3D=meshes[0]
			if not check(part.mesh.get_surface_count()==1 and part.is_visible_in_tree() and part.get_aabb().has_volume(),"solid fitted surface"):return
			pieces[joint]=part.get_aabb().size
			tris+=part.mesh.get_faces().size()/3
		for joint in ["Head_2","Torso_2","Hips"]:
			if not check(pieces.has(joint),"missing "+joint):return
		for side in ["L","R"]:
			for bone in ["Palm2","UpperArm","LowerArm","UpperLeg","LowerLeg","Foot"]:
				if not check(pieces.has(bone+"."+side),"missing "+bone+" on "+id):return
		if not check(pieces.size()<=20 and tris<24001,"mobile character budget"):return
		print("RIG ",id," groups ",pieces.size()," triangles ",tris)
		for other in builds:
			if other==id:continue
			var differences:=0
			for part in pieces:
				if pieces[part].distance_to(builds[other][part])>.01:differences+=1
			if not check(differences>=7,"different bodies, not interchangeable heads"):return
		builds[id]=pieces
		previous=wardrobe.mounts.front().get_instance_id()
	print("PASS complete bodies, fitted hands and boots, five identities and swap cleanup")
	quit()
