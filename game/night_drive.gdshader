shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform float travel;
uniform float hub;
uniform bool sleeve=false;
varying vec3 surface;

void vertex(){
	surface=VERTEX;
}

void fragment(){
	vec2 p=surface.xz;
	if(sleeve)p/=vec2(.41,.54);
	float r=length(p);
	float a=atan(p.y,p.x+0.00001);
	float aa=max(fwidth(r),0.003);
	vec3 cyan=vec3(0.09,0.98,1.0);
	vec3 gold=vec3(1.,0.77,0.16);
	vec3 blue=vec3(0.045,0.068,0.22);
	// Spectral foil changes with the angle of the player camera.
	vec3 foil=0.68+0.32*cos(vec3(0.,2.094,4.189)+a*3.+VIEW.x*6.+VIEW.z*3.+r*7.);
	vec3 paint=mix(blue,vec3(0.49,0.08,0.61),smoothstep(0.0,0.8,-p.y));
	float sun=length(p+vec2(0.,0.57));
	vec3 sky=mix(vec3(1.,0.15,0.49),gold,smoothstep(0.42,0.86,-p.y));
	if(sun<0.31 && (p.y<-.63 || fract(p.y*15.)>.23))paint=sky;
	// A miniature night skyline and a vanishing-point grid on the label.
	float tower=floor((p.x+1.)*10.);
	float top=-0.3-0.33*fract(tower*0.618);
	if(p.y>top && p.y<0.){
		paint=blue;
		if(fract((p.x+1.)*10.)>.65 && fract(p.y*16.)>.64)paint=cyan;
	}
	if(p.y>.08 && p.y<.46){
		float stripe=abs(fract(p.x/(p.y+.26)*3.5)-.5);
		paint=mix(blue,vec3(.92,.16,.69),1.-smoothstep(.01,.055,stripe));
	}
	paint=mix(paint,foil,smoothstep(.878-aa,.878+aa,r));
	if(r>1.035)paint=blue;
	if(r>1.056 || surface.y<.036)paint=foil;
	if(r<hub)paint=mix(vec3(.13,.04,.25),blue,r/hub);
	paint=mix(paint,gold,1.-smoothstep(.023,.023+aa,abs(r-hub)));
	if(r<.21)paint=foil;
	if(r<.135)paint=blue;
	if(r<.08)paint=cyan;
	if(sleeve){
		paint=blue;
		if(sun<.35 && (p.y<-.58 || fract(p.y*12.)>.25))paint=sky;
		if(p.y>top+.16 && p.y<.17 && fract(p.x*12.)>.34)paint=vec3(.68,.16,.68);
		if(p.y>.18)paint=mix(blue,vec3(.92,.16,.69),smoothstep(.88,.96,fract(p.y*9.)));
		if(p.y<-.585)paint=vec3(.94,.97,1.);
		if(p.y<-.585 && p.x<-.4)paint=cyan;
		if(abs(p.x)>.76 || abs(p.y)>.73 || surface.y<.027)paint=vec3(.055,.29,.73);
	}
	if(travel>0.){
		float streak=smoothstep(.33,.8,cos(a*3.-travel*12.));
		if(r>.90 || abs(r-hub)<.04)paint=mix(cyan,vec3(1.),streak);
	}
	ALBEDO=paint;
}
