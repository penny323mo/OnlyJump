shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D colour : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;

uniform bool night = false;
varying vec3 world_ray;

// Reversed GL depth is affine in reciprocal view distance. Opposing
// samples cancel the slope of a flat landing, including tilted platforms.
// Reject distant silhouettes instead of outlining them against the sky.
float contact(vec2 uv, float z, float metres, float projection, vec2 size) {
	vec2 d=vec2(clamp(.041*size.y/metres,2.,6.))/size;
	vec4 taps=vec4(texture(depth,uv+vec2(d.x,0.)).r,texture(depth,uv-vec2(d.x,0.)).r,
		texture(depth,uv+vec2(0.,d.y)).r,texture(depth,uv-vec2(0.,d.y)).r);
	vec4 delta=(taps-z)*(metres*metres*projection);
	vec2 spread=max(abs(delta.xz),abs(delta.yw));
	vec2 crease=smoothstep(vec2(.008),vec2(.085),delta.xz+delta.yw);
	return dot(crease,1.-smoothstep(vec2(.12),vec2(.32),spread))*.5;
}

void vertex() {
	POSITION=vec4(VERTEX.xy,1.,1.);
	world_ray=mat3(INV_VIEW_MATRIX)*(INV_PROJECTION_MATRIX*vec4(VERTEX.xy,1.,1.)).xyz;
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
		// Air in front of the far shore catches light from the sky disc.
		// Limit it to the distance between the course and the skyline.
		float forward=max(0.,dot(normalize(world_ray),normalize(vec3(-.36,.207,-.91))));
		float scatter=forward*forward;
		scatter*=scatter;
		scatter*=scatter;
		scatter*=scatter;
		float air=smoothstep(12.,58.,metres)*scatter*scatter;
		vec3 radiance=night ? vec3(.068,.124,.15) : vec3(.24,.126,.052);
		result+=radiance*air*(1.-result);
	}
	// The near field has no defocus taps. Use its depth for short-range
	// contact shadows, fading them out before the distant colour resolve.
	if (metres<12.) {
		float shade=contact(uv,z,metres,2.*INV_PROJECTION_MATRIX[2].w,VIEWPORT_SIZE);
		result*=1.-.30*shade*(1.-smoothstep(8.,12.,metres));
	}
	// Keep the grade in the existing scene resolve. Transparent markers
	// and the HUD are drawn afterwards and retain their authored colours.
	float luma=dot(result,vec3(.24,.66,.10));
	vec3 toe=night ? vec3(-.014,.012,.029) : vec3(-.022,.018,.030);
	vec3 shoulder=night ? vec3(.015,.031,.038) : vec3(.045,.012,-.019);
	result+=mix(toe,shoulder,smoothstep(.20,.78,luma))*min(1.,luma*7.);
	result+=.32*result*(1.-result)*(2.*result-1.);
	ALBEDO=clamp(result,0.,1.);
}
