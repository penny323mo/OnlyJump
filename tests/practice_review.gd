extends SceneTree

const Review = preload("res://game/jump_review.gd")

func _initialize() -> void:
	var target:=Vector3.FORWARD*3.
	var review:=Review.new()
	for example in [
		[Vector3(0,0,-2),target,"不足"],
		[Vector3(0,0,-4),target,"過龍"],
		[Vector3(1,0,-3),target,"偏右"],
		[Vector3(-1,0,-3),target,"偏左"],
		[target,target+Vector3.LEFT,"移動平台"],
		[Vector3(0,0,1),target,"方向相反"],
	]:
		var end: Vector3=example[0]
		review.begin(7,Vector3.ZERO,target,Vector3.UP*6.4+end/.8,16.)
		review.record(end*.5+Vector3.UP,target,.4)
		review.record(end,example[1],.4)
		var result:=review.result("手提音響")
		if result.is_empty() or not result.hint.contains(example[2]) or not is_equal_approx(result.gap,1. if end.z<0. else 4.):
			printerr("FAIL practice review expected ",example[2]," got ",result)
			quit(1)
			return
	for i in 240:
		review.record(Vector3.DOWN*i,target,1./60.)
	var trace: Array=review.result("手提音響").samples
	if trace.size()>121 or trace.back()[0]-trace.front()[0]>2.:
		printerr("FAIL practice review exceeded two seconds")
		quit(1)
		return
	print("PASS practice miss direction, moving target and two-second limit")
	quit()
