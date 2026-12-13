shader_type spatial;

void fragment(){
	float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	ALBEDO=COLOR.rgb;
	EMISSION=COLOR.rgb*(UV.x+.085)+vec3(.14,.19,.23)*edge*edge;
	ROUGHNESS=.52;
	SPECULAR=.26;
}
