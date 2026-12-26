extends SceneTree

# After importing the project, run Godot --headless --script scripts/runners/bake.gd
# in a disposable copy. Only promote the four checked .res files, then bake the
# character selector using scripts/bake-portraits.gd with a real GL display.
const Climber=preload("res://game/climber.gd")
const Team=preload("res://scripts/runners/team.gd")
const Dino=preload("res://scripts/runners/reptile.gd")
const Motion=preload("res://scripts/runners/gait.gd")

func _initialize()->void:
	call_deferred("bake")

func bake()->void:
	var source:Node3D=Climber.COURIER.instantiate()
	root.add_child(source)
	source.rotation.y=PI
	source.scale=Vector3.ONE*.285
	var rig:Skeleton3D=source.find_children("*","Skeleton3D",true,false)[0]
	var animation:AnimationPlayer=source.find_children("*","AnimationPlayer",true,false)[0]
	var pivots:={}
	for index in rig.get_bone_count():
		pivots[str(rig.get_bone_name(index))]=(rig.global_transform*rig.get_bone_global_rest(index)).origin
	var soles:={}
	for side:String in ["L","R"]:
		var shoe:MeshInstance3D=rig.find_children("Foot_"+side,"MeshInstance3D",true,false)[0]
		var bone:="Foot."+side
		var rest:=rig.global_transform*rig.get_bone_global_rest(rig.find_bone(bone))
		# Use the same rest-space floor reference as GroundStance.build.
		soles[bone]=(rest*shoe.transform*shoe.get_aabb()).position.y-rest.origin.y
	for id:String in ["bun","fish","cone","dino"]:
		var artist:Variant=Dino.new() if id=="dino" else Team.new()
		artist.start(id,pivots)
		artist.soles=soles
		artist.build()
		artist.props.free()
		var motion:=Motion.new()
		for clip:String in ["Idle","Walking","Running","ThumbsUp"]:
			artist.outfit.cycles[clip]=motion.compose(id,clip,rig,animation)
		var path:="res://assets/character/"+id+".res"
		var result:=ResourceSaver.save(artist.outfit,path,ResourceSaver.FLAG_COMPRESS)
		if result!=OK or artist.outfit.pieces.size()!=15:
			printerr("FAIL ",path," ",result)
			quit(1)
			return
		print("BAKED ",id," ",artist.outfit.pieces.size()," pieces, ",artist.counts," faces")
	print("PASS baked four complete runners")
	quit()
