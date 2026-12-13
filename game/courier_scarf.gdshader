shader_type spatial;
render_mode cull_disabled;
// Clock, running speed and vertical velocity are sampled with the runner
// so the unfurling silk follows a slow-motion replay, too.
uniform vec3 motion = vec3(0.);
varying float fold;
void vertex() {
	float t=UV.x;
	float v=.5-UV.y;
	float phase=6.8*t-5.6*motion.x;
	float stream=motion.y;
	float lift=-motion.z;
	float curl=sin(phase);
	float twist=sin(phase*.63+.75)*.69;
	vec3 centre=vec3(-t*(.54-.20*stream),-.045*t-(.22-.19*stream)*t*t,
		(.34+.36*stream)*t);
	centre.y+=t*(.068*curl+.21*lift);
	centre.x+=.065*t*sin(phase*.76);
	centre.z+=.045*t*cos(phase);
	vec3 crosswise=vec3(sin(twist),cos(twist),.27);
	VERTEX=centre+v*.149*crosswise;
	vec3 along=vec3(-.54+.20*stream,-.045-.44*t+.38*stream*t+.21*lift+
		.068*curl+.462*t*cos(phase),.34+.36*stream);
	NORMAL=normalize(cross(crosswise,along));
	fold=.88+.12*cos(phase+v*2.3);
}
void fragment() {
	float trim=1.-smoothstep(.024,.046,abs(UV.x-.86));
	vec3 dye=mix(vec3(1.,.093,.045),vec3(1.,.77,.32),trim);
	ALBEDO=dye*fold;
	EMISSION=dye*.32*fold;
	ROUGHNESS=.74;
}
