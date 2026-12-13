shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D colour : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;

void vertex() {
	POSITION=vec4(VERTEX.xy,1.,1.);
}

void fragment() {
	vec2 uv=SCREEN_UV;
	vec3 centre=texture(colour,uv).rgb;
	// Compatibility uses GL clip depth. Leave the longest playable jump
	// in focus even at maximum zoom. Resolve before translucent game cues.
	float z=texture(depth,uv).r;
	vec4 view=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,z*2.-1.,1.);
	float metres=-view.z/view.w;
	float blur=smoothstep(12.,23.,metres);
	vec3 result=centre;
	if (blur>.0) {
		// Nine bilinear taps approximate a five-pixel Gaussian. The radius
		// scales with the drawing buffer, not the physical screen's DPI.
		vec2 d=vec2(1.17*clamp(VIEWPORT_SIZE.y/510.,.93,1.7))/VIEWPORT_SIZE;
		vec3 nearby=texture(colour,uv+vec2(d.x,0.)).rgb+texture(colour,uv-vec2(d.x,0.)).rgb
			+texture(colour,uv+vec2(0.,d.y)).rgb+texture(colour,uv-vec2(0.,d.y)).rgb;
		vec3 corners=texture(colour,uv+d).rgb+texture(colour,uv-d).rgb
			+texture(colour,uv+vec2(d.x,-d.y)).rgb+texture(colour,uv-vec2(d.x,-d.y)).rgb;
		vec3 soft=centre*.16+nearby*.12+corners*.09;
		result=mix(centre,soft,blur);
	}
	ALBEDO=result;
}
