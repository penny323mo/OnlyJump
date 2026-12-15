shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float age;
uniform bool gold;
void vertex() {
	// Extrude across the line of sight, even when looking along the keel.
	vec3 p=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 along=(MODELVIEW_MATRIX*vec4(NORMAL,0.)).xyz;
	vec3 across=cross(along,p);
	p+=across/max(.01,length(across))*(UV.y-.5)*.086;
	POSITION=PROJECTION_MATRIX*vec4(p,1.);
}
void fragment() {
	float tail=age-UV.x;
	float width=abs(UV.y*2.-1.);
	float wake=smoothstep(.015,.055,tail)*(1.-smoothstep(.09,.32,tail));
	float fade=smoothstep(0.,.11,UV2.y)*(1.-smoothstep(.87,1.14,UV2.y));
	ALBEDO=mix(COLOR.rgb,vec3(1.,.97,.8),1.-smoothstep(.14,.34,width));
	ALPHA=(!gold && UV2.x>1.5) ? 0. : wake*fade*(1.-smoothstep(.55,1.,width))*.86;
}
