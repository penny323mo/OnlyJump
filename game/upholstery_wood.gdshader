shader_type spatial;

// R is measured surface tone, GB are tangent-space normal X and Y.
uniform sampler2D scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;
uniform vec4 dye : source_color;
uniform float metres_per_tile = 1.;
uniform float relief = .38;
uniform float matte = .87;
uniform bool buttoned = false;
uniform bool quilted = false;
uniform bool pressed = false;
varying vec3 piece;
varying vec3 facing;

void vertex() {
	piece = VERTEX;
	facing = NORMAL;
}

void fragment() {
	vec3 n = normalize(facing);
	vec3 dominant = abs(n);
	vec3 u = dominant.x > max(dominant.y,dominant.z) ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
	vec3 v = normalize(cross(n,u));
	u = normalize(cross(v,n));
	// Project along the face, so the grain stays attached as a drawer moves.
	vec2 plane = dominant.y >= max(dominant.x,dominant.z) ? vec2(piece.x,-piece.z*sign(n.y)) :
	             dominant.x > dominant.z ? vec2(piece.z,-piece.y*sign(n.x)) : vec2(piece.x,piece.y*sign(n.z));
	vec3 fibre = texture(scan,plane/metres_per_tile).rgb;
	vec2 slope = (fibre.gb*2.-1.)*relief;
	// The same scan carries broad dye variation and fine fibre relief.
	// Keep enamel smooth and bring out the nap on linen at grazing angles.
	float fabric=smoothstep(.86,.94,matte);
	float shade = mix(.94,1.04,fibre.r)+(fibre.r-.5)*(.06+1.12*relief);
	if (quilted && n.y>.7) {
		// Stitched diamonds on the padded board fade at grazing angles.
		vec2 stitch=vec2(plane.x+plane.y,plane.x-plane.y)*2.3;
		vec2 aa=max(fwidth(stitch),vec2(.002));
		vec2 channel=abs(fract(stitch+.5)-.5);
		vec2 thread=1.-smoothstep(vec2(.037)-aa,vec2(.037)+aa,channel);
		float detail=1.-smoothstep(.08,.42,max(aa.x,aa.y));
		shade*=1.-.28*max(thread.x,thread.y)*detail;
	}
	if (pressed && abs(n.x)>.9) {
		// Rounded stamped ribs above the washer vents, in panel metres.
		vec2 rib=vec2(plane.x-clamp(round(plane.x/.38),-1.,1.)*.38,plane.y+.25);
		rib.y-=clamp(rib.y,-.33,.33);
		float width=length(rib);
		float bevel=1.-smoothstep(.0,.05+fwidth(width),abs(width-.096));
		shade=mix(1.,shade,.29)-.12*(1.-smoothstep(.07,.13,width));
		slope+=rib*bevel*3.8;
	}
	if (buttoned && n.y > .7) {
		vec2 pin = clamp(round(piece.xz/vec2(.74,.98)-vec2(0.,.5)),vec2(-1.,-1.),vec2(1.,0.));
		vec2 offset = piece.xz-(pin+vec2(0.,.5))*vec2(.74,.98);
		float d = length(offset);
		float hollow = 1.-smoothstep(.03,.33,d);
		// Shallow radiating creases in the upholstery around the six real studs.
		float crease = exp(-24.*abs(abs(offset.x)-abs(offset.y)*.67))*hollow;
		shade *= 1.-.18*hollow-.10*crease;
		slope += vec2(-offset.x,offset.y)*hollow*2.6;
	}
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*MODEL_NORMAL_MATRIX*(u*slope.x+v*slope.y));
	vec3 colour = dye.rgb;
	if (buttoned) {
		// Two woven selvedge lines follow each long side of the seat.
		float edge = abs(piece.z);
		float pixel = max(fwidth(edge),.002);
		float wide = 1.-smoothstep(.022-pixel,.022+pixel,abs(edge-.91));
		float thin = 1.-smoothstep(.009-pixel,.009+pixel,abs(edge-.85));
		colour = mix(colour,vec3(.99,.79,.43),(.91*wide+.65*thin)*smoothstep(.45,.9,n.y));
	}
	// Slight wear on rounded mouldings, velvet sheen along the seat edge.
	float bevel = 1.-smoothstep(.70,.998,max(dominant.x,max(dominant.y,dominant.z)));
	colour = mix(colour,vec3(.93,.76,.52),.13*bevel*fibre.r);
	if (buttoned) {
		float grazing = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
		float nap = smoothstep(.29,.79,fibre.r);
		colour *= .70+.46*nap;
		EMISSION = vec3(.023,.23,.21)*(.38+.62*grazing*grazing)*shade;
	} else if (fabric>.0) {
		float fuzz=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		EMISSION=(dye.rgb+.25)*.19*fuzz*fuzz*fabric;
	} else if (matte<.8) {
		// Varnished wood and enamel share the roof's distant highlights.
		vec3 reflected=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
		float angle=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		vec2 probe=reflected.xz/(1.+abs(reflected.y))*.5+.5;
		vec3 light=textureLod(reflection,probe,2.6+1.2*matte).rgb;
		EMISSION=light*(.054+.31*angle*angle)*smoothstep(-.15,.16,reflected.y);
	}
	// Sky fill reaches horizontal faces. The return under mouldings
	// picks up a darker bounce from the street.
	float height=(mat3(INV_VIEW_MATRIX)*NORMAL).y;
	ALBEDO = colour*shade*mix(vec3(.62,.69,.78),vec3(1.),smoothstep(-.72,.32,height));
	ROUGHNESS = clamp(matte+.12*(.5-fibre.r),.5,1.);
	SPECULAR = .22;
}
