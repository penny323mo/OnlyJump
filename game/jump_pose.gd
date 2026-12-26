extends RefCounted

# Add a stride to the in-place clip. Work in the runner's facing frame,
# never move the physics root or integrate a second flight trajectory.
var clock:=0.
var stride:=0.
var lead:=1
var launched:=false
var spine: int
var neutral: Quaternion
var neutral_origin: Vector3
var twisted:=false
var bank:=0.
var pitch:=0.

# The imported clip doesn't key the abdomen. Remove last tick's additive
# twist before sampling any animation, including a grab or a fresh start.
func release(rig: Skeleton3D) -> void:
	if twisted:
		rig.set_bone_pose_rotation(spine,neutral)
		rig.set_bone_pose_position(spine,neutral_origin)
		twisted=false

# Decomposing a global pose back through a rotated parent also writes a
# slightly different local scale. The courier's clips only key position and
# rotation, so without this correction each jump magnifies the last error.
static func pose_joint(rig: Skeleton3D, bone: int, target: Transform3D) -> void:
	var scale:=rig.get_bone_pose_scale(bone)
	rig.set_bone_global_pose(bone,target)
	rig.set_bone_pose_scale(bone,scale)

func launch(speed: float, count: int) -> void:
	clock=0.
	stride=smoothstep(.2,4.7,speed)
	lead=count%2
	launched=true

func reset() -> void:
	launched=false
	clock=0.

# Add the lean above the pelvis. The stance solver still owns both soles.
# A sharp change of heading brings the inside shoulder down, then releases it.
func lean(rig: Skeleton3D, model: Node3D, speed: float, yaw_error: float, compression: float, delta: float) -> void:
	var pace:=smoothstep(.15,6.45,speed)
	bank=lerpf(bank,clampf(yaw_error*1.35,-.34,.34)*pace,1.-exp(-15.*delta))
	pitch=lerpf(pitch,-.24*pace,1.-exp(-14.*delta))
	var fold:=pitch-2.35*compression
	if absf(fold)+absf(bank)<.001: return
	var frame:=model.global_transform.affine_inverse()*rig.global_transform
	bend(rig,frame,Basis(Vector3.BACK,bank)*Basis(Vector3.RIGHT,fold))

func bend(rig: Skeleton3D, frame: Transform3D, basis: Basis) -> void:
	neutral=rig.get_bone_pose_rotation(spine)
	neutral_origin=rig.get_bone_pose_position(spine)
	twisted=true
	var shoulder:=frame*rig.get_bone_global_pose(spine)
	shoulder.basis=basis*shoulder.basis
	pose_joint(rig,spine,frame.affine_inverse()*shoulder)

# Rotate an existing segment toward a direction, keeping its authored
# length. The foot is a separate control, not a child of the shin.
func turn(pose: Transform3D, bone: Vector3, goal: Vector3, weight: float) -> Transform3D:
	var swing:=Quaternion(bone.normalized(),goal.normalized())
	pose.basis=Basis(Quaternion.IDENTITY.slerp(swing,weight))*pose.basis
	return pose

