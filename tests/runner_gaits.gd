extends "res://tests/route.gd"

func point(bone: String) -> Vector3:
	var p:=game.player
	return p.model.to_local(p.rig.to_global(p.rig.get_bone_global_pose(p.rig.find_bone(bone)).origin))

func run() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true
	var p:=game.player
	var clips:={}
	var steps:={}
	var hands:={}
	for id in ["courier","bun","fish","cone","dino","courier"]:
		p.costumes.select(id)
		for name in ["Idle","Walking","Running","ThumbsUp"]:
			var clip:=p.animations.get_animation(name)
			if not clips.has(name):
				clips[name]=clip
				steps[name]=[]
				hands[name]={}
				print("RIG ",name," duration ",clip.length," loop ",clip.loop_mode)
			if id=="courier" and not check(clips[name]==clip,"restore original clip"):return
			var mode:=Animation.LOOP_NONE if name=="ThumbsUp" else Animation.LOOP_LINEAR
			if not check(clip.length==clips[name].length and clip.loop_mode==mode,"period and end of "+name):return
			p.animations.play(name,0.)
			var sample:=[]
			for i in 16:
				p.animations.seek(clip.length*i/16.,true)
				var feet:=[point("Foot.L"),point("Foot.R")]
				if i>=steps[name].size():steps[name].append(feet)
				for side in 2:
					if not check(feet[side].distance_to(steps[name][i][side])<.0001,"same footfall"):return
				sample.append(point("Palm2.L"))
				sample.append(point("Palm2.R"))
			for other in hands[name]:
				var distance:=0.
				for j in sample.size():distance+=sample[j].distance_to(hands[name][other][j])
				distance/=sample.size()
				if other==id:
					if not check(distance<.0001,"unchanged original hands"):return
				elif not check(distance>.07,"distinct left/right "+name+" "+other+" / "+id+" "+str(distance)):return
			hands[name][id]=sample
		print("RIG ",id," idle, walk, sprint and summit")
	print("PASS five distinct upper-body cycles with unchanged feet, cadence and courier")
	quit()
