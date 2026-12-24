shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://game/bay_light.gdshaderinc"
uniform bool night=false;
uniform sampler2D chop : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 map_pos;
void vertex() {
	map_pos = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment() {
	// End the paved quay just beyond the outer ring of road tiles.
	vec2 outside = abs(map_pos-vec2(0.,-7.))-vec2(52.5,52.5);
	// Give the outer skyline a continuous waterfront, leaving the bridge
	// channel clear between the two headlands.
	float channel = min(min(map_pos.x+62.,33.-map_pos.x),-map_pos.y-59.5);
	float shelf = length(map_pos-vec2(0.,-12.))-94.;
	float shore = min(max(outside.x,outside.y),max(channel,shelf));
	// Join the distant row to a real shore, without paving the channel.
	float bank=length(map_pos-vec2(0.,-12.));
	float harbour_mouth=min(-99.-map_pos.y,79.-abs(map_pos.x+16.));
	shore=min(shore,max(111.-bank,harbour_mouth));
	vec3 colour = vec3(.29,.37,.45);
	if (shore <= .0) {
		// Paved quay, tree belt and promenade between the last towers and the sea.
		float radius = bank;
		float quay = smoothstep(57.,77.,radius);
		float turf = smoothstep(81.,84.,radius)*(1.-smoothstep(89.,91.,radius));
		vec2 uv = map_pos/7.;
		vec2 edge = abs(fract(uv)-.5);
		vec2 aa = max(fwidth(uv),vec2(.002));
		vec2 roads = smoothstep(vec2(.41)-aa,vec2(.41)+aa,edge);
		colour = mix(colour,vec3(.41,.48,.54),quay);
		colour = mix(colour,vec3(.21,.40,.40),turf*.83);
		colour = mix(colour,vec3(.25,.31,.41),max(roads.x,roads.y)*.54);
		colour = mix(colour,vec3(.76,.63,.50),smoothstep(-2.2,-.8,shore));
		// At the horizon, merge the paved grid into the outlying hills.
		float far_bank=smoothstep(106.,151.,radius);
		vec3 eye=normalize(vec3(map_pos.x-CAMERA_POSITION_WORLD.x,-12.18-CAMERA_POSITION_WORLD.y,map_pos.y-CAMERA_POSITION_WORLD.z));
		colour=mix(colour,inlet(eye),far_bank);
		if(night){
			colour*=vec3(.23,.31,.50);
			colour=mix(colour,NIGHT_INLET,far_bank);
			colour+=vec3(.77,.36,.13)*smoothstep(-1.65,-.2,shore)*(.62+.25*sin(map_pos.x*1.4));
		}
	} else {
		vec2 offset = map_pos-CAMERA_POSITION_WORLD.xz;
		float head = dot(offset,vec2(-.37,-.93));
		float across = dot(offset,vec2(.93,-.37));
		float path = smoothstep(18.,85.,head)*(1.-smoothstep(0.,24.,abs(across)));
		// Anchor ripples to the water, and move only the reflected light
		// with the camera. Fade out small ripples before they alias.
		vec2 wave_uv=map_pos*vec2(.019,.088);
		vec3 swell=texture(chop,wave_uv).rgb;
		vec3 ripple=texture(chop,wave_uv*2.43+.023*swell.gb).rgb;
		float wave=smoothstep(.28,.72,mix(swell.r,ripple.r,.46));
		float lanes = abs(map_pos.x+16.+(wave-.5)*5.);
		float piers = abs(mod(lanes+16.,32.)-16.);
		float crossing = smoothstep(57.,79.,-map_pos.y)*(1.-smoothstep(82.,86.,-map_pos.y));
		float channel_depth = smoothstep(49.,88.,-map_pos.y);
		colour = mix(vec3(.12,.30,.33),vec3(.318,.406,.46),channel_depth);
		colour += vec3(.115,.126,.123)*channel_depth*wave;
		colour = mix(colour,vec3(1.,.777,.52),path*(.67+.33*wave));
		colour += vec3(1.,.89,.68)*exp(-abs(across)*.22)*wave;
		colour *= 1.-.62*crossing*(1.-smoothstep(.36,2.3,piers))*(1.-wave);
		// Taper the water into the same mist as the lowest sky ridge,
		// independent of which edge of the backing mesh is in view.
		float extent = max(abs(map_pos.x),abs(map_pos.y+13.));
		colour = mix(vec3(.44,.46,.49),colour,smoothstep(.8,1.5,shore));
		// Match the inlet below the last ridge in sky.gdshader. The
		// backing plane ends in view when looking out from the laundry.
		vec3 eye=normalize(vec3(offset.x,-12.18-CAMERA_POSITION_WORLD.y,offset.y));
		// The piers, far quay and offices break the reflection into
		// long cool stripes between the moving crests.
		float col=map_pos.x+.85*(wave-.5);
		float reflection=1.-smoothstep(.0,1.,abs(sin(col*.483)+.5*sin(col*.932)));
		colour*=1.-.29*smoothstep(86.,113.,-map_pos.y)*reflection*(1.-wave);
		vec3 inlet_colour=inlet(eye);
		colour+=vec3(.055,.09,.095)*wave*(1.-channel_depth);
		colour=mix(colour,inlet_colour,smoothstep(94.,143.,extent));
		if(night){
			vec2 water=map_pos+vec2(16.,83.);
			float glow=exp(-abs(lanes-32.)*.33-abs(water.y)*.055);
			float moonlit=exp(-.11*abs(across))*smoothstep(45.,81.,head);
			colour=vec3(.038,.12,.255)+vec3(.22,.45,.65)*moonlit*(.31+wave);
			colour+=vec3(1.,.34,.08)*glow*(.19+.72*wave);
			colour+=vec3(.25,.53,.67)*exp(-abs(water.y)*.20)*(.35+wave*.51);
			colour+=vec3(.02,.065,.085)*wave;
			colour=mix(colour,NIGHT_INLET,smoothstep(98.,143.,extent));
		}
	}
	ALBEDO = colour;
}