func apply(rig: Skeleton3D, model: Node3D, legs: Array, arms: Array, vertical: float, clearance: float, delta: float, runner: String) -> void:
	clock+=delta
	# The leading leg stretches out for contact while the other heel trails.
	# Use the measured gap, so a long fall doesn't become a frozen crouch.
	bank=0.
	pitch=0.
	var rise:=smoothstep(-1.6,3.2,vertical)
	var drive:=smoothstep(0.,.105,clock)*rise if launched else 0.
	var load:=smoothstep(0.,.14,clock)*(1.-smoothstep(-.3,4.,-vertical)) if launched else 0.
	var land:=1.-smoothstep(.08,.6,clearance) if vertical<0. else 0.
	var reach:=smoothstep(0.,.09,clock)*(1.-land*.55)
	var gather:=stride*smoothstep(0.,.32,clock)*smoothstep(-4.,.45,vertical) if launched else 0.
	var extend:=smoothstep(.35,3.5,-vertical)*smoothstep(0.,.20,clock) if launched else 0.
	var frame:=model.global_transform.affine_inverse()*rig.global_transform
	var back:=frame.affine_inverse()
	# Counter-rotate above the hips. The shoulders unwind as the runner
	# reaches for the next landing, without turning the camera or collider.
	var twist:=(1. if lead==0 else -1.)*stride*(drive-.68*extend)
	# Keep the shared push-off and reach for the floor. A fall without a
	# takeoff should never trigger a trick or a victory animation.
	var style:=smoothstep(.105,.235,clock)*(1.-maxf(extend,land)) if launched else 0.
	# Drive off the platform first, then pull the knees into the aerial pose.
	var tuck_style:=style*smoothstep(.22,.32,clock)
	var fold:=-.26*gather-.12*land
	if runner=="bun":twist+=.77*style*(1. if lead==0 else -1.)
	elif runner=="dino":fold-=.23*style
	elif runner=="fish":fold+=.17*style
	bend(rig,frame,Basis(Vector3.UP,.34*twist)*Basis(Vector3.BACK,.16*twist)*Basis(Vector3.RIGHT,fold))
	for i in 2:
		var side: float=-1. if i==0 else 1.
		var ahead:=i==lead
		# The hand opposite the driving knee swings up, then both arms
		# spread for balance. Vertical jumps lift both arms together.
		var arm: PackedInt32Array=arms[i]
		var upper:=frame*rig.get_bone_global_pose(arm[0])
		var lower:=frame*rig.get_bone_global_pose(arm[1])
		var palm:=frame*rig.get_bone_global_pose(arm[2])
		var arm_axis:=lower.origin-upper.origin
		var wrist:=palm.origin-lower.origin
		var sweep:=Vector3(side*.46,.26,-.86).lerp(Vector3(side*.38,-.44,.95),stride if ahead else 0.)
		var lift:=Vector3(side*.17,.73,-.92).lerp(Vector3(side*.17,-.63,.74),stride if ahead else 0.)
		var swing:=stride*(1. if ahead else -1.)
		var balance:=Vector3(side*.83,.18*gather-.16+side*.13*sin(clock*7.),.22-.69*swing*extend)
		var guard:=Vector3(side*.41,-.39+.28*gather,-.63-.46*swing*extend)
		var arm_goal:=balance.lerp(sweep,drive)
		var fore_goal:=guard.lerp(lift,drive)
		match runner:
			"bun": # Ollie. Shoulders turn across the deck and arms spread.
				arm_goal=arm_goal.lerp(Vector3(side,.26*swing,.1),style)
				fore_goal=fore_goal.lerp(Vector3(side,-.36,.49*swing),style)
			"fish": # Lead with one hand, trail the other to balance the turn.
				arm_goal=arm_goal.lerp(Vector3(side*.68,-.52,.52) if ahead else Vector3(side*.81,.68,-.31),style)
				fore_goal=fore_goal.lerp(Vector3(side*.68,-.26,.59) if ahead else Vector3(side*.41,.91,-.08),style)
			"cone": # Weightlifter's guard, fists high and elbows out.
				arm_goal=arm_goal.lerp(Vector3(side*.86,-.41,-.14),style)
				fore_goal=fore_goal.lerp(Vector3(-.21*side,.84,-.63),style)
			"dino": # Fold the forelimbs under the muzzle.
				arm_goal=arm_goal.lerp(Vector3(side*.43,-.78,-.34),style)
				fore_goal=fore_goal.lerp(Vector3(.09*side,.15,-1.),style)
		var posed:=turn(upper,arm_axis,arm_goal,reach)
		lower.origin=upper.origin+posed.basis*(upper.basis.inverse()*arm_axis)
		pose_joint(rig,arm[0],back*posed)
		pose_joint(rig,arm[1],back*turn(lower,wrist,fore_goal,reach))

		if not launched: continue
		var leg=legs[i]
		var thigh:=frame*rig.get_bone_global_pose(leg.hip)
		var shin:=frame*rig.get_bone_global_pose(leg.knee)
		var shoe:=frame*rig.get_bone_global_pose(leg.foot)
		var femur:=shin.origin-thigh.origin
		var calf:=shoe.origin-shin.origin
		var split:=stride*(1. if ahead else -1.)
		var knee:=Vector3(side*.14,-.58+.86*split+.53*gather,-.82-.92*split-.42*gather)
		var heel:=Vector3(side*.06,-.82-.12*split,.59-.49*split)
		if runner=="bun":
			knee.y+=tuck_style*.65
			heel.z+=tuck_style*.48
		elif runner=="fish" and not ahead:
			heel.y+=tuck_style*.89
		elif runner=="cone" or runner=="dino":
			knee.x+=side*tuck_style*.56
		var front:=.5+.5*split
		var placement:=Vector3(side*.09,-1.,-.75*front+.22*(1.-front))
		var step_out:=Vector3(side*.05,-1.,.91*(1.-front)-.37*front)
		var landing:=maxf(extend,land)*smoothstep(0.,.35,stride)
		knee=knee.lerp(placement,landing)
		heel=heel.lerp(step_out,landing)
		var tuck:=maxf(load*(1.-land),landing*stride*(1.-land*.4))
		var bent:=turn(thigh,femur,knee,tuck)
		shin.origin=thigh.origin+bent.basis*(thigh.basis.inverse()*femur)
		var folded:=turn(shin,calf,heel,tuck)
		shoe.origin=shin.origin+folded.basis*(shin.basis.inverse()*calf)
		shoe.basis=Basis(Vector3.RIGHT,lerpf(-.28+.36*split,.24*split,landing)*tuck)*shoe.basis
		pose_joint(rig,leg.hip,back*bent)
		pose_joint(rig,leg.knee,back*folded)
		pose_joint(rig,leg.foot,back*shoe)
