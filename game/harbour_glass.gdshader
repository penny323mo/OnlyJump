shader_type spatial;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;

uniform bool curved = false;
uniform sampler2D cotton : source_color, repeat_disable, filter_linear_mipmap;
uniform float seconds = 0.;
varying vec2 lens;

void vertex() {
	lens=VERTEX.xy;
}

void fragment() {
	// Opaque smoked glass keeps the original silhouette and depth. Use
	// the same hemispherical map as the visor, without another scene pass.
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	vec2 probe=ray.xz/(1.+abs(ray.y))*.5+.5;
	vec3 harbour=textureLod(reflection,probe,1.65).rgb;
	float grazing=1.-clamp(dot(VIEW,NORMAL),0.,1.);
	float sky=smoothstep(-.36,.19,ray.y);
	ALBEDO=vec3(.026,.102,.116);
	EMISSION=harbour*(.32+.48*grazing*grazing)*sky+vec3(.025,.091,.12)*grazing;
	if (curved) {
		// Opaque port. The clothes turn behind the stationary bevel and
		// curved reflection. Use replay time, never the wall clock.
		float angle=seconds*1.6-.23*sin(3.2*seconds);
		vec2 axis=vec2(cos(angle),sin(angle));
		vec2 uv=vec2(dot(lens,axis),dot(lens,vec2(-axis.y,axis.x)));
		float radius=length(lens);
		vec3 folds=texture(cotton,uv*(.58+.18*radius*radius)+.5).rgb;
		float glass=1.-smoothstep(.48,.72,radius);
		float glow=1.-smoothstep(.04,.085,abs(radius-.57));
		ALBEDO=mix(ALBEDO,folds,.44*glass);
		EMISSION=EMISSION*.53+folds*glass*.50+vec3(.24,.41,.48)*glow*smoothstep(.15,.51,lens.y);
	}
	SPECULAR=.12;
	ROUGHNESS=.32;
}
