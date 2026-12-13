shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/lantern_wind.gdshaderinc"
varying float honey;
void vertex(){
	honey=step(.52,INSTANCE_CUSTOM.y);
	VERTEX+=drift(INSTANCE_CUSTOM.xyz);
}
void fragment(){
	float y=UV.y;
	float ribs=abs(fract(UV.x+.5)-.5);
	float trim=1.-smoothstep(.02,.10+fwidth(UV.x),ribs);
	vec3 paper=mix(vec3(.97,.14,.065),vec3(1.,.49,.10),honey);
	vec3 glow=mix(vec3(1.,.77,.32),vec3(1.,.96,.61),honey);
	vec3 light=mix(paper,glow,1.-smoothstep(.02,.53,abs(y+.075)));
	light*=1.-.22*trim;
	if(abs(y)>.485)light=vec3(.91,.45,.09);
	if(y<-.61)light=vec3(.81,.11,.07);
	ALBEDO=light;
}
