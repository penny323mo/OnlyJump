shader_type spatial;

void fragment(){
	float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float top=(mat3(INV_VIEW_MATRIX)*NORMAL).y;
	ALBEDO=COLOR.rgb*mix(vec3(.54,.62,.74),vec3(1.),smoothstep(-.84,.54,top));
	EMISSION=COLOR.rgb*(UV.x+.059)+vec3(.115,.168,.189)*edge*edge;
	ROUGHNESS=.52;
	SPECULAR=.26;
}
