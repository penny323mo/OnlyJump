shader_type spatial;
render_mode unshaded, fog_disabled;
uniform bool night=false;
uniform bool economy=false;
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
	if(economy) detail*=.51;
	float light=fract(sin(dot(floor(uv),vec2(19.5,72.8))+round(block*256.)/256.)*13271.);
	float sun=max(0.,dot(facing,normalize(vec3(-.72,1.,-1.82))));
	vec3 stone=mix(vec3(.15,.24,.38),vec3(.43,.33,.42),block);
	vec3 wall=stone+vec3(.42,.22,.08)*sun;
	float reflection=smoothstep(-7.,20.,location.y);
	vec3 glass=mix(vec3(.10,.23,.33),vec3(.43,.63,.74),reflection);
	glass=mix(glass,vec3(.98,.61,.40),sun*reflection);
	// A reflected headland and low sun sweep across the glass as the view turns.
	vec3 reflected=reflect(normalize(location-CAMERA_POSITION_WORLD),facing);
	float bank=.045+.085*sin(reflected.x*11.+reflected.z*4.)+.04*sin(reflected.z*17.);
	vec3 bay=mix(vec3(.055,.20,.32),vec3(1.,.59,.34),smoothstep(bank-.055,bank+.05,reflected.y));
	bay=mix(bay,vec3(.25,.66,.79),smoothstep(.05,.48,reflected.y));
	float glint=pow(max(dot(reflected,normalize(vec3(-.36,.207,-.91))),0.),28.);
	glass=mix(glass,bay,curtain?.73:.42)+vec3(.79,.44,.14)*glint;
	glass=mix(glass,vec3(1.,.76,.43),smoothstep(.78,.91,light)*.86);
	vec3 facade=mix(wall,glass,coverage.x*coverage.y*detail*(1.-abs(facing.y)));
	ALBEDO=mix(facade,vec3(.55,.44,.55),.36*(1.-reflection));
	if(night){
		vec3 neon=mix(vec3(.29,.73,.92),vec3(1.,.65,.32),step(.36,block));
		float office=smoothstep(.49,.79,light);
		vec2 panes=smoothstep(-1.1*footprint,1.1*footprint,edge);
		float windows=panes.x*panes.y*detail*(1.-abs(facing.y));
		vec3 slate=mix(vec3(.048,.08,.178),vec3(.145,.19,.34),block*.57+sun*.36);
		vec3 pane=mix(vec3(.095,.23,.38),neon,office);
		ALBEDO=mix(slate,pane,windows*.61)+vec3(.025,.075,.14)*glint;
	}
	float deep = smoothstep(45.,143.,distance(location,CAMERA_POSITION_WORLD));
	float glare = max(0.,dot(normalize(location-CAMERA_POSITION_WORLD),normalize(vec3(-.36,.207,-.91))));
	vec3 haze = night ? vec3(.10,.13,.28) : mix(vec3(.36,.31,.42),vec3(1.,.49,.27),pow(glare,10.));
	float coast = step(location.z,-113.);
	float esplanade = (1.-smoothstep(.0,1.7,abs(location.y+10.3)))*coast;
	ALBEDO = mix(ALBEDO,haze,(night ? .26 : .58)*deep);
	ALBEDO += vec3(1.,.57,.22)*esplanade*(night?.79:.25);
	if(economy) {
		vec3 mist=night ? vec3(.073,.118,.235) : mix(vec3(.356,.301,.367),haze,.26);
		ALBEDO=mix(ALBEDO,mist,night?.31:.77);
	}
}
