shader_type spatial;
render_mode unshaded, fog_disabled;
uniform bool night=false;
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
	vec3 colour = vec3(.29,.37,.45);
	if (shore <= .0) {
		// Paved quay, tree belt and promenade between the last towers and the sea.
		float radius = length(map_pos-vec2(0.,-12.));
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
		if(night){
			colour*=vec3(.23,.31,.50);
			colour+=vec3(.77,.36,.13)*smoothstep(-1.65,-.2,shore)*(.62+.25*sin(map_pos.x*1.4));
		}
	} else {
		float head = dot(map_pos,vec2(-.37,-.93));
		float across = dot(map_pos,vec2(.93,-.37));
		float path = smoothstep(18.,85.,head)*(1.-smoothstep(0.,24.,abs(across)));
		float phase = head*2.1 + sin(across*.62)*.85 + sin(across*1.57+head*.57)*.63;
		float wave = smoothstep(.56,.94,sin(phase))*(1.-smoothstep(.25,2.,fwidth(phase)));
		colour = mix(vec3(.075,.44,.58),vec3(1.,.64,.36),path);
		colour += (.026+.23*path)*wave*smoothstep(-.1,.75,sin(across*.92+head*.24));
		// Taper the water into the same mist as the lowest sky ridge,
		// independent of which edge of the backing mesh is in view.
		float extent = max(abs(map_pos.x),abs(map_pos.y+13.));
		colour = mix(vec3(.44,.46,.49),colour,smoothstep(.8,1.5,shore));
		colour = mix(colour,vec3(.33,.49,.63),smoothstep(81.,122.,extent));
		colour = mix(colour,vec3(.24,.36,.51),smoothstep(108.,153.,extent));
		if(night){
			vec2 water=map_pos+vec2(16.,83.);
			float ripples=.52+.48*sin(phase+sin(across*.84));
			float lanes=abs(abs(water.x+.83*sin(head*.82))-32.);
			float glow=exp(-lanes*.33-abs(water.y)*.055);
			float moonlit=exp(-.11*abs(dot(map_pos,vec2(.96,-.276))))*smoothstep(45.,81.,head);
			colour=vec3(.038,.12,.255)+vec3(.22,.45,.65)*moonlit*(.48+ripples*.52);
			colour+=vec3(1.,.34,.08)*glow*(.19+.72*wave);
			colour+=vec3(.25,.53,.67)*exp(-abs(water.y)*.20)*(.35+wave*.51);
			colour=mix(colour,vec3(.05,.085,.21),smoothstep(110.,155.,extent));
		}
	}
	ALBEDO = colour;
}
