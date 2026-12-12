shader_type spatial;
render_mode unshaded;
varying vec3 location;
varying vec3 facing;
varying float block;

void vertex() {
	block=fract(dot(MODEL_MATRIX[3].xz,vec2(.179,.213)));
	location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment() {
	vec2 p=vec2(abs(facing.x)>.5?location.z:location.x,location.y);
	bool curtain = block<.38;
	vec2 uv=p/(curtain ? vec2(.92,1.05) : vec2(1.25,1.55));
	vec2 footprint=max(fwidth(uv),vec2(.0001));
	vec2 edge=(curtain ? vec2(.42,.40) : vec2(.27,.26))-abs(fract(uv)-.5);
	vec2 coverage=smoothstep(-.75*footprint,.75*footprint,edge);
	float detail=1.-smoothstep(.20,.63,max(footprint.x,footprint.y));
	float light=fract(sin(dot(floor(uv),vec2(19.5,72.8))+block)*13271.);
	float sun=max(0.,dot(facing,vec3(-.4,.57,-.72)));
	vec3 stone=mix(vec3(.15,.24,.38),vec3(.43,.33,.42),block);
	vec3 wall=stone+vec3(.42,.22,.08)*sun;
	float reflection=smoothstep(-7.,20.,location.y);
	vec3 glass=mix(vec3(.10,.23,.33),vec3(.43,.63,.74),reflection);
	glass=mix(glass,vec3(.98,.61,.40),sun*reflection);
	glass=mix(glass,vec3(1.,.76,.43),smoothstep(.78,.91,light)*.86);
	vec3 facade=mix(wall,glass,coverage.x*coverage.y*detail*(1.-abs(facing.y)));
	ALBEDO=mix(facade,vec3(.55,.44,.55),.36*(1.-reflection));
}
