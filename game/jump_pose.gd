extends RefCounted

# Add a stride to the in-place clip. Work in the runner's facing frame,
# never move the physics root or integrate a second flight trajectory.
var clock:=0.
var stride:=0.
var lead:=1
var launched:=false
var spine: int
var neutral: Transform3D
var twisted:=false

# The imported clip doesn't key the abdomen. Remove last tick's additive
# twist before sampling any animation, including a grab or a fresh start.
func release(rig: Skeleton3D) -> void:
	if twisted:
		rig.set_bone_pose(spine,neutral)
		twisted=false

func launch(speed: float, count: int) -> void:
	clock=0.
	stride=smoothstep(.2,4.7,speed)
	lead=count%2
	launched=true

func reset() -> void:
	launched=false
	clock=0.

# Rotate an existing segment toward a direction, keeping its authored
# length. The foot is a separate control, not a child of the shin.
func turn(pose: Transform3D, bone: Vector3, goal: Vector3, weight: float) -> Transform3D:
	var swing:=Quaternion(bone.normalized(),goal.normalized())
	pose.basis=Basis(Quaternion.IDENTITY.slerp(swing,weight))*pose.basis
	return pose

func apply(rig: Skeleton3D, model: Node3D, legs: Array, arms: Array, vertical: float, clearance: float, delta: float) -> void:
	clock+=delta
	var rise:=smoothstep(-2.,3.,vertical)
	var drive:=smoothstep(0.,.105,clock)*rise if launched else 0.
	var load:=smoothstep(0.,.14,clock)*(1.-smoothstep(-.3,4.,-vertical)) if launched else 0.
	var land:=1.-smoothstep(.08,.6,clearance) if vertical<0. else 0.
	var reach:=smoothstep(0.,.09,clock)*(1.-land*.86)
	var frame:=model.global_transform.affine_inverse()*rig.global_transform
	var back:=frame.affine_inverse()
	# Counter-rotate above the hips. The shoulders unwind as the runner
	# reaches for the next landing, without turning the camera or collider.
	neutral=rig.get_bone_pose(spine)
	twisted=true
	var shoulder:=frame*rig.get_bone_global_pose(spine)
	var twist:=(1. if lead==0 else -1.)*stride*drive
	shoulder.basis=Basis(Vector3.UP,.34*twist)*Basis(Vector3.BACK,.16*twist)*shoulder.basis
	rig.set_bone_global_pose(spine,back*shoulder)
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
		var balance:=Vector3(side*.91,-.28+side*.15*sin(clock*7.),.22)
		var arm_goal:=balance.lerp(sweep,drive)
		var fore_goal:=Vector3(side*.71,-.46,-.45).lerp(lift,drive)
		var posed:=turn(upper,arm_axis,arm_goal,reach)
		lower.origin=upper.origin+posed.basis*(upper.basis.inverse()*arm_axis)
		rig.set_bone_global_pose(arm[0],back*posed)
		rig.set_bone_global_pose(arm[1],back*turn(lower,wrist,fore_goal,reach))

		if not launched: continue
		var leg=legs[i]
		var thigh:=frame*rig.get_bone_global_pose(leg.hip)
		var shin:=frame*rig.get_bone_global_pose(leg.knee)
		var shoe:=frame*rig.get_bone_global_pose(leg.foot)
		var femur:=shin.origin-thigh.origin
		var calf:=shoe.origin-shin.origin
		var split:=stride*(1. if ahead else -1.)
		var knee:=Vector3(side*.14,-.58+.86*split,-.82-.92*split)
		var heel:=Vector3(side*.06,-.82-.12*split,.59-.49*split)
		var tuck:=load*(1.-land)
		var bent:=turn(thigh,femur,knee,tuck)
		shin.origin=thigh.origin+bent.basis*(thigh.basis.inverse()*femur)
		var folded:=turn(shin,calf,heel,tuck)
		shoe.origin=shin.origin+folded.basis*(shin.basis.inverse()*calf)
		shoe.basis=Basis(Vector3.RIGHT,(-.28+.36*split)*tuck)*shoe.basis
		rig.set_bone_global_pose(leg.hip,back*bent)
		rig.set_bone_global_pose(leg.knee,back*folded)
		rig.set_bone_global_pose(leg.foot,back*shoe)
