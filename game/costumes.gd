extends RefCounted

const Props = preload("res://game/props.gd")
# The keys are permanent save IDs, including the three retired novelty outfits.
const NAMES := {"courier":"天台速遞員","bun":"滑板仔阿朗","fish":"飛簷小澄","cone":"大力剛","dino":"短手暴龍"}
enum Trait { BALANCED, START, TURN, BRAKE, EDGE }
const TRAITS := {"courier":Trait.BALANCED,"bun":Trait.START,"fish":Trait.TURN,"cone":Trait.BRAKE,"dino":Trait.EDGE}
var key := "courier"
var mounts: Array[BoneAttachment3D] = []
var parts: Dictionary = {}
var art: Props
var rig: Skeleton3D
var model: Node3D
var animator: AnimationPlayer
var original: AnimationLibrary
var silk:=ShaderMaterial.new()
var fabric:=ShaderMaterial.new()
const Outfit=preload("res://game/runner_suit.gd")
var scarf_motion:=Vector3.ZERO
var kit:=preload("res://game/courier_kit.gd").new()
var sleeves:Array[Dictionary]=[]
var extension:=0.
var portrait:=false

func set_portrait(enabled:bool)->void:
	if portrait==enabled:return
	portrait=enabled
	fabric.set_shader_parameter("portrait",enabled)

func setup(world_art: Props, skeleton: Skeleton3D, character_model: Node3D, player: AnimationPlayer) -> void:
	art=world_art
	rig=skeleton
	model=character_model
	animator=player
	original=animator.get_animation_library("")
	for mesh in rig.find_children("*","MeshInstance3D",true,false): parts[str(mesh.name)]=mesh
	fabric.shader=preload("res://game/runner_fabric.gdshader")
	silk.shader=preload("res://game/courier_scarf.gdshader")
	var helmet:=ShaderMaterial.new()
	helmet.shader=preload("res://game/courier_helmet.gdshader")
	var jacket:=StandardMaterial3D.new()
	jacket.albedo_color=Color("ff9c31")
	jacket.rim_enabled=true
	jacket.rim=.41
	jacket.rim_tint=.68
	jacket.roughness=.82
	var visor:=StandardMaterial3D.new()
	visor.albedo_color=Color("143247")
	visor.metallic=.67
	visor.roughness=.19
	for mesh: MeshInstance3D in parts.values():
		for i in mesh.mesh.get_surface_count():
			var finish:=mesh.mesh.surface_get_material(i)
			if finish.resource_name=="Main":
				mesh.set_surface_override_material(i,helmet if mesh.name=="Head" else jacket)
			elif mesh.name=="Head" and finish.resource_name=="Black":
				mesh.set_surface_override_material(i,visor)
	delivery_bag()

func pose_scarf(motion: Vector3) -> void:
	scarf_motion=motion
	if key=="courier":
		silk.set_shader_parameter("motion",motion)
		kit.visor.set_shader_parameter("motion",motion)
	else:
		fabric.set_shader_parameter("motion",motion)

# A high-contrast mail flap keeps the runner readable from the chase camera.
func delivery_bag() -> void:
	parts["Head"].hide()
	for side in ["L","R"]: parts["Hand_"+side].hide()
	kit.fit(self)
	kit.reflect_harbour(art.concrete.get_shader_parameter("reflection"))
	var back := joint("Torso_2")
	var ribbon:=PlaneMesh.new()
	ribbon.orientation=PlaneMesh.FACE_Z
	ribbon.size=Vector2(1.,.16)
	ribbon.subdivide_width=16
	var tail:=MeshInstance3D.new()
	tail.mesh=ribbon
	tail.extra_cull_margin=1.
	tail.material_override=silk
	tail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back.add_child(tail)
	tail.position=Vector3(-.16,.126,.18)
	oval(back,Vector3(0,.097,.014),Vector3(.52,.13,.48),"ef3120")
	pose_scarf(scarf_motion)

func joint(bone: String) -> Node3D:
	var attach := BoneAttachment3D.new()
	attach.bone_name=bone
	rig.add_child(attach)
	mounts.append(attach)
	var mount:=Node3D.new()
	attach.add_child(mount)
	var rest:=model.global_transform.affine_inverse()*rig.global_transform*rig.get_bone_global_rest(rig.find_bone(bone))
	mount.basis=rest.basis.inverse()
	return mount

# The robot skeleton has a long telescopic forearm. Fit the limb along its
# own axis without scaling the cuff, hand or the grip solver's actual bones.
func fit_sleeves(sockets:Dictionary) -> void:
	for side in ["L","R"]:
		var elbow:String="LowerArm."+side
		var palm:String="Palm2."+side
		var bone:=rig.find_bone(palm)
		var elbow_to_wrist:=rig.get_bone_global_rest(bone).origin-rig.get_bone_global_rest(rig.find_bone(elbow)).origin
		var axis:Vector3=model.global_basis.inverse()*rig.global_basis*elbow_to_wrist
		var frame:=Basis(Quaternion(Vector3.UP,axis.normalized()))
		sleeves.append({"arm":sockets[elbow].get_child(0),"frame":frame,"hand":sockets[palm],
			"elbow":rig.get_bone_rest(bone).affine_inverse().origin})
	extension=-1.
	set_reach(0.)

func set_reach(amount:float)->void:
	if sleeves.is_empty() or amount==extension:return
	extension=amount
	var ratio:=lerpf({"bun":.56,"fish":.57,"cone":.72,"dino":.36}[key],1.,extension)
	for sleeve in sleeves:
		sleeve.arm.basis=sleeve.frame*Basis.from_scale(Vector3(1.,ratio,1.))*sleeve.frame.transposed()
		sleeve.hand.position=sleeve.elbow*(1.-ratio)

func oval(parent: Node3D, p: Vector3, size: Vector3, color: String) -> void:
	var mesh:=SphereMesh.new()
	mesh.radius=.5
	mesh.height=1.
	mesh.radial_segments=20
	mesh.rings=10
	art.piece(parent,mesh,p,color).scale=size

func select(id: String) -> void:
	if not NAMES.has(id) or id==key: return
	var outfit:Outfit
	if id!="courier":
		outfit=load("res://assets/character/"+id+".res")
		if not outfit: return
	for mount in mounts: mount.free()
	mounts.clear()
	sleeves.clear()
	extension=0.
	key=id
	animator.remove_animation_library("")
	animator.add_animation_library("",outfit.motion(original) if outfit else original)
	animator.play("Idle",0.)
	# Keep the imported skeleton and sole references for grip and stance.
	# A new runner supplies every visible piece, including hands and feet.
	for mesh:MeshInstance3D in parts.values():mesh.visible=id=="courier"
	if id=="courier":
		delivery_bag()
	else:
		outfit.fit(self,fabric)
		pose_scarf(scarf_motion)
