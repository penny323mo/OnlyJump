shader_type sky;
#include "res://game/bay_light.gdshaderinc"
uniform bool night = false;
uniform sampler2D sunset : source_color, repeat_enable, filter_linear_mipmap;
// Baked scattering on a spherical shell. R = cloud coverage, G = direct
// sunlight, B = high-altitude bounce. All three are premultiplied.
uniform sampler2D atmosphere : repeat_enable, filter_linear_mipmap;

uniform sampler2D headlands : repeat_enable, filter_linear;

void sky() {
	vec3 ray = EYEDIR;
	float h = ray.y;
	float azimuth = atan(ray.x,-ray.z)/TAU+.5;
	vec2 uv = vec2(azimuth,asin(clamp(h,0.,1.))/1.14);
	vec3 clouds = textureLod(atmosphere,uv,0.).rgb*(1.-smoothstep(.65,1.,uv.y));
	vec3 sun = night ? normalize(vec3(-.36,.207,-.91)) : BAY_SUN;
	float dist = distance(ray, sun);
	float aureole = exp(-4.2*dist);
	float rim = exp(-15.*dist);
	float disk = 1.-smoothstep(.043,.046,dist);
	// Qwantani's solar centre is at (2456,952) in the 4096 × 2048
	// capture. Align its azimuth with the fixed water reflection path.
	vec3 colour;
	if (night) {
		vec2 chart = ray.xz/(1.+max(h,0.))*94.;
		vec2 cell = floor(chart);
		float seed = fract(sin(dot(cell,vec2(41.31,17.28)))*3147.);
		vec2 star = fract(chart)-.25-.5*fract(seed*vec2(37.,139.));
		float stars = smoothstep(.88,1.,seed)*(1.-smoothstep(.018,.135,length(star)));
		vec3 blue = mix(vec3(.74,.305,.36),vec3(.047,.185,.36),smoothstep(.0,.27,h));
		blue=mix(blue,vec3(.012,.035,.10),smoothstep(.2,.76,h));
		blue+=stars*vec3(.65,.84,1.)*smoothstep(.13,.38,h);
		blue+=vec3(.15,.49,.69)*exp(-6.5*dist);
		colour=blue*(1.-clouds.r*.86)+vec3(.042,.051,.145)*clouds.r
			+(vec3(.13,.15,.25)+vec3(.28,.52,.73)*aureole)*clouds.g+vec3(.29,.48,.59)*rim;
		// Let the moon light the thinner parts of the cloud layer.
		colour=mix(colour,vec3(1.,.97,.84),disk*(1.-.48*clouds.r));
		colour+=vec3(.12,.21,.22)*exp(-32.*dist)*clouds.r;
	} else {
		float elevation=asin(clamp(h,0.,1.))/PI*2.;
		vec2 coord=vec2(azimuth+.1596,clamp(1.-elevation*(.75+.25*elevation),.003,.998));
		vec3 plate=textureLod(sunset,coord,0.).rgb;
		// Keep the real, high cirrus. The lower cloud deck casts a shadow
		// away from the disc, but has a translucent sunward edge.
		vec3 underside=mix(vec3(.31,.35,.415),vec3(.79,.55,.375),aureole);
		vec3 billow=clouds.r*underside+vec3(.265,.27,.29)*clouds.b+
			(vec3(.38,.33,.28)+aureole*vec3(.49,.40,.34))*clouds.g;
		colour=plate+(billow-plate*clouds.r)*(.76-.30*rim);
		colour+=vec3(.20,.13,.066)*rim+vec3(.055,.034,.01)*aureole;
		colour=mix(colour,vec3(1.13,1.08,.995),.91*exp(-28.*dist));
		colour=mix(colour,vec3(1.2,1.15,1.06),1.-smoothstep(.009,.015,dist));
	}
	// Project the relief of the outlying islands. The precomputed
	// silhouette and slope lighting wrap at precisely the same azimuth.
	vec4 terrain=textureLod(headlands,vec2(azimuth,clamp((.23-h)*2.604167,.004,.996)),0.);
	float depth=terrain.r;
	float cove=forward_light(ray);
	vec3 shore=inlet(ray);
	vec3 hill=vec3(.113,.177,.234)+vec3(.204,.167,.095)*terrain.g;
	vec3 mist=mix(vec3(.69,.732,.787),vec3(1.,.82,.63),cove);
	hill=mix(hill,mist,.12+.63*depth);
	hill+=vec3(.175,.085,.018)*cove;
	if (night) {
		shore=NIGHT_INLET;
		hill=mix(vec3(.027,.078,.144),vec3(.273,.175,.302),depth);
		hill+=vec3(.042,.088,.122)*terrain.g+vec3(.758,.386,.122)*terrain.b;
	}
	hill=mix(hill,shore,1.-smoothstep(-.138,-.046,h));
	COLOR=mix(colour,hill,terrain.a);
}
