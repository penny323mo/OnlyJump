shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 dye : source_color;
uniform bool awning = false;
varying vec3 cloth;
void vertex(){cloth=VERTEX;}
void fragment(){
	vec2 p=cloth.xz;
	// Unwrap the valance below the edge of the awning.
	if (awning) p.y-=cloth.y;
	float radius=length(p);
	float pixel=max(.003,fwidth(radius));
	float fibre=texture(linen,p*.83).r;
	vec3 canvas;
	// The two fabrics share a petrol-blue bound edge. The canopy and
	// valance use distances in metres so the binding keeps its width.
	if (awning) {
		float span=min(UV.x,1.-UV.x);
		float grain=max(fwidth(UV.x),.003);
		float welt=1.-smoothstep(.045-grain,.045+grain,span);
		float fold=.89+.11*sin(UV.x*3.141593);
		float border=.5*(1.-smoothstep(.019-pixel,.019+pixel,abs(p.y-1.02)));
		canvas=mix(COLOR.rgb,vec3(1.,.64,.24),.63*welt+border)*fold;
		if (cloth.y<-.001) {
			float hem=1.-smoothstep(.034-pixel,.034+pixel,UV.y);
			canvas=mix(canvas,vec3(.02,.155,.195),hem);
		}
	} else {
		float angle=atan(p.y,p.x);
		float seam=abs(sin(angle*4.))*radius*.25;
		float rib=1.-smoothstep(.012-pixel,.012+pixel,seam);
		float stripe=1.-smoothstep(.048-pixel,.048+pixel,abs(radius-1.91));
		float piping=1.-smoothstep(.012-pixel,.012+pixel,abs(radius-1.78));
		float crown=1.-smoothstep(.18-pixel,.18+pixel,radius);
		canvas=mix(dye.rgb,vec3(.99,.68,.26),.73*stripe+.8*piping);
		canvas*=1.-.14*rib-.06*cos(angle*8.);
		canvas=mix(canvas,vec3(.55,.31,.14),crown*.9);
		// Eight shaped flaps track the alternating tip radii.
		float rim=clamp(.5+.5*cos(angle*8.),0.,1.);
		float depth=radius-(2.065+.17*rim);
		float band=smoothstep(-pixel,pixel,depth);
		canvas=mix(canvas,vec3(.045,.36,.39),band*.86);
		float seamlight=1.-smoothstep(.018-pixel,.018+pixel,abs(depth+.03));
		canvas=mix(canvas,vec3(.99,.75,.28),seamlight);
		EMISSION=vec3(.026,.135,.136)*band;
	}
	ALBEDO=canvas*(.76+.40*fibre);
	ROUGHNESS=.88;
	SPECULAR=.18;
}
