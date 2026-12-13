shader_type spatial;
uniform bool fitted=false;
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
		paint*=.79+.21*smoothstep(-.44,.27,shell.z);
	}
	vec3 world=mat3(INV_VIEW_MATRIX)*NORMAL;
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	float rim=clamp(dot(world,normalize(vec3(-.52,.71,-.48)))+.36,0.,1.);
	ALBEDO=paint;
	EMISSION=paint*(.20+.13*max(world.y,0.))+edge*(vec3(.09,.23,.29)+vec3(1.,.45,.08)*rim);
	METALLIC=.14;
	ROUGHNESS=.31;
	SPECULAR=.52;
}
