shader_type spatial;
#include "res://game/bay_light.gdshaderinc"

// Shared run clock and vertical speed keep the small movements in sync with
// the replay. UV.y distinguishes movable tips and inset eyes from the cloth.
uniform vec3 motion;
uniform bool portrait = false;
varying float gloss;
varying float light;
void vertex(){
	gloss=clamp(UV.x,0.,1.);
	light=max(0.,UV.x-1.);
	if(UV.y>1.5){
		float blink=portrait?0.:1.-smoothstep(.009,.083,abs(mod(motion.x+.75,3.7)-1.85));
		VERTEX.y-=UV.x*blink*.95;
		gloss=.95;
	}else if(UV.y>0.){
		float tip=UV.y*UV.y;
		// Speed affects amplitude, never multiply it by absolute race time:
		// the same change of direction should look smooth a minute later.
		float phase=motion.x*4.9+motion.y*.76-UV.y*1.86;
		VERTEX.x+=tip*sin(phase)*(.045+.063*motion.y);
		VERTEX.y+=tip*(.023*cos(phase*1.6)-.086*motion.z+.055*motion.y);
	}
}

void fragment(){
	vec3 up=mat3(INV_VIEW_MATRIX)*NORMAL;
	float side=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float rim=side*side*smoothstep(-.32,.7,dot(up,BAY_SUN));
	vec3 pigment=COLOR.rgb;
	ALBEDO=pigment*mix(vec3(.61,.68,.8),vec3(1.),smoothstep(-.82,.43,up.y));
	// A cool fill on the harbour-facing side keeps the back legible while
	// preserving the warm key. Only reflective piping has a bright core.
	float sky_fill=.12*max(0.,-dot(up,BAY_SUN));
	if(portrait) sky_fill+=.23*(1.-side);
	EMISSION=pigment*(.12+light+sky_fill)+vec3(.073,.128,.16)*side*side+
		vec3(.61,.32,.126)*rim*(.5+.38*gloss);
	ROUGHNESS=mix(.85,.21,gloss);
	SPECULAR=.18+gloss*.32;
}
