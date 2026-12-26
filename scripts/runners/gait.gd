extends RefCounted

# Author the upper body in model space, then store ordinary local-rotation
# tracks. None of this code runs in the release. Leave the root, hips, knees
# and sole controls untouched so a costume never changes the step timing.
const JOINTS:=["Head_2","UpperArm.L","LowerArm.L","UpperArm.R","LowerArm.R"]
var skeleton:Skeleton3D
var joints:={}

func rotate_joint(name:String,swing:Quaternion)->void:
	var i:int=joints[name]
	var parent:=skeleton.get_bone_parent(i)
	var basis:=skeleton.global_basis*skeleton.get_bone_global_pose(parent).basis
	var frame:=basis.orthonormalized().get_rotation_quaternion()
	var delta:=frame.inverse()*swing*frame
	skeleton.set_bone_pose_rotation(i,(delta*skeleton.get_bone_pose_rotation(i)).normalized())

func aim(from:String,to:String,goal:Vector3)->void:
	var axis:=skeleton.get_bone_global_pose(joints[to]).origin-skeleton.get_bone_global_pose(joints[from]).origin
	rotate_joint(from,Quaternion((skeleton.global_basis*axis).normalized(),goal.normalized()))

# The boarding gesture is a one-shot. Rise quickly, hold for the photograph,
# then return to the runner's own resting guard as the idle cycle starts.
func salute(id:String,t:float)->void:
	var lift:=smoothstep(.025,.26,t)*(1.-smoothstep(.71,.98,t))
	var beat:=sin((t-.23)*TAU*2.75)*lift
	var tilt:=Vector3.ZERO
	match id:
		"bun":tilt=Vector3(-.09+.09*beat,.24,-.09)
		"fish":tilt=Vector3(.06,-.24,.17+.06*beat)
		"cone":tilt=Vector3(.17-.055*beat,.1*beat,0.)
		"dino":tilt=Vector3(.41+.12*beat,.23*beat,-.06)
	rotate_joint("Head_2",Basis.from_euler(tilt*lift).get_rotation_quaternion())
	for side:String in ["L","R"]:
		var s:float=-1. if side=="L" else 1.
		var arm:=Vector3(s*.58,-.89,.1)
		var fore:=Vector3(.08*s,-.83,-.52)
		var raised:Vector3
		var bent:Vector3
		match id:
			"bun":
				# Tip the cap and stretch the free arm out, as in a board grab.
				raised=Vector3(.61,.88,-.13) if s>0. else Vector3(-1.,-.26,.3)
				bent=Vector3(.035,1.,-.19) if s>0. else Vector3(-1.,.03+.13*beat,-.3)
			"fish":
				# A staggered V, with open elbows clear of the headphones.
				raised=Vector3(.94*s,.67+.21*s,-.14)
				bent=Vector3(.72*s,1.,-.17+.15*s*beat)
			"cone":
				# Wide shoulders and a double biceps curl.
				arm=Vector3(.98*s,-.8,.27)
				raised=Vector3(s,.23+.14*beat,.06)
				bent=Vector3(.24*s,.94,-.26+.12*beat)
			"dino":
				# Two quick paw pumps beneath the jaw.
				arm=Vector3(s*.56,-.79,-.54)
				fore=Vector3(-s*.19,.09,-.91)
				raised=Vector3(.67*s,-.06+.36*beat,-.82)
				bent=Vector3(-.12*s,.44+.52*beat,-.89)
		aim("UpperArm."+side,"LowerArm."+side,arm.lerp(raised,lift))
		aim("LowerArm."+side,"Palm2."+side,fore.lerp(bent,lift))

