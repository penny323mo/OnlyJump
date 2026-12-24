shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D colour : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;

#include "res://game/bay_light.gdshaderinc"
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
	vec3 ray=normalize(world_ray);
	float sun=forward_light(ray);
	vec3 result=centre;
	if (metres>12.) {
		// Resolve the neighbouring blocks separately from the far shore.
		// A screen-sized blur on every building made the city read as a
		// scale model. Keep the window lines intact until the third block.
		float blur=smoothstep(12.,34.,metres);
		vec2 d=vec2(mix(.73,1.19,blur)*clamp(VIEWPORT_SIZE.y/740.,1.,1.54))/VIEWPORT_SIZE;
		// Include the axes as well as diagonals. A diagonal-only
		// footprint flickers along striped awnings on short screens.
		vec3 axial=texture(colour,uv+vec2(d.x,0.)).rgb+texture(colour,uv-vec2(d.x,0.)).rgb
			+texture(colour,uv+vec2(0.,d.y)).rgb+texture(colour,uv-vec2(0.,d.y)).rgb;
		vec3 corners=texture(colour,uv+d).rgb+texture(colour,uv-d).rgb
			+texture(colour,uv+vec2(d.x,-d.y)).rgb+texture(colour,uv-vec2(d.x,-d.y)).rgb;
		result=mix(centre,centre*.16+axial*.12+corners*.09,smoothstep(12.,21.,metres));
	}
	if (metres<13.) {
		float shade=contact(uv,z,metres,2.*INV_PROJECTION_MATRIX[2].w,VIEWPORT_SIZE);
		result*=1.-.36*shade*(1.-smoothstep(9.,13.,metres));
	}
	// World-space air light. Short sight lines receive very little,
	// preserving dark edges around the runner and the next landing.
	if (!night) {
		float thickness=metres/(metres+27.);
		float forward=sun*sun;
		vec3 air=mix(vec3(.57,.648,.72),vec3(1.,.754,.482),sun);
		result=mix(result,air,thickness*(.08+.41*forward)*smoothstep(4.,11.,metres));
		result+=vec3(.61,.326,.129)*forward*forward*thickness*(1.-result);
		// A softer shoulder for bright surfaces. Compress strong dyes
		// more than neutrals while preserving the courier's dark seams.
		float luma=dot(result,vec3(.245,.655,.10));
		vec3 shade=vec3(-.008,.009,.016);
		result=mix(vec3(luma),result,.923);
		result+=mix(shade,vec3(.048,.008,-.027),smoothstep(.22,.73,luma));
		result+=.26*result*(1.-result)*(2.*result-1.);
	} else {
		result+=vec3(.068,.124,.15)*sun*sun*sun*sun*smoothstep(12.,58.,metres)*(1.-result);
		float luma=dot(result,vec3(.24,.66,.10));
		result+=mix(vec3(-.014,.012,.029),vec3(.015,.031,.038),smoothstep(.20,.78,luma))*min(1.,luma*7.);
		result+=.32*result*(1.-result)*(2.*result-1.);
	}
	ALBEDO=clamp(result,0.,1.);
}
