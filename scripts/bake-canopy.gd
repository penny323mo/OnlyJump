extends SceneTree

# One spray for the roadside banyans. R is direct light, G is bounced
# light, B is green pigmentation (zero on wood). Filtering the coverage
# channel keeps the crown contiguous as individual leaves become subpixel.
const SIZE:=512
var image:=Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGBA8)
var rng:=RandomNumberGenerator.new()

func stroke(p: Vector2, end: Vector2, width: float, tone: Color, leaf:=false) -> void:
	var along:=end-p
	var normal:=along.normalized().orthogonal()
	var steps:=ceili(along.length()*1.4)
	for i in steps:
		var k:=float(i)/steps
		var radius:=width*(sin(PI*k) if leaf else 1.-.65*k)
		var centre:=p+along*k
		for j in range(-ceili(radius),ceili(radius)+1):
			var spot:=Vector2i(centre+normal*j)
			if spot.x<2 or spot.y<2 or spot.x>=SIZE-2 or spot.y>=SIZE-2:continue
			var value:=tone
			if leaf and j<0: value.r*=.66
			image.set_pixelv(spot,value)

func sprig(a: Vector2, end: Vector2, level: int) -> void:
	var span:=end-a
	var turn:=span.orthogonal()*rng.randf_range(-.14,.14)
	var mid:=a+span*.51+turn
	var tint:=Color(.14,.29,.0)
	stroke(a,mid,1.+level*1.23,tint)
	stroke(mid,end,.8+level*.83,tint)
	if level==0:
		var sun:=clampf(.9-end.y/SIZE+rng.randf_range(-.15,.25),.08,.95)
		for i in 26:
			var pos:=mid.lerp(end,rng.randf_range(-.25,1.)) + Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(0.,18.)
			var next:=pos+Vector2.from_angle(span.angle()+rng.randf_range(-2.,2.))*rng.randf_range(11.,29.)
			var light:=clampf(sun*rng.randf_range(.24,1.72),.04,1.)
			var pigment:=Color(light,.25+.54*sun+.20*rng.randf(),rng.randf_range(.37,.98))
			stroke(pos,next,rng.randf_range(3.,6.),pigment,true)
		return
	for i in 6:
		var side:=(1. if i%2 else -1.)
		var start:=a.lerp(mid,.77+.12*i) if i<2 else mid.lerp(end,.17*i)
		var axis:=span.rotated(side*rng.randf_range(.22,1.48-.19*i))
		sprig(start,start+axis*rng.randf_range(.42,.67),level-1)

func _initialize() -> void:
	rng.seed=7261
	var origin:=Vector2(256,502)
	for tip: Vector2 in [Vector2(172,362),Vector2(337,349),Vector2(250,276)]:
		sprig(origin,tip,2)
	image.fix_alpha_edges()
	quit(image.save_webp("res://assets/city/canopy.webp",true,.97))
