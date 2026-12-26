extends CharacterBody3D

const SpringPad = preload("res://game/spring_pad.gd")
const PlayableKeyboard = preload("res://game/playable_keyboard.gd")
const JumpPose = preload("res://game/jump_pose.gd")
const ToyTrack = preload("res://game/toy_track.gd")
const LedgeGrab = preload("res://game/ledge_grab.gd")
const COURIER = preload("res://assets/character/courier.glb")
const WALK_SPEED := 3.65
const RUN_SPEED := 6.45
const JUMP_SPEED := 6.4
const GRAVITY := 16.0
const GLIDE_FALL_SPEED := 2.1
const TIMER_EPSILON := .00001
const GROUND_ACCEL := 25.0
const STANDING_PUSH := 2.85
const AIR_STEER := 2.8
const AIR_BRAKE := 9.0
const FOOT_RADIUS := 0.285
const BODY_HEIGHT := 1.18
const COYOTE_TIME := 0.12
const EDGE_BONUS := 0.05
const BUFFER_TIME := 0.13
const REBOUND_TICKS := 4
const ABILITY_SECONDS := {"double":15,"jet":3,"glide":6}
const MAX_DOUBLE_CHARGES := 3

var aim := Vector2(0.45,-0.89).normalized()
var grounded_ledge := -1
var standing_platform: Node3D
var resume_on_carrier := false
var detach_on_move := false
var local_foot := Vector3.ZERO
var platform_yaw := 0.0
var spring_pad: SpringPad
var track: ToyTrack
var track_velocity := Vector3.ZERO
var ability := ""
var ability_time := 0.0
var jet_armed := false
var jet_ceiling := 0.
var double_charges := 0
var extra_jump := true
var exhaust := Node3D.new()
var grab := LedgeGrab.new()
var hook := preload("res://game/grappling_hook.gd").new()
const Wardrobe=preload("res://game/costumes.gd")
var costumes := Wardrobe.new()
var run_trait:=Wardrobe.Trait.BALANCED
var rig: Skeleton3D
var arms: Array[PackedInt32Array] = []
var jump_count := 0
var jump_buffer := 0.0
var grace := 0.0
var extended_step := false
var tap_direction := Vector2.ZERO
var trim_contact:=KinematicCollision3D.new()
var rebound_query := PhysicsTestMotionParameters3D.new()
var rebound_contact := PhysicsTestMotionResult3D.new()
var air_speed := 0.0
var runup_time := 0.0
var model := Node3D.new()
var stunt_pivot := Node3D.new()
const STUNT_SECONDS := .47
var stunt_time := 0.
var stunt_axis := Vector3.ZERO
var flames := Node3D.new()
var animations: AnimationPlayer
var pose := ""
var foot_shadow := preload("res://game/foot_shadow.gd").new()
var stance := preload("res://game/ground_stance.gd").new()
var flight := JumpPose.new()
var heading := Node3D.new()
signal landed(ledge: int, strength: float)
signal jumped(from_spring: bool, ground_jump: bool)

func build(art) -> void:
	hook.build(art)
	floor_snap_length = 0.21
	floor_stop_on_slope = true
	floor_max_angle = deg_to_rad(48)
	# A flat sole keeps partial contact on ledges instead of rolling off a capsule.
	var hit := CollisionShape3D.new()
	var sole := CylinderShape3D.new()
	sole.radius = FOOT_RADIUS
	sole.height = BODY_HEIGHT
	hit.shape = sole
	hit.position.y = sole.height/2
	add_child(hit)
	add_child(model)
	var courier: Node3D = COURIER.instantiate()
	model.add_child(stunt_pivot)
	stunt_pivot.position.y=.57
	stunt_pivot.add_child(courier)
	courier.position.y=-stunt_pivot.position.y
	courier.scale = Vector3.ONE*.285
	courier.rotation.y = PI
	rig = courier.find_children("*","Skeleton3D",true,false)[0]
	animations = courier.find_children("*","AnimationPlayer",true,false)[0]
	costumes.setup(art,rig,model,animations)
	stance.build(rig,costumes.parts)
	flight.spine=rig.find_bone("Abdomen")
	model.add_child(exhaust)
	exhaust.add_child(flames)
	for side: float in [-1,1]:
		var nozzle:=Vector3(side*.155,.37,.17)
		art.cone(exhaust,nozzle+Vector3.UP*.12,.25,.083,.088,"4c646a",12)
		art.cone(flames,nozzle-Vector3.UP*.13,.27,.015,.071,"ffac31",12)
		art.cone(flames,nozzle-Vector3.UP*.067,.14,.028,.057,"fff2a9",12)
	exhaust.hide()
	for side in ["L","R"]:
		arms.append(PackedInt32Array([rig.find_bone("UpperArm."+side),rig.find_bone("LowerArm."+side),rig.find_bone("Palm2."+side)]))
	for clip in ["Idle","Walking","Running"]:
		animations.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	set_pose("Idle")
	get_parent().add_child(heading)
	for side in [-1,1]:
		art.tube(heading,Vector3(0,0,-0.85),Vector3(side*.16,0,-0.60),.034,"f5ab43")

