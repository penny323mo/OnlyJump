shader_type spatial;
uniform sampler2D concrete_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;
uniform bool night=false;
varying vec3 slab;
void vertex(){slab=VERTEX;}
float grain(vec2 p){
	vec2 k=fract(p*vec2(0.1031,0.11369));
	k+=dot(k,k.yx+19.19);
	return fract((k.x+k.y)*k.x);
}
void fragment(){
	vec2 p=slab.xz;
	vec2 grid=abs(fract((p+vec2(0.3,0.2))/1.28)-.5)*1.28;
	vec2 pixel=max(fwidth(p),vec2(.0001));
	vec2 seamCoverage=1.-smoothstep(vec2(.014)-pixel*.5,vec2(.014)+pixel*.5,grid);
	float seam=max(seamCoverage.x,seamCoverage.y);
	vec3 stone=texture(concrete_scan,p/3.84+vec2(.19,.34)).rgb;
	float tile=grain(floor((p+vec2(.3,.2))/1.28+.5));
	vec3 concrete=mix(vec3(.19,.25,.28),vec3(.47,.54,.55),stone.r)*(.94+.08*tile);
	vec3 finish=mix(concrete,vec3(.12,.19,.22),seam*.64);
	// Painted approach dashes and a split toe line point towards the footstool.
	float edge=abs(p.x+.65);
	float lane=1.-smoothstep(.038-pixel.x,.038+pixel.x,abs(edge-.37));
	float dash=1.-smoothstep(.056-pixel.y,.056+pixel.y,abs(fract((p.y+2.19)/.25+.5)-.5)*.25);
	float approach=smoothstep(-2.36,-2.34,p.y)*(1.-smoothstep(-1.37,-1.35,p.y));
	float toe=(1.-smoothstep(.034-pixel.y,.034+pixel.y,abs(p.y+2.48)))
		*smoothstep(.13,.15,edge)*(1.-smoothstep(.44,.46,edge));
	// Two worn chevrons on the run-up, never on the side of the slab.
	float chevron = p.y-edge*.61;
	float stroke = min(abs(chevron+.52),abs(chevron-.01));
	float tip = (1.-smoothstep(.096-pixel.y,.096+pixel.y,stroke))
		*(1.-smoothstep(.44-pixel.x,.44+pixel.x,edge));
	float border = min(3.825-abs(p.x),2.68-abs(p.y));
	float outline = 1.-smoothstep(.039-pixel.y,.039+pixel.y,abs(border-.16));
	float wear = smoothstep(.20,.50,stone.r);
	float top = step(.17,slab.y);
	finish *= .80+.20*smoothstep(.0,.28,border);
	finish = mix(finish,vec3(1.,.58,.18),max(tip,outline*.75)*wear*top);
	ALBEDO=mix(finish,vec3(.95,.97,.78)*(.90+.20*stone.r),max(lane*dash*approach,toe)*top);
	vec3 relief=vec3(stone.g*2.-1.,0.,1.-stone.b*2.);
	NORMAL=normalize(NORMAL+.45*mat3(VIEW_MATRIX)*MODEL_NORMAL_MATRIX*relief);
	// Broken film after rain. Retain grit on the higher dry patches and
	// keep takeoff paint legible even when facing the low sun.
	float basin=sin(p.x*2.1+p.y*.87)+.62*cos(p.y*3.6-p.x)+.28*sin(p.x*5.+p.y*6.);
	// Wider connected puddles, broken where the aggregate rises.
	float depth=.41+.19*basin-.48*stone.r+.07*tile;
	float wet=smoothstep(.035,.37,depth)*top*(1.-seam*.87)
		*(1.-max(tip,max(outline,max(lane*dash*approach,toe)))*.89);
	vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
	NORMAL=normalize(mix(NORMAL,up,.95*wet));
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	vec2 probe=ray.xz/(1.+max(0.,ray.y))*.5+.5;
	vec3 rooftops=textureLod(reflection,probe,2.35-1.6*wet).rgb;
	float fresnel=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
	// Broad streaks stretch along the reflected harbour lights. The
	// direction lives in world space, so the wash moves with the eye.
	float across=ray.x*.93-ray.z*.37;
	float towards=max(0.,dot(ray.xz,vec2(-.37,-.93)));
	float strip=exp(-abs(across)*8.)*towards;
	vec3 reflection_glow=night ? vec3(.14,.58,.94) : vec3(1.,.48,.14);
	vec3 wash=mix(rooftops,rooftops*vec3(.69,.91,1.12),.48);
	wash+=reflection_glow*strip*(.58+.50*fresnel);
	if (night) {
		float lantern=exp(-abs(across-.62)*15.)+exp(-abs(across+.32)*13.);
		wash+=vec3(.98,.31,.065)*lantern*.71;
	}
	ALBEDO*=1.-.48*wet;
	EMISSION=wash*wet*(.31+.55*fresnel);
	ROUGHNESS=mix(.94,.36,wet);
	SPECULAR=mix(.15,.23,wet);
}
