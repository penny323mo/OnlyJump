shader_type spatial;
uniform sampler2D concrete_scan : repeat_enable, filter_linear_mipmap_anisotropic;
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
	ROUGHNESS=.95;
	SPECULAR=.15;
}