func reset_at(p: Vector3) -> void:
	costumes.set_reach(0.)
	costumes.set_portrait(false)
	if pose in ["ThumbsUp","Dance","Wave","Yes"]:
		animations.clear_queue()
		animations.play("Idle",0.)
		pose="Idle"
		model.rotation=Vector3.ZERO
	flight.release(rig)
	flight.reset()
	flight.bank=0.
	flight.pitch=0.
	stance.release()
	foot_shadow.hide()
	end_grab_pose()
	set_pose("Idle")
	grab.reset()
	position = p + Vector3.UP*0.035
	velocity = Vector3.ZERO
	aim = Vector2(0.45,-0.89).normalized()
	jump_buffer = 0
	grace = 0
	extended_step = false
	jump_count = 0
	runup_time = 0.
	model.rotation.x = 0.
	grounded_ledge = -1
	standing_platform = null
	resume_on_carrier = false
	detach_on_move = true
	spring_pad = null
	track = null
	track_velocity = Vector3.ZERO
	stop_stunt()
	equip("")

func equip(id: String) -> void:
	hook.release()
	# Picking up a power after walking off a lip must not turn its first
	# use into a free ground jump. Keep any ordinary grace still left.
	if extended_step and not id.is_empty():
		grace=maxf(0.,grace-EDGE_BONUS)
		extended_step=false
	ability=id
	double_charges=MAX_DOUBLE_CHARGES if id=="double" else 0
	ability_time=float(ABILITY_SECONDS.get(id,0))
	jet_armed=id=="jet"
	extra_jump=true
	exhaust.visible=id=="jet"
	flames.hide()

func request_jump(move: Vector2) -> void:
	if spring_pad: return
	if grab.active:
		grab.pull_up()
		return
	# A finger can lift between the tap and the next fixed physics tick.
	tap_direction = move
	jump_buffer = BUFFER_TIME

func ground_at(point: Vector3, depth: float) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(point+Vector3.UP*.16,point+Vector3.DOWN*depth)
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func launch_horizontal(horizontal: Vector2, direction: Vector2) -> Vector2:
	if not is_on_floor(): return horizontal
	if track: horizontal = Vector2(track_velocity.x,track_velocity.z)
	if horizontal.length_squared()<.04: return direction*STANDING_PUSH
	if track or runup_time >= .13: return horizontal
	# The first few run-up ticks should never launch shorter than the same
	# stick from rest. Keep analog precision and momentum on sideways turns.
	var push := direction * STANDING_PUSH
	if horizontal.length_squared() < push.length_squared() and horizontal.normalized().dot(direction.normalized()) > .85:
		return horizontal.lerp(push,1.-smoothstep(.09,.13,runup_time))
	return horizontal

func takeoff_rise() -> float:
	return clampf(track_velocity.y,0.,1.65) if track and is_on_floor() else 0.

# The metal top has several overlapping seams a few millimetres tall.
# Check the whole boot at the requested position. Clear a seam only when
# the same deck is still under the next step, never while leaving the edge.
func step_on_camera(horizontal: Vector2, delta: float) -> void:
	var body:=stance.support as StaticBody3D
	if not body or body.get_meta("ledge",-1)!=10:return
	# Only the thin top plate, excluding the lower lens and the viewfinder.
	if absf(global_position.y-body.global_position.y)>.04:return
	var travel:=Vector3(horizontal.x,0.,horizontal.y)*delta
	if not test_move(global_transform,travel,trim_contact,safe_margin,true) or trim_contact.get_collider()!=body:return
	const CLEARANCE:=.025
	var step:=global_transform
	step.origin.y+=CLEARANCE
	if test_move(step,travel,null,safe_margin,true):return
	step.origin+=travel
	if not test_move(step,Vector3.DOWN*(CLEARANCE+.005),trim_contact,safe_margin,true):return
	if trim_contact.get_collider()!=body or trim_contact.get_normal().y<cos(floor_max_angle):return
	var lift:=CLEARANCE+trim_contact.get_travel().y
	if lift>=-.001:move_and_collide(Vector3.UP*(maxf(0.,lift)+.004))

