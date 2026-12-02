extends Node

const STREET_LOOP = preload("res://audio/ambience-street.wav")
const WIND_LOOP = preload("res://audio/ambience-wind.wav")
var street := AudioStreamPlayer.new()
var wind := AudioStreamPlayer.new()
var wind_mix := 0.
var active := false

func _ready() -> void:
	for pair in [[street,STREET_LOOP],[wind,WIND_LOOP]]:
		var voice: AudioStreamPlayer = pair[0]
		var loop: AudioStreamWAV = pair[1].duplicate()
		loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
		loop.loop_end=roundi(loop.get_length()*loop.mix_rate)
		voice.stream=loop
		add_child(voice)

func blend(height: float, delta: float) -> void:
	var target := smoothstep(3.5,18.,height)
	wind_mix=lerpf(wind_mix,target,1.-exp(-3.*delta)) if active else target
	# Equal-power overlap keeps the middle floors from sounding hollow.
	street.volume_db=linear_to_db(lerpf(.007,.107,sqrt(1.-wind_mix)))
	wind.volume_db=linear_to_db(lerpf(.006,.100,sqrt(wind_mix)))
	if not active:
		active=true
		if DisplayServer.get_name()!="headless":
			street.play()
			wind.play()

func silence() -> void:
	if not active: return
	active=false
	street.stop()
	wind.stop()
