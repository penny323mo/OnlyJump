shader_type spatial;
uniform vec3 motion;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;
varying vec3 glass;
void vertex() {
	glass=VERTEX*vec3(.631,.302,.437);
}
void fragment(){
	// Eye lights sit behind the curved shield. The lids follow the same
	// game clock as the scarf, including during slow motion and pauses.
	vec2 p=glass.xy;
	float blink=smoothstep(.0,.081,abs(mod(motion.x+1.27,3.9)-1.95));
	p.x+=.011*sin(motion.x*1.83);
	p.y-=.016*motion.z;
	p.x=abs(p.x)-.111;
	p.y+=.014*motion.y*p.x/.035;
	p.y-=clamp(p.y,-.036*blink,.036*blink);
	float d=length(p);
	float aa=clamp(fwidth(d),.001,.014);
	float eye=(1.-smoothstep(.026-aa,.026+aa,d))*smoothstep(.01,.12,-glass.z);
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	vec3 sky=textureLod(reflection,ray.xz/(1.+abs(ray.y))*.5+.5,2.).rgb;
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	ALBEDO=vec3(.018,.071,.106);
	EMISSION=sky*(.13+.36*fresnel)*smoothstep(-.1,.65,ray.y)
		+vec3(.032,.44,.60)*exp(-22.*d)+eye*vec3(.69,1.,.99)
		+vec3(.12,.32,.41)*fresnel;
	ROUGHNESS=.23;
	METALLIC=.36;
	SPECULAR=.19;
}
