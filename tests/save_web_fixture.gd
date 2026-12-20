extends "res://game/ascent.gd"

# Web QA exports point their copied scene at this script. The normal scene
# never accepts these commands.
func web_command(args: Array) -> void:
	match str(args[0]) if not args.is_empty() else "":
		"qa_land":
			# Spawn above the raised black key and outside the floor snap
			# distance so the test gets a real landing after teleporting.
			var target:=int(args[1])
			player.reset_at(art.stop_position(target)+Vector3.UP*(.48 if target==9 else .18))
		"qa_camera_base":
			var offset:=Vector3(float(args[1]),-1.32,1.24).rotated(Vector3.UP,deg_to_rad(30.))
			player.reset_at(Islands.ROUTE[10]+offset)
			player.grab.rng.seed=2
			camera_yaw=deg_to_rad(30.)
			camera_pitch=deg_to_rad(20.)
			camera_reach=4.9
			player.aim=Vector2(-sin(camera_yaw),-cos(camera_yaw))
			game_camera(1./60.,true)
		"qa_sheet":
			camera_yaw=0.
			player.reset_at(art.stop_position(Islands.Branches.SHEET)+Vector3.LEFT*1.12)
		"qa_drop":
			ledge=16
			player.reset_at(art.stop_position(Islands.Branches.CARGO_NET)+Vector3.UP*2.)
		"qa_find":
			var id: int=int(args[1])
			if phase=="intro": start_run(0,not resume_point.is_empty())
			player.reset_at(art.lost_property.markers[id].global_position+Vector3.UP*.25)
		"qa_finish":
			if phase=="intro": start_run(0,not resume_point.is_empty())
			if phase!="playing": return
			elapsed=53.
			segment_ghost.enter_segment(20.,Islands.ROUTE[6],true)
			segment_ghost.exit_segment(22.,Islands.ROUTE[9])
			player.reset_at(Islands.ROUTE[24]+Vector3.UP*.25)
			player.jump_count=21
		_:
			super.web_command(args)