func reel_step(horizontal: Vector2, delta: float, launching: bool) -> float:
	# The wooden flange is a 16 cm stair. Only lift a moving, planted
	# boot whose next stride actually reaches the uphill rim of this reel.
	var support:=stance.support as StaticBody3D
	# On a convex tread the solver can briefly lose the floor manifold.
	# Confirm actual contact beneath the sole before considering a step.
	var verify:=not support
	if verify: support=ground_at(global_position,.11).get("collider") as StaticBody3D
	if not support or not support.has_meta("reel_exit"):return 0.
	var local:=support.to_local(global_position)
	var speed:=support.global_basis.inverse()*Vector3(horizontal.x,0.,horizontal.y)
	if speed.x>=-.001 or local.x< -1.145:return 0.
	# A rising foot can meet the corner on the *second* tick. Only step
	# by the clearance missing at impact, never add to the jump impulse.
	var contact:=maxf(0.,(1.145+local.x-FOOT_RADIUS)/-speed.x)
	if contact>delta*(2. if launching else 1.):return 0.
	if verify:
		var sole:=support.to_global(Vector3(local.x,local.y,move_toward(local.z,0.,FOOT_RADIUS)))
		var tread:=ground_at(sole,.025)
		if tread.get("collider")!=support or absf(tread.position.y-sole.y)>.03:return 0.
	# The flange curves across the width of the boot. Clear the highest
	# part under the sole, not only the lower point under its centre.
	var across:=move_toward(local.z+speed.z*contact,0.,FOOT_RADIUS)
	var lip:=support.to_global(Vector3(-1.23,local.y+.22,across))
	var hit:=ground_at(lip,.28)
	if hit.get("collider")!=support or hit.normal.y<cos(floor_max_angle):return 0.
	var step: float=hit.position.y-global_position.y
	if step<=.003 or step>=.20:return 0.
	if launching:step-=contact*(JUMP_SPEED-GRAVITY*delta)
	return maxf(0.,step+.009)

func brush_lip(horizontal: Vector2, delta: float) -> void:
	# Keep the actual slide and height. Across the low seat we can lose
	# the whole standing push before the boot clears the cushion. At
	# the keyboard carry only a last-tick graze, never a head-on hit.
	if get_slide_collision_count()==0:return
	var first:=get_slide_collision(0)
	var body:=first.get_collider()
	var normal:=first.get_normal()
	if not body or absf(normal.y)>.001:return
	var cushion: bool=grounded_ledge==0 and body.get_meta("ledge",-1)==1
	if not cushion and not (grounded_ledge==8 and body.has_meta("keyboard_case")):return
	for i in range(1,get_slide_collision_count()):
		var hit:=get_slide_collision(i)
		if hit.get_collider()!=body or normal.dot(hit.get_normal())<.999:return
	var axis:=Vector2(normal.x,normal.z).normalized()
	var incoming:=horizontal.dot(axis)
	if incoming>=-.2:return
	var rise:=FOOT_RADIUS*2. if cushion else 0.
	var top:=ground_at(global_position-normal*(FOOT_RADIUS+.012)+Vector3.UP*rise,rise+velocity.y*delta)
	if top.get("collider")!=body or top.normal.y<cos(floor_max_angle):return
	var gap: float=top.position.y-global_position.y
	# A slide can start just below the edge and finish above it.
	var reachable:=minf(rise,velocity.y**2/(2.*GRAVITY)) if cushion else minf(.05,(velocity.y-GRAVITY*delta)*delta)
	if gap>reachable:return
	if cushion:incoming=maxf(incoming,-STANDING_PUSH)
	var current:=Vector2(velocity.x,velocity.z)
	var carried:=current+axis*minf(0.,incoming*.96-current.dot(axis))
	velocity.x=carried.x
	velocity.z=carried.y

func takeoff_carry() -> Vector3:
	var floor_body:=stance.support as PhysicsBody3D
	if floor_body and not get_platform_angular_velocity().is_zero_approx():
		# Use the same planted support even on a floor-snap tick with no new
		# slide contact. Takeoff uses the runner's centre, not a manifold rim.
		var state:=PhysicsServer3D.body_get_direct_state(floor_body.get_rid())
		if state and not state.angular_velocity.is_zero_approx():
			return state.get_velocity_at_local_position(global_position-state.transform.origin)
	return get_platform_velocity()

