shader_type spatial;
render_mode cull_disabled;
varying vec2 panel;
void vertex(){
	panel=VERTEX.zy;
}

void fragment(){
	// Warm ivory face, shaded fold, split lower cover and a vent strip.
	float edge=abs(panel.x);
	float fold=smoothstep(-1.2,.42,panel.y);
	float bevel=smoothstep(.81,.97,edge-fold*.19);
	float seam=1.-smoothstep(.013,.014+fwidth(panel.y),abs(panel.y+2.38));
	float shade=.86-.15*fold-.18*bevel+.07*panel.x;
	vec3 shell=mix(vec3(.58,.68,.8),vec3(.84,.87,.95),shade);
	if(panel.y< -2.38)shell*=.83;
	shell=mix(shell,vec3(.055,.105,.18),seam);
	if(abs(panel.x)<.64 && panel.y< -2.6 && panel.y> -3.04){
		float slot=abs(fract((panel.x-.22*panel.y)*7.)-.5);
		shell=mix(shell,vec3(.09,.16,.28),1.-smoothstep(.10,.22,slot));
	}
	ALBEDO=shell*.68;
	ROUGHNESS=.63;
	EMISSION=shell*.14;
}