func gesture(id:String,clip:String,t:float)->void:
	var idle:=clip=="Idle"
	var pace:=1. if clip=="Running" else .55
	var breath:=sin(TAU*t)
	var accent:=smoothstep(.14,.34,t)*(1.-smoothstep(.5,.73,t))
	var nod:=.042*breath if idle else -.058*pace*cos(2.*TAU*t)
	var yaw:=0.
	match id:
		"bun":yaw=-.32*accent if idle else .16*breath
		"fish":yaw=.29*accent if idle else -.12*breath
		"cone":nod+=.16*accent if idle else .1
		"dino":nod-=.15+.12*breath if idle else .26+.09*cos(2.*TAU*t)
	rotate_joint("Head_2",Quaternion(Vector3.UP,yaw)*Quaternion(Vector3.RIGHT,nod))
	for side:String in ["L","R"]:
		var s:float=-1. if side=="L" else 1.
		# The right arm leads at the first left footfall.
		var swing:float=s*pace*cos(TAU*(t-.042))
		var arm:Vector3
		var fore:Vector3
		match id:
			"bun":
				# A loose, lopsided stance. Touch the side of the snapback.
				arm=Vector3(.7*s,-.78,.29*s) if idle else Vector3(s*.61,-.71,-1.16*swing)
				fore=Vector3(.17*s,-.62,-.63+.19*s) if idle else Vector3(.46*s,-.31+.63*swing,-.49-.62*swing)
				if idle and s>0.:
					arm=arm.lerp(Vector3(.83,.52,-.17),accent)
					fore=fore.lerp(Vector3(-.23,1.,-.13),accent)
			"fish":
				# One hand at the climbing belt. Run with a close elbow drive.
				arm=Vector3(s*.39,-1.,-.12) if idle else Vector3(s*.31,-.72,-1.35*swing)
				fore=Vector3(-s*.12,-.73,-.56) if idle else Vector3(-s*.2,.04+.88*swing,-.85-.44*swing)
				if idle and s<0.:
					arm=Vector3(-.98,-.58,.23)
					fore=Vector3(.67,-.65,-.37)
			"cone":
				# Broad guard. Lift both fists together to roll the shoulders.
				arm=Vector3(.9*s,-.84,.22) if idle else Vector3(s*.88,-.94,-.72*swing)
				fore=Vector3(.06*s,-.63,-.82) if idle else Vector3(-s*.33,.55+.42*swing,-.79-.29*swing)
				if idle:
					arm=arm.lerp(Vector3(s,.15,-.17),accent)
					fore=fore.lerp(Vector3(.29*s,.86,-.33),accent)
			"dino":
				# Counterbalance the heavy tail with small, raised forelimbs.
				arm=Vector3(s*.56,-.79,-.54+(.095*breath if idle else -.15*swing))
				fore=Vector3(-s*.19,.09+.16*(breath if idle else swing),-.91)
		aim("UpperArm."+side,"LowerArm."+side,arm)
		aim("LowerArm."+side,"Palm2."+side,fore)

func compose(id:String,clip:String,rig:Skeleton3D,player:AnimationPlayer)->Animation:
	skeleton=rig
	for i in rig.get_bone_count():joints[str(rig.get_bone_name(i))]=i
	var anim:Animation=player.get_animation(clip).duplicate()
	var single:=clip=="ThumbsUp"
	anim.loop_mode=Animation.LOOP_NONE if single else Animation.LOOP_LINEAR
	var tracks:={}
	for i in anim.get_track_count():
		if anim.track_get_type(i)!=Animation.TYPE_ROTATION_3D:continue
		var joint:=str(anim.track_get_path(i).get_subname(0))
		if joint not in JOINTS:continue
		tracks[joint]=i
		while anim.track_get_key_count(i)>0: anim.track_remove_key(i,0)
	assert(tracks.size()==JOINTS.size())
	var samples:=48 if clip=="Idle" else 32
	player.play(clip,0.)
	for i in samples+1:
		var cycle:=float(i if single else i%samples)/samples
		player.seek(cycle*anim.length,true)
		if single:salute(id,cycle)
		else:gesture(id,clip,cycle)
		for joint:String in JOINTS:
			var local:=rig.get_bone_pose_rotation(joints[joint])
			anim.rotation_track_insert_key(tracks[joint],float(i)*anim.length/samples,local)
	return anim