func coasting() -> bool:
	return track and is_on_floor() and track_velocity.length_squared()>.64

func ordinary_footing() -> bool:
	# Moving a stick deliberately releases the stored carrier latch, but the
	# runner can still be on that same moving surface.
	return not (spring_pad or track or standing_platform or (stance.support and
		(stance.support.has_meta("mobile_surface") or stance.support is SpringPad)))

func fall_speed(vertical: float, gliding: bool, delta: float) -> float:
	var next:=vertical-GRAVITY*delta
	return maxf(next,-GLIDE_FALL_SPEED) if gliding else next

func air_brake_amount(horizontal: Vector2, move: Vector2) -> float:
	var input_strength := move.length()
	if input_strength <= .58 or horizontal.dot(move) >= 0.: return 0.
	var opposition := -horizontal.normalized().dot(move / input_strength)
	return smoothstep(.58,.95,input_strength)*smoothstep(.45,.9,opposition)

func steer_in_air(horizontal: Vector2, move: Vector2, speed: float, delta: float, gliding_down: bool) -> Vector2:
	if not move.is_zero_approx():
		# Deliberate counter-steering takes speed away. Only ordinary air
		# steering can add speed in a new direction after coming to a stop.
		var brake := air_brake_amount(horizontal,move)
		var braking:=13.5 if run_trait==Wardrobe.Trait.BRAKE and ability.is_empty() else AIR_BRAKE
		var steering:=AIR_STEER
		if run_trait==Wardrobe.Trait.TURN and ability.is_empty() and brake==0.:
			# Add authority across the arc, not an extra forward boost.
			steering+=absf(horizontal.normalized().cross(move.normalized()))
		horizontal=horizontal.move_toward(Vector2.ZERO,braking*brake*delta)
		var target := move.normalized()*maxf(speed,1.05)
		horizontal=horizontal.move_toward(target,steering*move.length()*delta)
	return horizontal.limit_length(WALK_SPEED) if gliding_down else horizontal

func landing_before_air_action(horizontal: Vector2, move: Vector2, delta: float) -> bool:
	if velocity.y >= 0.: return false
	# Sweep the whole sole so a narrow rim counts when it can support the
	# runner. Side hits and empty space leave the airborne power available.
	var ticks := mini(REBOUND_TICKS,floori(jump_buffer/delta))
	var vertical := velocity.y
	rebound_query.from = global_transform
	rebound_query.margin = safe_margin
	rebound_query.max_collisions = 4
	var floor_y := cos(floor_max_angle)
	for tick in ticks:
		vertical = fall_speed(vertical,false,delta)
		horizontal = steer_in_air(horizontal,move,air_speed,delta,false)
		rebound_query.motion = Vector3(horizontal.x,vertical,horizontal.y)*delta
		if PhysicsServer3D.body_test_motion(get_rid(),rebound_query,rebound_contact):
			for i in rebound_contact.get_collision_count():
				var collider := rebound_contact.get_collider(i)
				if collider and collider.has_meta("ledge") and rebound_contact.get_collision_normal(i).y>=floor_y:
					return true
			return false # The first collision is a wall or underside.
		rebound_query.from.origin += rebound_query.motion
	return false

func settle_on_platform(body: Node3D) -> void:
	if body!=standing_platform:
		local_foot=body.to_local(global_position)
	else:
		# The solver carries us along the instantaneous tangent. Keep the sole
		# at its place on the rotating deck without pulling it through a wall.
		var correction:=(body.to_global(local_foot)-global_position).slide(get_floor_normal())
		if not correction.is_zero_approx() and move_and_collide(correction):
			local_foot=body.to_local(global_position)
		var turn:=angle_difference(platform_yaw,body.global_rotation.y)
		aim=aim.rotated(-turn)
		model.rotation.y+=turn
	standing_platform=body
	platform_yaw=body.global_rotation.y

