shader_type spatial;
render_mode blend_add, unshaded, fog_disabled, depth_draw_never;
#include "res://game/lantern_wind.gdshaderinc"
void vertex(){
	float size=length(MODEL_MATRIX[0].xyz);
	vec4 centre=MODELVIEW_MATRIX*vec4(drift(INSTANCE_CUSTOM.xyz),1.);
	POSITION=PROJECTION_MATRIX*(centre+vec4(VERTEX.xy*size*3.6,0.,0.));
}
void fragment(){
	vec2 p=UV-.5;
	float falloff=max(0.,1.-2.*length(p));
	ALBEDO=vec3(1.,.34,.062);
	ALPHA=falloff*falloff*falloff*.67;
}
