extends SceneTree

# Cylindrical relief map beyond the limits of the playable city.
# R is distance into the hills, G is slope light, B is village lights.
# A carries the crest for bilinear filtering against the actual sky.
const WIDTH:=3072
const HEIGHT:=192
const LAYERS:=220
var field:=FastNoiseLite.new()

func _initialize() -> void:
	field.seed=1557
	field.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	field.frequency=.0039
	field.fractal_octaves=6
	field.fractal_gain=.50
	var surface:=Image.create_empty(WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
	var rng:=RandomNumberGenerator.new()
	rng.seed=533
	for x in WIDTH:
		var a:=TAU*(float(x)/WIDTH-.5)
		var bearing:=Vector2(sin(a),-cos(a))
		var toward:=pow(maxf(0.,bearing.dot(Vector2(-.37,-.929))),6.)
		var previous:=HEIGHT
		for j in LAYERS:
			var depth:=float(j)/LAYERS
			var ground:=bearing*(435.+j*2.7)
			var z:=field.get_noise_2dv(ground)
			var tier:=.024*sin(depth*21.-1.2)
			var hill:=.198*depth-.119+.068*z+tier-.052*toward
			var y:=clampi(roundi((.23-hill)*500.),1,HEIGHT)
			if y>=previous:continue
			var slope:=field.get_noise_2dv(ground+Vector2(-1.,-2.55))-z
			var direct:=clampf(.34-7.2*slope,.03,1.)
			var city:=clampf((.016-hill)*32.,0.,1.)*smoothstep(-.27,.18,z)
			for row in range(y,previous):
				var edge:=exp(-.13*(row-y))
				var scatter:=.77+.19*edge+.08*rng.randf()
				var light:=rng.randf_range(.22,.98) if rng.randf()<city*.185 else 0.
				surface.set_pixel(x,row,Color(depth,direct*scatter,light,1.))
			previous=y
	surface.fix_alpha_edges()
	quit(surface.save_webp("res://assets/city/headlands.webp",true,.93))