func step(delta: float, move: Vector2, running: bool, camera: Camera3D) -> void:
	flight.release(rig)
	if ability_time>0 and not jet_armed:
		ability_time=maxf(0.,ability_time-delta)
		if ability_time<TIMER_EPSILON: equip("")
	if grab.active:
		grab.advance(self,delta,move,FOOT_RADIUS)
		pose_on_ledge()
		if not grab.active: end_grab_pose()
		return
	var on_floor_before := is_on_floor()
	if not on_floor_before or (move.is_zero_approx() and jump_buffer<=0.):
		runup_time = 0.
	elif not move.is_zero_approx():
		runup_time += delta
	# The first tick after a pause restores the physics server's carrier
	# velocity. Keep an immediate takeoff buffered until that contact updates.
	var restore_carry := resume_on_carrier and on_floor_before and jump_buffer>0.
	resume_on_carrier=false
	if spring_pad and (not on_floor_before or grounded_ledge!=spring_pad.get_meta("ledge")):
		spring_pad=null
	if on_floor_before:
		extended_step=run_trait==Wardrobe.Trait.EDGE and ability.is_empty() and ordinary_footing()
		grace=COYOTE_TIME+(EDGE_BONUS if extended_step else 0.)
		extra_jump = true
	else: grace = maxf(0,grace-delta)
	var horizontal := Vector2(velocity.x,velocity.z)
	if move.length_squared() > .016: aim = move.normalized()
	var boosted := spring_pad!=null and not spring_pad.loading
	var sliding := false
	var air_action_pending := jump_buffer>0. and not on_floor_before and grace<=0.
	var air_jump := ability=="double" and extra_jump and air_action_pending and not landing_before_air_action(horizontal,move,delta)
	if ability=="hook" and air_action_pending:
		if hook.time_left<=0 and hook.can_attach(self,camera):
			jump_buffer=0.
			hook.attach()
			grab.attempt=LedgeGrab.Attempt.NONE
		elif hook.time_left>0. or not landing_before_air_action(horizontal,move,delta):
			jump_buffer=0.
	if hook.time_left>0 and not hook.clear_line(self): equip("")
	var pulling := hook.time_left>0
	var on_reel:=grounded_ledge==15 and (on_floor_before or (grace>0. and velocity.y<=0. and not pulling and not jet_armed))
	if jump_buffer>0 and jet_armed:
		jet_armed=false
		flames.show()
		jump_buffer=0
		jet_ceiling=global_position.y+2.5
		velocity.y=clampf(velocity.y,1.25,2.45)
		air_speed=maxf(horizontal.length(),WALK_SPEED)
		grab.attempt=LedgeGrab.Attempt.NONE
		grace=0
		jump_count+=1
		jumped.emit(false,false)
	if spring_pad and spring_pad.loading:
		horizontal=Vector2.ZERO
		velocity.y=-.5
	elif pulling:
		var pulled:=hook.pull(self,delta)
		velocity.y=minf(pulled.y-GRAVITY*delta,JUMP_SPEED)
		horizontal=Vector2(pulled.x,pulled.z)
		air_speed=horizontal.length()
		var toward:=hook.anchor.global_position-global_position
		aim=Vector2(toward.x,toward.z).normalized()
	elif ability=="jet" and not jet_armed:
		spring_pad=null
		var lift:=clampf((jet_ceiling-global_position.y)*2.8,0.,2.45)
		velocity.y=move_toward(velocity.y,lift,delta*19)
		horizontal=horizontal.move_toward(move*3.05,delta*9)
	elif restore_carry:
		velocity.y=0.
	elif boosted or (jump_buffer>0 and (grace>0 or air_jump)):
		if air_jump and not boosted:
			extra_jump=false
			double_charges-=1
			if double_charges==0: equip("")
			stunt_axis=Vector3.UP if tap_direction.is_zero_approx() else Vector3.LEFT
			stunt_time=STUNT_SECONDS
		jump_buffer = 0
		grace = 0
		if boosted:
			horizontal = Vector2(spring_pad.impulse.x,spring_pad.impulse.z)
			velocity.y = spring_pad.impulse.y-.5*GRAVITY*delta
			spring_pad = null
		else:
			var push := tap_direction if move.is_zero_approx() else move
			horizontal = launch_horizontal(horizontal,push)
			velocity.y = JUMP_SPEED+takeoff_rise()-.5*GRAVITY*delta
		air_speed = horizontal.length()
		grab.attempt=LedgeGrab.Attempt.JUMP
		jump_count += 1
		if air_jump: flight.reset()
		else: flight.launch(air_speed,jump_count)
		jumped.emit(boosted,not boosted and not air_jump)
	elif on_floor_before:
		# Ground contact below clears this unless the step actually leaves the rim.
		grab.attempt=LedgeGrab.Attempt.SLIP
		var speed_limit:=RUN_SPEED if running else WALK_SPEED
		velocity.y=0.
		if track:
			sliding=true
			track_velocity=track.slide_step(global_position,track_velocity,get_floor_normal(),move,running,GRAVITY,speed_limit,delta)
			horizontal=Vector2(track_velocity.x,track_velocity.z)
			velocity.y=track_velocity.y
			if move.is_zero_approx() and horizontal.length_squared()>.64: aim=horizontal.normalized()
		elif move.is_zero_approx():
			horizontal = Vector2.ZERO
		else:
			var target := move*speed_limit
			var direction := Vector3(move.x,0,move.y).normalized()
			var support := ground_at(position+direction*(FOOT_RADIUS+.16),.34)
			if support.is_empty() or support.normal.y<.65:
				target *= .88 if running else .46
			var acceleration:=GROUND_ACCEL
			if run_trait==Wardrobe.Trait.START and running and ability.is_empty() and ordinary_footing() and horizontal.dot(target)>=0. and horizontal.length_squared()<target.length_squared():
				acceleration=31.
			horizontal = horizontal.move_toward(target,acceleration*delta)
		air_speed = horizontal.length()
	else:
		var gliding:=ability=="glide"
		velocity.y=fall_speed(velocity.y,gliding,delta)
		# Releasing the stick keeps the current momentum. Strong reverse
		# input sheds speed while small adjustments steer the arc.
		horizontal = steer_in_air(horizontal,move,air_speed,delta,gliding and velocity.y<0.)
		if horizontal.length_squared()>.36: aim=horizontal.normalized()
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	jump_buffer = maxf(0,jump_buffer-delta)
	var falling_speed := velocity.y
	# A vertical jumper can reach the rim in front of their chest.
	var reach := Vector2(-model.basis.z.x,-model.basis.z.z) if horizontal.is_zero_approx() else horizontal
	# A slipping player can turn their hands back while still travelling outwards.
	if grab.attempt==LedgeGrab.Attempt.SLIP:
		reach=-horizontal if grab.manual and move.is_zero_approx() else move
	# The flat sole is wider than a black key. Give a planted stride room
	# to clear the adjacent lip; normal floor snap plants it on the new key.
	if on_floor_before and velocity.y==0. and not horizontal.is_zero_approx() and stance.support is PlayableKeyboard.PianoKey:
		var next_foot:=position+Vector3(horizontal.x,0.,horizontal.y)*delta
		var next_key:=ground_at(next_foot,.16)
		if next_key.get("collider") is PlayableKeyboard.PianoKey:
			move_and_collide(Vector3.UP*.09)
	if grounded_ledge==10 and on_floor_before and velocity.y==0. and not horizontal.is_zero_approx():
		step_on_camera(horizontal,delta)
	if on_reel and not horizontal.is_zero_approx():
		var step_height:=reel_step(horizontal,delta,velocity.y>0.)
		if step_height>0.:move_and_collide(Vector3.UP*step_height)
	# A teleport leaves the previous floor cached until the next slide. Its
	# velocity must not carry the runner sideways at the new spawn point.
	if detach_on_move:
		var floor_layers:=platform_floor_layers
		platform_floor_layers=0
		move_and_slide()
		platform_floor_layers=floor_layers
		detach_on_move=false
	else:
		move_and_slide()
		# On the stationary camera rim a zero slide may drop the floor for
		# one tick. Recheck with one real gravity step, never after a reset,
		# jump, pull, input or displacement. The pose rig can release a foot
		# even while the player's sole is still supported.
		if grounded_ledge==10 and on_floor_before and not is_on_floor() and not pulling \
				and move.is_zero_approx() and falling_speed==0. and horizontal.is_zero_approx() \
				and get_position_delta().is_zero_approx():
			velocity.y=-GRAVITY*delta
			move_and_slide()
	if (grounded_ledge==8 or grounded_ledge==0) and not pulling and velocity.y>0. and is_on_wall_only():
		brush_lip(horizontal,delta)
	# Uphill tangents have positive Y, which disables automatic floor snap.
	if sliding and not is_on_floor(): apply_floor_snap()
	if not is_on_floor():
		standing_platform=null
		track=null
	if pulling:
		if hook.time_left<=0 or get_slide_collision_count()>0 or hook.chest(self).distance_to(hook.anchor.global_position)<.38:
			equip("")
	var floor_contact: KinematicCollision3D
	if is_on_floor():
		flight.reset()
		grab.attempt=LedgeGrab.Attempt.NONE
		stop_stunt()
		for i in get_slide_collision_count():
			var contact := get_slide_collision(i)
			var body := contact.get_collider() as Node3D
			if contact.get_normal().y < .66 or not body or not body.has_meta("ledge"): continue
			floor_contact=contact
			if body!=track:
				track=body as ToyTrack
				if track:
					track_velocity=Vector3(horizontal.x,falling_speed,horizontal.y).slide(contact.get_normal()).limit_length(ToyTrack.MAX_SPEED)
			if move.is_zero_approx() and body.has_meta("mobile_surface"): settle_on_platform(body)
			else: standing_platform=null
			var index := int(body.get_meta("ledge"))
			if index != grounded_ledge or not on_floor_before:
				grounded_ledge = index
				var incoming:=Vector3(horizontal.x,falling_speed,horizontal.y)
				var closing_speed:=(contact.get_collider_velocity()-incoming).dot(contact.get_normal())
				var strength:=smoothstep(1.7,10.5,closing_speed) if not on_floor_before else 0.
				if not on_floor_before and falling_speed<-.7 and body is SpringPad:
					if body.start_stroke(global_position,incoming,GRAVITY):
						spring_pad=body
						jump_buffer=0.
				if not spring_pad and strength>0.: stance.land(strength)
				landed.emit(index,strength)
			break
	elif falling_speed<-.2 and falling_speed> -8.5 and grab.try_catch(self,reach,grounded_ledge,FOOT_RADIUS):
		stop_stunt()
		velocity=Vector3.ZERO
		grace=0
		jump_buffer=0
		animations.speed_scale=1.
		animations.play("Jump")
		animations.seek(.18,true)
		animations.pause()
		heading.hide()
		foot_shadow.hide()
		stance.release()
		pose_on_ledge()
		return
	if stunt_time>0:
		stunt_time=maxf(0,stunt_time-delta)
		var angle:=TAU*smoothstep(0,1,1.-stunt_time/STUNT_SECONDS)
		stunt_pivot.basis=Basis(stunt_axis,angle) if stunt_time>0 else Basis.IDENTITY
	animate(delta,move,running,floor_contact)
	if hook.time_left>0:
		var arm:=arms[1]
		var target:=rig.to_local(hook.anchor.global_position)
		aim_bone(arm[0],arm[1],target)
		aim_bone(arm[1],arm[2],target)
		hook.draw_line(rig.to_global(rig.get_bone_global_pose(arm[2]).origin))

