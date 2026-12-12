shader_type spatial;
render_mode cull_disabled;
uniform float breeze = 0.;
uniform float wind_clock = 0.;
uniform sampler2D linen : repeat_enable, filter_linear_mipmap;
varying float fold_light;

void vertex() {
	// The upper seam stays pinned. A travelling gust lifts the free hem.
	float free_edge = UV.y * UV.y;
	float gust = wind_clock*2.3 + VERTEX.x*.91 + VERTEX.z*.38;
	float fold = sin(UV.x*13. + sin(gust)*.7*breeze + UV.y*1.6);
	VERTEX.z += free_edge*(.34+.21*sin(gust)*breeze+.09*fold);
	VERTEX.y += free_edge*(.08+.065*sin(gust+1.2)*breeze);
	fold_light = 1.+.13*fold;
}
void fragment() {
	float thread = texture(linen,UV*1.8).r;
	float hem = smoothstep(.79,.82,UV.y)-smoothstep(.86,.89,UV.y);
	ALBEDO = mix(COLOR.rgb,vec3(.96,.85,.60),hem*.62)*.72*fold_light*(.83+thread*.34);
	ROUGHNESS = .91;
}
