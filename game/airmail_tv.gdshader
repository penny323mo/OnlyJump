shader_type spatial;
render_mode unshaded;

uniform vec3 motion;
varying vec2 face;

void vertex() {
	face=VERTEX.xy/vec2(2.14,1.48);
}

// A tiny courier clears the alleys of a scrolling 64 x 44 harbour.
void fragment() {
	vec2 uv=face*(1.+.19*dot(face,face));
	vec2 px=floor((uv+.5)*vec2(64.,44.));
	float t=motion.x;
	float jump=max(0.,motion.z);
	vec3 ink=vec3(.022,.048,.134);
	vec3 cyan=vec3(.17,1.,.96);
	vec3 sky=mix(vec3(1.,.22,.26),vec3(.179,.036,.37),smoothstep(14.,43.,px.y));
	float sun=length(px-vec2(45.,26.));
	sky+=vec3(.3,.11,.01)*exp(-.024*sun*sun);
	if(sun<11. && (px.y>25. || mod(px.y,3.)>0.)) sky=vec3(1.,.87,.41);
	float tower=floor((px.x+floor(t*3.))/6.);
	float roof=12.+floor(10.*fract(sin(tower*1.67)*54.3));
	if(px.y<roof) {
		sky=vec3(.136,.088,.32);
		if(mod(px.y,3.)==0. && mod(px.x+floor(t*3.),6.)==2.) sky=vec3(.95,.38,.22);
	}
	float course=mod(px.x+floor(t*16.),32.);
	if(px.y<=10. && course<25.) {
		sky=px.y==10.?cyan:ink;
		if(mod(course,4.)<2. && mod(px.y,4.)<2.) sky=vec3(.09,.32,.55);
	}
	float arc=max(0.,1.-pow(abs(fract(t*.5)-.5)*3.8,2.));
	vec2 q=px-vec2(12.,11.+floor(11.*max(arc,jump)));
	if(q.x>=0. && q.x<12. && q.y>=0. && q.y<14.) {
		bool crown=q.y>=12. && q.x>2. && q.x<10.;
		bool brow=q.y>=6. && q.y<12. && q.x>=1.;
		bool suit=q.y>=2. && q.y<6. && q.x>=2. && q.x<9.;
		if(crown || brow || suit) sky=vec3(1.,.56,.025);
		if(q.y>=7. && q.y<=10. && q.x>=4.) sky=ink;
		if(q.y>=8. && q.y<=9. && (q.x==6. || q.x==9.)) sky=cyan;
		if(q.y==5. && q.x<9.) sky=vec3(1.,.036,.03);
		if(q.y<2. && abs(q.x-5.)<=4. && abs(q.x-5.)>1.+mod(floor(t*6.),2.)) sky=ink;
	}
	float beam=1.-smoothstep(.35,1.,fwidth(uv.y)*44.);
	float vignette=1.-smoothstep(.407,.51,max(abs(uv.x),abs(uv.y)));
	vec3 phosphor=sky*(.94+beam*.06*cos(uv.y*276.46));
	ALBEDO=mix(vec3(.013,.054,.085),phosphor,vignette)+.12*jump*cyan+
		vec3(.13,.18,.21)*pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
}
