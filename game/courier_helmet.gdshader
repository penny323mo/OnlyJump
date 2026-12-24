shader_type spatial;
#include "res://game/bay_light.gdshaderinc"
uniform bool fitted=false;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;
varying vec3 shell;

void vertex() {
	// The helmet mesh uses local Z up, with its origin in the visor band.
	if(fitted) {
		shell=vec3(VERTEX.x,VERTEX.z,VERTEX.y-.129)/.35;
	} else {
		shell=VERTEX/.0132;
		vec3 crown=normalize(shell*vec3(1.,1.,1.43));
		NORMAL=normalize(mix(NORMAL,crown,.83*smoothstep(-.09,.17,shell.z)));
	}
}

void fragment() {
	float x=abs(shell.x);
	float aa=max(fwidth(shell.x)*.58,.009);
	float stripe=1.-smoothstep(.059-aa,.059+aa,abs(x-.141));
	float piping=1.-smoothstep(.027-aa,.027+aa,abs(x-.257));
	vec3 paint=mix(vec3(1.,.42,.038),vec3(1.,.91,.65),stripe);
	paint=mix(paint,vec3(.055,.19,.24),piping);
	if(fitted){
		float band=1.-smoothstep(.035-aa,.035+aa,abs(shell.z+.17));
		paint=mix(paint,vec3(1.,.82,.48),band);
		paint*=.72+.28*smoothstep(-.44,.27,shell.z);
		// Rubber bead at the crown and paired rear exhaust vents.
		float bead=1.-smoothstep(.008,.016+aa,abs(shell.z-.148));
		vec2 slot=vec2(x-.71,abs(shell.z-.33)-.056);
		slot.x-=clamp(slot.x,-.071,.071);
		float port=(1.-smoothstep(.012,.024+aa,length(slot)))*smoothstep(.22,.51,shell.y);
		paint*=1.-.29*bead;
		paint=mix(paint,vec3(.048,.073,.086),port);
	}
	vec3 world=mat3(INV_VIEW_MATRIX)*NORMAL;
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	float rim=smoothstep(-.14,.74,dot(world,BAY_SUN));
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	vec2 probe=ray.xz/(1.+abs(ray.y))*.5+.5;
	vec3 glint=textureLod(reflection,probe,1.8).rgb*smoothstep(-.07,.28,ray.y);
	ALBEDO=paint;
	EMISSION=paint*(.105+.08*max(world.y,0.))+edge*(vec3(.059,.125,.169)+vec3(.84,.53,.19)*rim)
		+glint*(fitted ? .148+.38*edge : .0);
	METALLIC=.21;
	ROUGHNESS=.295;
	SPECULAR=.37;
}
