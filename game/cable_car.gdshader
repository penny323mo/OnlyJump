shader_type spatial;
uniform bool night=false;
void fragment() {
	vec3 tint=COLOR.rgb;
	float glass=step(.9,UV.x);
	vec3 window=night?vec3(1.,.56,.19):vec3(.14,.44,.56);
	float sky=smoothstep(-.58,.62,(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).y);
	ALBEDO=tint;
	EMISSION=mix(tint*(.22+UV.x),window*(.58+.39*sky),glass);
	ROUGHNESS=mix(.5,.19,glass);
}
