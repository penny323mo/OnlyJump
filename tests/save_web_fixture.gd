extends "res://game/ascent.gd"

# Web QA exports point their copied scene at this script. The normal scene
# never accepts these commands.
func web_command(args: Array) -> void:
	match str(args[0]) if not args.is_empty() else "":
		"qa_land":
			player.reset_at(art.stop_position(int(args[1]))+Vector3.UP*.18)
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