func stop_stunt() -> void:
	stunt_time=0
	stunt_pivot.basis=Basis.IDENTITY

func end_grab_pose() -> void:
	if animations and (grab.active or not animations.is_playing()):
		model.rotation.x=0
		pose=""
		set_pose("Idle")

func pose_on_ledge() -> void:
	aim=Vector2(grab.forward.x,grab.forward.z).normalized()
	model.rotation.y=atan2(-aim.x,-aim.y)
	model.rotation.x=-.20*sin(PI*grab.climb_progress())
	for i in arms.size():
		var arm := arms[i]
		var upper := rig.get_bone_global_pose(arm[0]).origin
		var elbow := rig.get_bone_global_pose(arm[1]).origin
		var palm := rig.get_bone_global_pose(arm[2]).origin
		var target := rig.to_local(grab.hands[i])
		var toward := upper.direction_to(target)
		# Solve the two arm segments towards a stationary handhold.
		# Bend the elbow outwards as the body rises through the pull-up.
		var a := upper.distance_to(elbow)
		var b := elbow.distance_to(palm)
		var d := clampf(upper.distance_to(target),absf(a-b)+.00001,a+b-.00001)
		var along := (a*a+d*d-b*b)/(2*d)
		var side := -1 if i==0 else 1
		var pole := rig.global_basis.inverse()*(grab.forward.cross(Vector3.UP)*side+Vector3.DOWN*.7-grab.forward*.5)
		var bend := pole.slide(toward).normalized()
		var bent := upper+toward*along+bend*sqrt(maxf(0.,a*a-along*along))
		aim_bone(arm[0],arm[1],bent)
		aim_bone(arm[1],arm[2],target)

