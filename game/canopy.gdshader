shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, alpha_to_coverage;
#include "res://game/bay_light.gdshaderinc"
uniform sampler2D leaf : filter_linear_mipmap, repeat_disable;
uniform bool night=false;
varying vec3 world;
varying vec3 pigment;
varying float warmth;

void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	warmth=smoothstep(-.65,.82,dot(normal,vec3(-.33,.46,-.84)));
	float seed=fract(dot(MODEL_MATRIX[3].xz,vec2(.149,.43)));
	pigment=COLOR.rgb*mix(vec3(.68,.96,.96),vec3(1.12,1.,.69),seed);
}

void fragment() {
	vec4 leaf_light=texture(leaf,UV);
	// Multi-sample the moving silhouette as well as the triangle.
	ALPHA=UV.x<0. ? 1. : leaf_light.a;
	ALPHA_SCISSOR_THRESHOLD=.42;
	ALPHA_ANTIALIASING_EDGE=.28;
	ALPHA_TEXTURE_COORDINATE=UV*vec2(textureSize(leaf,0));
	vec3 eye=world-CAMERA_POSITION_WORLD;
	float sun=forward_light(normalize(eye));
	vec3 colour=pigment;
	if (UV.x>=0.) {
		vec3 bark=vec3(.047,.063,.057)+vec3(.16,.098,.05)*warmth;
		float bright=leaf_light.r*(.29+.74*warmth);
		vec3 indirect=vec3(.065,.142,.137)+vec3(.178,.239,.085)*leaf_light.g;
		vec3 light=vec3(.76,.58,.188)*bright+vec3(.36,.19,.044)*sun*leaf_light.g;
		colour*=mix(bark,indirect+light,smoothstep(.04,.22,leaf_light.b));
	} else {
		colour*=.62+.57*warmth;
	}
	float range=length(eye);
	if(night) {
		colour=colour*vec3(.19,.319,.49)+vec3(.03,.066,.096)*warmth;
		colour+=vec3(.155,.065,.018)*(1.-smoothstep(-10.,-4.,world.y));
		colour=mix(colour,vec3(.085,.151,.248),smoothstep(7.,56.,range)*.62);
	} else {
		vec3 mist=mix(vec3(.443,.558,.61),vec3(1.,.72,.44),sun);
		colour=mix(colour,mist,smoothstep(8.,65.,range)*.55);
	}
	ALBEDO=colour;
}
