shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://game/bay_light.gdshaderinc"
uniform bool night=false;
uniform bool economy=false;
varying vec3 location;
varying vec3 facing;
varying float block;
varying float crown;
varying float facade_x;

void vertex() {
	block=fract(dot(MODEL_MATRIX[3].xz,vec2(.179,.213)));
	// A box has a unit span. Measure from the actual roof and
	// facade centre, including the stepped waterfront hotels.
	crown=(.5-VERTEX.y)*length(MODEL_MATRIX[1].xyz);
	facade_x=abs(NORMAL.x)>.5 ? VERTEX.z*length(MODEL_MATRIX[2].xyz) : VERTEX.x*length(MODEL_MATRIX[0].xyz);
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
	vec3 stone=mix(vec3(.085,.22,.28),vec3(.38,.29,.38),block);
	vec3 wall=stone+vec3(.42,.22,.08)*sun;
	float reflection=smoothstep(-7.,20.,location.y);
	vec3 glass=mix(vec3(.08,.20,.29),vec3(.39,.67,.76),reflection);
	glass=mix(glass,vec3(.98,.61,.40),sun*reflection);
	// A reflected headland and low sun sweep across the glass as the view turns.
	vec3 reflected=reflect(normalize(location-CAMERA_POSITION_WORLD),facing);
	float bank=.045+.085*sin(reflected.x*11.+reflected.z*4.)+.04*sin(reflected.z*17.);
	vec3 bay=mix(vec3(.055,.20,.32),vec3(1.,.59,.34),smoothstep(bank-.055,bank+.05,reflected.y));
	bay=mix(bay,vec3(.25,.66,.79),smoothstep(.05,.48,reflected.y));
	float glint=pow(max(dot(reflected,BAY_SUN),0.),28.);
	glass=mix(glass,bay,curtain?.73:.42)+vec3(.79,.44,.14)*glint;
	glass=mix(glass,vec3(1.,.76,.43),smoothstep(.78,.91,light)*.86);
	vec3 facade=mix(wall,glass,coverage.x*coverage.y*detail*(1.-abs(facing.y)));
	ALBEDO=mix(facade,vec3(.416,.434,.45),.29*(1.-reflection));
	if(night){
		vec3 neon=mix(vec3(.29,.73,.92),vec3(1.,.65,.32),step(.36,block));
		float office=smoothstep(.36,.78,light);
		vec2 panes=smoothstep(-1.1*footprint,1.1*footprint,edge);
		float windows=panes.x*panes.y*detail*(1.-abs(facing.y));
		vec3 slate=mix(vec3(.032,.064,.139),vec3(.093,.156,.259),block*.57+sun*.36);
		vec3 pane=mix(vec3(.095,.23,.38),neon,office);
		ALBEDO=mix(slate,pane,windows*.79)+vec3(.041,.11,.15)*glint;
	}
	// Raised parapet and a narrow band of light. Towers on the same
	// waterfront share a lamp colour but have different opening hours.
	float wall_mask=1.-abs(facing.y);
	float pixel=max(fwidth(crown),.025);
	float lip=1.-smoothstep(.18-pixel,.18+pixel,abs(crown-.46));
	float top_light=1.-smoothstep(.0,2.9,crown);
	float feature=smoothstep(.41,.56,block)*wall_mask;
	float fin=1.-smoothstep(.16,.16+max(.035,fwidth(facade_x)),abs(facade_x));
	vec3 light_strip=night ? mix(vec3(.12,.78,.93),vec3(1.,.47,.15),step(.77,block)) : vec3(1.,.60,.31);
	ALBEDO+=light_strip*feature*((night?.56:.20)*lip+(night?.15:.085)*top_light);
	ALBEDO+=light_strip*fin*feature*(curtain?.12:.025)*detail;
	float deep = smoothstep(45.,143.,distance(location,CAMERA_POSITION_WORLD));
	float glare = max(0.,dot(normalize(location-CAMERA_POSITION_WORLD),BAY_SUN));
	vec3 haze = night ? vec3(.085,.155,.28) : mix(vec3(.60,.648,.67),vec3(1.,.77,.54),pow(glare,8.));
	float coast = step(location.z,-113.);
	float esplanade = (1.-smoothstep(.0,1.7,abs(location.y+10.3)))*coast;
	float low=1.-smoothstep(-11.,8.,location.y);
	if (!night) {
		// Floors facing away from the harbour keep a narrow slice of
		// reflected sky between alternating strips of shade.
		float side=abs(facing.x);
		float panel=1.-smoothstep(.22,.46,abs(fract(facade_x*.36+block)-.5));
		ALBEDO*=.92-.17*side+.13*panel*detail;
		ALBEDO=mix(ALBEDO,haze,.095+.47*deep);
	} else {
		ALBEDO=mix(ALBEDO,haze,.20*deep);
	}
	ALBEDO += low*(night ? vec3(.065,.052,.082) : vec3(.115,.074,.052))*deep;
	ALBEDO += vec3(1.,.57,.22)*esplanade*(night?.79:.25);
	if(economy) {
		vec3 mist=night ? vec3(.073,.118,.235) : mix(vec3(.356,.301,.367),haze,.26);
		ALBEDO=mix(ALBEDO,mist,night?.31:.77);
	}
}
