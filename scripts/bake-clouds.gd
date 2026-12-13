extends SceneTree

# Offline optical depth and direct light for the sky dome. Only a single
# filtered lookup is needed on the phone. Both times of day use the same sky.
# godot --headless --script scripts/bake-clouds.gd
const WIDTH := 2048
const HEIGHT := 384
const SUN := Vector3(-.36,.207,-.91)
var field := FastNoiseLite.new()

func density(point: Vector3) -> float:
	var layer := smoothstep(.63,1.12,point.y)*(1.-smoothstep(1.36,3.9,point.y))
	if layer<=0.: return 0.
	var n:=field.get_noise_3d(point.x+8.1,point.y*1.42,point.z-2.6)
	return clampf((n+.46*layer-.49)*4.1,0.,1.)

func bake_strip(row: int) -> void:
	var data:=PackedByteArray()
	data.resize(3*WIDTH)
	var angle:=(row+.5)/HEIGHT*1.14
	var start:=.63/sin(angle)
	var finish:=minf(3.9/sin(angle),19.)
	var step_size:=clampf((finish-start)/66.,.047,.18)
	for x in WIDTH:
		var azimuth:=(x+.5)/WIDTH*TAU-PI
		var ray:=Vector3(sin(azimuth)*cos(angle),sin(angle),-cos(azimuth)*cos(angle))
		var distance:=start
		var transmission:=1.
		var light:=0.
		var height:=0.
		while distance<finish and transmission>.01:
			var p:=ray*distance
			var d:=density(p)
			if d>0.:
				var extinction:=transmission*(1.-exp(-d*step_size*3.8))
				var shade:=.25*density(p+SUN*.14)+.57*density(p+SUN*.53)+1.04*density(p+SUN*1.33)+1.46*density(p+SUN*2.60)
				light+=extinction*exp(-2.9*shade)
				height+=extinction*smoothstep(.78,2.45,p.y)
				transmission-=extinction
			distance+=step_size
		data[3*x]=roundi(255.*(1.-transmission))
		data[3*x+1]=roundi(255.*light)
		data[3*x+2]=roundi(255.*height)
	strips[row]=data

var strips: Array[PackedByteArray]=[]

func _initialize() -> void:
	field.seed=1373
	field.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	field.frequency=.39
	field.fractal_octaves=6
	field.fractal_gain=.52
	strips.resize(HEIGHT)
	var work:=WorkerThreadPool.add_group_task(bake_strip,HEIGHT,6)
	WorkerThreadPool.wait_for_group_task_completion(work)
	var pixels:=PackedByteArray()
	for strip in strips: pixels.append_array(strip)
	var map:=Image.create_from_data(WIDTH,HEIGHT,false,Image.FORMAT_RGB8,pixels)
	quit(map.save_webp("res://assets/city/clouds.webp",true,.93))
