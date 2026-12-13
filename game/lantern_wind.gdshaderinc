uniform float clock = 0.;
vec3 drift(vec3 seed){
	float phase=clock*(.28+seed.x*.16)+seed.z*6.283;
	return vec3(.64*sin(phase*.78),1.38*sin(phase),.36*cos(phase*.81));
}