func aim_bone(bone: int, child: int, target: Vector3) -> void:
	var xform := rig.get_bone_global_pose(bone)
	var from := xform.origin.direction_to(rig.get_bone_global_pose(child).origin)
	var to := xform.origin.direction_to(target)
	if from.is_zero_approx() or to.is_zero_approx(): return
	xform.basis=Basis(Quaternion(from,to))*xform.basis
	JumpPose.pose_joint(rig,bone,xform)

func animate(delta: float, move: Vector2, running: bool, floor_contact: KinematicCollision3D) -> void:
	var heading_target:=atan2(-aim.x,-aim.y)
	var yaw_error:=angle_difference(model.rotation.y,heading_target)
	model.rotation.y = lerp_angle(model.rotation.y,heading_target,minf(1,delta*(26 if is_on_floor() else 20)))
	# Let the shoulders lead a running takeoff, then unfold before touchdown.
	# The lean only poses the model; the feet and the landing guide use physics.
	var lean := 0.
	if not is_on_floor() and hook.time_left<=0. and not jet_armed and stunt_time<=0.:
		var horizontal := Vector2(velocity.x,velocity.z)
		var speed := horizontal.length()
		lean = -.24*smoothstep(0.,RUN_SPEED,speed)*smoothstep(-1.8,4.8,velocity.y)
		if ability!="jet":
			lean += .23*air_brake_amount(horizontal,move)*smoothstep(.6,2.2,speed)
	model.rotation.x = lerpf(model.rotation.x,lean,1.-exp(-20.*delta))
	var hit := ground_at(global_position,10)
	if not is_on_floor() or spring_pad: animations.speed_scale=1.
	if spring_pad:
		# Both feet stay planted through the crouch in the standing-up clip.
		if pose!="Standing":
			pose="Standing"
			animations.play(pose,0.)
			animations.pause()
		animations.seek((1.-spring_pad.load_fraction())*.32,true)
	elif coasting() and move.is_zero_approx():
		if pose!="Sliding":
			pose="Sliding"
			animations.play("Standing",0.)
			animations.seek(.13,true)
			animations.pause()
	elif not is_on_floor():
		if pose!="Airborne":
			pose="Airborne"
			animations.play(pose,0.)
			animations.pause()
		# Extend at takeoff, tuck at the apex and reach for the actual floor.
		var phase:=clampf((JUMP_SPEED-velocity.y)/(2.*JUMP_SPEED),0.,1.)
		var sample_time:=lerpf(.225,.50,phase)
		var clearance:=global_position.y-float(hit.position.y) if not hit.is_empty() else INF
		if velocity.y<0.:
			sample_time=lerpf(.50,sample_time,smoothstep(.10,.55,clearance))
		animations.seek(sample_time,true)
		if stunt_time<=0. and hook.time_left<=0. and (ability!="jet" or jet_armed):
			flight.apply(rig,model,stance.legs,arms,velocity.y,clearance,delta,costumes.key)
	elif move.length_squared()>.016: set_pose("Running" if running else "Walking")
	else: set_pose("Idle")
	heading.visible = not spring_pad and is_on_floor() and move.length_squared()>.016
	heading.position = position+Vector3.UP*.055
	heading.rotation.y = atan2(-aim.x,-aim.y)
	# A centre ray beyond the lip can miss, or hit a lower rung of the same object.
	if floor_contact:
		var surface:=floor_contact.get_position()
		var body:=floor_contact.get_collider()
		if hit.get("collider")!=body or absf(hit.position.y-surface.y)>FOOT_RADIUS*tan(floor_max_angle)+safe_margin:
			hit={"position":surface,"collider":body}
	stance.sample_floor(self,floor_contact,hit,delta)
	# Keep gait in phase through sprint changes and match cadence to actual
	# ground speed. Air, grab and spring clips retain their authored timing.
	if is_on_floor() and not spring_pad and pose!="Sliding":
		var pace:=Vector2(velocity.x,velocity.z).length()
		flight.lean(rig,model,pace,yaw_error,stance.compression,delta)
		if pose in ["Walking","Running"]:
			animations.speed_scale=clampf(pace*(.375 if running else .50),.61,2.45)
	foot_shadow.project(global_position,hit)

func celebrate(arrival: String) -> void:
	costumes.set_portrait(true)
	flight.release(rig)
	stance.release()
	stop_stunt()
	heading.hide()
	set_pose({"aboard":"ThumbsUp","gold":"Dance","late":"Wave"}.get(arrival,"Yes"))
	animations.queue("Idle")

func set_pose(next: String) -> void:
	if next != pose:
		var striding:=next in ["Running","Walking"]
		var sync:=striding and pose in ["Running","Walking"]
		var cycle:=animations.current_animation_position/animations.current_animation_length if sync else 0.
		pose = next
		animations.speed_scale=1.
		animations.play(next,.055 if striding else .10)
		if sync: animations.seek(cycle*animations.current_animation_length,true)
