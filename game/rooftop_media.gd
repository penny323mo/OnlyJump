extends RefCounted

# These are visual clocks only. The same recorded motion drives the picture,
# wash drum, reels and two bounded pools of light in live play and in the film viewer.
var screen:=ShaderMaterial.new()
var wash_glass:=ShaderMaterial.new()
var reels: Array[Node3D]=[]
var spill: OmniLight3D
var rim: OmniLight3D
var night:=false
var economy:=false
var motion:=Vector3.ZERO

func install(cabinet: Node3D, glass: MeshInstance3D) -> void:
	screen.shader=preload("res://game/airmail_tv.gdshader")
	glass.material_override=screen
	spill=OmniLight3D.new()
	spill.name="ScreenSpill"
	spill.position=Vector3(.72,-.31,1.58)
	spill.omni_range=4.9
	cabinet.add_child(spill)

func follow(model: Node3D) -> void:
	rim=OmniLight3D.new()
	rim.name="JumpGlow"
	rim.position=Vector3(-.42,.59,.64)
	rim.light_color=Color("49ecff")
	rim.omni_range=1.85
	model.add_child(rim)
	pose(Vector3.ZERO)

func set_economy(enabled: bool) -> void:
	economy=enabled
	spill.visible=not enabled
	rim.visible=not enabled
	if not enabled: illuminate()

func set_night(enabled: bool) -> void:
	night=enabled
	illuminate()

func pose(value: Vector3) -> void:
	motion=value
	screen.set_shader_parameter("motion",motion)
	wash_glass.set_shader_parameter("seconds",motion.x)
	for hub in reels: hub.rotation.y=-motion.x*1.65
	if not economy: illuminate()

func illuminate() -> void:
	var rise:=maxf(motion.z,0.)
	spill.light_color=Color("ff937a").lerp(Color("46f5ff"),.28+rise*.72)
	spill.light_energy=(1.7 if night else 1.1)+rise*.82
	rim.light_energy=(.19 if night else .072)+.07*motion.y+.39*rise
